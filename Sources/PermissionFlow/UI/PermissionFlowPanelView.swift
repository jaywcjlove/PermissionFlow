#if os(macOS)
import AppKit
import SwiftUI

@available(macOS 13.0, *)
struct PermissionFlowPanelView: View {
    @ObservedObject var controller: PermissionFlowController

    var body: some View {
        content
            .padding(.top, 8)
            .padding(.bottom, 12)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .fixedSize(horizontal: false, vertical: true)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(.primary.opacity(0.14), lineWidth: 1)
                    )
            )
    }

    @ViewBuilder
    private var content: some View {
        if controller.isAwaitingSettingsWindow {
            loadingContent
        } else {
            let guide = controller.currentPane?.pickerGuide()
            VStack(alignment: .leading, spacing: 6) {
                header(guide: guide)
                if let primaryApp = controller.preferredAppURL {
                    if guide == nil {
                        AppDragItemView(
                            url: primaryApp,
                            localeIdentifier: controller.localeIdentifier
                        ) { isDragging in
                            controller.setPanelDragging(isDragging)
                        }
                        .frame(maxWidth: .infinity)
                    } else if primaryApp.isFileURL {
                        AppPathCopyView(url: primaryApp, localeIdentifier: controller.localeIdentifier)
                            .id(primaryApp)
                    }
                }
            }
        }
    }

    /// Shown from the click until System Settings' window can be tracked.
    /// The card stays at its real content size so this state is a finished
    /// loading panel, not a clipped preview of the drag guide.
    private var loadingContent: some View {
        HStack(spacing: 10) {
            ProgressView()
                .controlSize(.small)
            Text(loadingTitle)
                .font(.system(size: 14))
                .frame(maxWidth: .infinity, alignment: .leading)
            closeButton
        }
        .frame(minHeight: 36)
    }

    private var loadingTitle: String {
        PermissionFlowLocalizer.string(
            "permission_flow.panel.opening_settings",
            defaultValue: "Opening System Settings...",
            localeIdentifier: controller.localeIdentifier
        )
    }

    func header(guide: PermissionFlowPane.PickerGuide?) -> some View {
        HStack(alignment: .top, spacing: 3) {
            if guide != nil {
                Image(systemName: "plus.circle.fill")
                    .foregroundStyle(.tint)
                    .accessibilityHidden(true)
            } else {
                HeaderDirectionIcon(isDragging: controller.isDraggingApp)
            }
            Text(headerTitle(for: guide))
                .font(.system(size: 14))
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .multilineTextAlignment(.leading)
            HStack(alignment: .top, spacing: 3) {
                if !controller.isSettingsFrontmost {
                    reopenButton
                } else if guide != nil {
                    // Changing focus doesn't move Settings or trigger a new panel measurement.
                    reopenButton.hidden()
                }
                closeButton
            }
            .layoutPriority(1)
        }
    }

    private var reopenButton: some View {
        Button {
            controller.reopenCurrentSettingsPane()
        } label: {
            Image(systemName: "gear")
                .font(.system(size: 15, weight: .semibold))
                .symbolRenderingMode(.palette)
                .foregroundStyle(.primary, .secondary.opacity(0.35))
        }
        .buttonStyle(.borderless)
    }

    private var closeButton: some View {
        Button {
            controller.closePanel(returnToPreviousApp: true)
        } label: {
            Image(systemName: "xmark.circle.fill")
                .font(.system(size: 18, weight: .semibold))
                .symbolRenderingMode(.palette)
                .foregroundStyle(.primary, .secondary.opacity(0.35))
        }
        .buttonStyle(.borderless)
    }

    private func headerTitle(for guide: PermissionFlowPane.PickerGuide?) -> AttributedString {
        if let guide {
            return guide.instructions(appName: appDisplayName, localeIdentifier: controller.localeIdentifier)
        }

        let localizedTemplate = PermissionFlowLocalizer.string(
            "permission_flow.panel.title",
            defaultValue: "Drag **%@** to the list above to allow **%@**.",
            localeIdentifier: controller.localeIdentifier
        )

        let markdown = String(
            format: localizedTemplate,
            locale: localizationLocale,
            appDisplayName,
            paneDisplayTitle
        )

        return (try? AttributedString(
            markdown: markdown,
            options: AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        )) ?? AttributedString(markdown)
    }

    /// Prefers the Finder-style display name so the title reads naturally even
    /// when the URL contains a plain bundle filename.
    private var appDisplayName: String {
        guard let appURL = controller.preferredAppURL else {
            return PermissionFlowLocalizer.string(
                "permission_flow.app.this_app",
                defaultValue: "This App",
                localeIdentifier: controller.localeIdentifier
            )
        }

        return FileManager.default.displayName(atPath: appURL.path)
    }

    /// Uses the current pane's localized title so each permission can render a
    /// specific instruction in the shared panel title template.
    private var paneDisplayTitle: String {
        controller.currentPane?.localizedTitle(localeIdentifier: controller.localeIdentifier)
            ?? PermissionFlowLocalizer.string(
                "permission_flow.pane.permission",
                defaultValue: "Permission",
                localeIdentifier: controller.localeIdentifier
            )
    }

    /// Uses the explicitly injected panel locale when available.
    private var localizationLocale: Locale {
        controller.localeIdentifier.map(Locale.init(identifier:)) ?? .current
    }
}

@available(macOS 13.0, *)
struct AppPathCopyView: View {
    let url: URL
    let localeIdentifier: String?
    @State private var copied: Bool?

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) {
                copyButton
                pasteHint.frame(idealWidth: 160, maxWidth: .infinity, alignment: .leading)
            }
            VStack(alignment: .leading, spacing: 4) {
                copyButton
                pasteHint
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .task(id: copied) {
            guard copied != nil else { return }
            try? await Task.sleep(for: .seconds(2))
            if !Task.isCancelled { copied = nil }
        }
    }

    private var copyButton: some View {
        Button {
            copied = Self.copyPath(url, to: .general)
        } label: {
            Label(buttonTitle, systemImage: copied == true ? "checkmark" : "doc.on.doc")
        }
        .controlSize(.small)
        .fixedSize()
    }

    private var pasteHint: some View {
        Text(PermissionFlowLocalizer.string(
            "permission_flow.picker.paste",
            defaultValue: "In the chooser, press ⇧⌘G and paste.",
            localeIdentifier: localeIdentifier
        ))
        .font(.callout)
        .foregroundStyle(.secondary)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var buttonTitle: String {
        let (key, fallback) = switch copied {
        case true: ("permission_flow.picker.copied", "Copied")
        case false: ("permission_flow.picker.failed", "Copy Failed")
        case nil: ("permission_flow.picker.copy", "Copy App Path")
        }
        return PermissionFlowLocalizer.string(key, defaultValue: fallback, localeIdentifier: localeIdentifier)
    }

    static func copyPath(_ url: URL, to pasteboard: NSPasteboard) -> Bool {
        guard url.isFileURL else { return false }
        pasteboard.clearContents()
        return pasteboard.setString(url.path, forType: .string)
    }
}

@available(macOS 13.0, *)
private struct HeaderDirectionIcon: View {
    let isDragging: Bool

    @State private var wigglePhase = false
    @State private var scalePhase = false

    var body: some View {
        Image(systemName: "arrowshape.up.fill")
            .font(.system(size: 14, weight: .bold))
            .symbolRenderingMode(.hierarchical)
            .foregroundStyle(.tint)
            .rotationEffect(.degrees(isDragging ? 0 : (wigglePhase ? 12 : -12)))
            .offset(y: isDragging ? 0 : (wigglePhase ? -2 : 1))
            .scaleEffect(isDragging ? (scalePhase ? 1.18 : 0.88) : 1)
            .animation(
                isDragging
                    ? .easeInOut(duration: 0.68).repeatForever(autoreverses: true)
                    : .easeInOut(duration: 0.22).repeatForever(autoreverses: true),
                value: isDragging ? scalePhase : wigglePhase
            )
            .onAppear {
                wigglePhase = true
            }
            .onChange(of: isDragging) { dragging in
                if dragging {
                    scalePhase = true
                    wigglePhase = false
                } else {
                    scalePhase = false
                    wigglePhase = true
                }
            }
    }
}
#endif
