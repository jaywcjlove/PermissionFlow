#if os(macOS)
import AppKit
import Foundation

/// Opens Full Disk Access on macOS 27.3 and later.
///
/// `Privacy_AllFiles` still resolves, but System Settings stays on Privacy &
/// Security. The row is still there. Its accessibility identifier is the
/// system-localized name plus `_Navigator`, for example
/// `Full Disk Access_Navigator, 7`.
///
/// A sandboxed app cannot drive that row through the Accessibility API.
/// System Events can. A sandboxed host needs
/// `com.apple.security.automation.apple-events`, an Apple Events usage string,
/// and `com.apple.security.temporary-exception.apple-events` containing
/// `com.apple.systemevents`. Unsandboxed apps get the Automation prompt.
@available(macOS 13.0, *)
enum FullDiskAccessSettingsOpener {
    static let anchor = "Privacy_AllFiles"
    static let localizationKey = "ALL_FILES"
    static let navigatorSuffix = "_Navigator"
    static let fallbackTitle = "Full Disk Access"

    private static let settingsProcessName = "System Settings"
    private static let loctablePath =
        "/System/Library/ExtensionKit/Extensions/SecurityPrivacyExtension.appex/Contents/Resources/Localizable.loctable"
    private static let retryInterval: Duration = .milliseconds(400)
    private static let confirmationDelay: Duration = .milliseconds(700)
    private static let attemptDeadline: Duration = .seconds(20)
    private static let maximumPresses = 4

    @MainActor private static var navigationTask: Task<Void, Never>?
    @MainActor private static var cachedTitles: [String]?

    /// Stops an in-flight fallback so a newer settings open cannot be overwritten.
    @MainActor
    static func cancel() {
        navigationTask?.cancel()
        navigationTask = nil
    }

    /// `true` when this URL targets Full Disk Access on a system where the
    /// anchor no longer enters that page.
    static func needsFallback(
        url: URL,
        operatingSystemVersion: OperatingSystemVersion = ProcessInfo.processInfo.operatingSystemVersion
    ) -> Bool {
        guard requiresDirectNavigation(operatingSystemVersion: operatingSystemVersion) else { return false }
        return url.query == anchor
    }

    /// macOS 27.3 is the first release that ignores `Privacy_AllFiles`.
    static func requiresDirectNavigation(operatingSystemVersion: OperatingSystemVersion) -> Bool {
        if operatingSystemVersion.majorVersion > 27 { return true }
        return operatingSystemVersion.majorVersion == 27 && operatingSystemVersion.minorVersion >= 3
    }

    /// Selects the Full Disk Access row after Privacy & Security has opened.
    @MainActor
    static func scheduleIfNeeded(for url: URL) {
        guard needsFallback(url: url) else { return }
        cancel()

        let titles = systemLocalizedTitles()
        navigationTask = Task { @MainActor in
            let deadline = ContinuousClock.now.advanced(by: attemptDeadline)
            // The deep link always lands on Privacy & Security, even when Full
            // Disk Access was already open. Ignore that stale page until the
            // link has had time to replace it.
            let navigationGrace = ContinuousClock.now.advanced(by: .milliseconds(2500))
            var presses = 0
            var deepLinkLanded = false
            while ContinuousClock.now < deadline {
                if Task.isCancelled { return }
                // System Events can show the Automation prompt. Running the
                // script on the main actor blocks that prompt from appearing.
                let outcome = await Task.detached(priority: .userInitiated) {
                    revealFullDiskAccess(titles: titles)
                }.value
                switch outcome {
                case .already:
                    if deepLinkLanded || ContinuousClock.now >= navigationGrace {
                        return
                    }
                    try? await Task.sleep(for: retryInterval)
                case .clicked:
                    deepLinkLanded = true
                    presses += 1
                    if presses >= maximumPresses { return }
                    try? await Task.sleep(for: confirmationDelay)
                case .notReady:
                    deepLinkLanded = true
                    try? await Task.sleep(for: retryInterval)
                case .absent, .failed:
                    try? await Task.sleep(for: retryInterval)
                }
            }
        }
    }

    /// Resolves Apple's `ALL_FILES` service name for the languages System
    /// Settings is using.
    static func localizedTitle(
        in table: [String: [String: String]],
        preferredLanguages: [String]
    ) -> String {
        for locale in localizationCandidates(for: preferredLanguages) {
            if let title = table[locale]?[localizationKey], title.isEmpty == false {
                return title
            }
        }
        return fallbackTitle
    }

    /// Every Full Disk Access title in the table, preferred language first.
    /// The row identifier uses whichever language System Settings is showing.
    static func localizedTitles(
        in table: [String: [String: String]],
        preferredLanguages: [String]
    ) -> [String] {
        var titles: [String] = []
        func append(_ title: String) {
            guard title.isEmpty == false, titles.contains(title) == false else { return }
            titles.append(title)
        }

        append(localizedTitle(in: table, preferredLanguages: preferredLanguages))
        for locale in localizationCandidates(for: preferredLanguages) {
            if let title = table[locale]?[localizationKey] {
                append(title)
            }
        }
        for entries in table.values {
            if let title = entries[localizationKey] {
                append(title)
            }
        }
        append(fallbackTitle)
        return titles
    }

    /// Locale keys that may appear in `SecurityPrivacyExtension`'s loctable.
    static func localizationCandidates(for preferredLanguages: [String]) -> [String] {
        var results: [String] = []

        func append(_ value: String) {
            let normalized = value.replacingOccurrences(of: "-", with: "_")
            guard normalized.isEmpty == false, results.contains(normalized) == false else { return }
            results.append(normalized)
        }

        for language in preferredLanguages {
            append(language)
            let locale = Locale(identifier: language.replacingOccurrences(of: "_", with: "-"))
            guard let code = locale.language.languageCode?.identifier else { continue }

            if let script = locale.language.script?.identifier {
                if script.caseInsensitiveCompare("Hans") == .orderedSame {
                    append("zh_CN")
                    append("zh_Hans")
                } else if script.caseInsensitiveCompare("Hant") == .orderedSame {
                    if locale.region?.identifier.caseInsensitiveCompare("HK") == .orderedSame {
                        append("zh_HK")
                        append("zh_TW")
                    } else {
                        append("zh_TW")
                        append("zh_HK")
                    }
                    append("zh_Hant")
                } else {
                    append("\(code)_\(script)")
                }
            }

            if let region = locale.region?.identifier {
                append("\(code)_\(region)")
            }
            append(code)
        }

        append("en")
        return results
    }

    /// Matches `Full Disk Access_Navigator` and the same identifier when System
    /// Settings appends a trailing count (`Full Disk Access_Navigator, 7`).
    static func matchesNavigatorIdentifier(_ identifier: String, localizedTitle: String) -> Bool {
        let prefix = localizedTitle + navigatorSuffix
        return identifier == prefix || identifier.hasPrefix(prefix)
    }

    /// AppleScript that clicks the Full Disk Access row, or reports that the
    /// page is already open. Titles are inserted as AppleScript strings.
    ///
    /// The row lives in the content column of the Privacy & Security split:
    /// group 3 of splitter group 1. Scanning every element in the window takes
    /// several seconds, so the script only reads buttons in that scroll area.
    static func selectionScript(titles: [String], settingsProcessIdentifier: pid_t? = nil) -> String {
        let titleLiterals = titles.map { appleScriptString($0) }.joined(separator: ", ")
        let prefixLiterals = titles.map { appleScriptString($0 + navigatorSuffix) }.joined(separator: ", ")
        // A sandboxed app cannot resolve "System Events" by name (error -600).
        // System Events' `process id` is not the Unix pid; match `unix id`.
        let processPrelude: String
        if let settingsProcessIdentifier {
            processPrelude = """
            try
                set settingsProcess to first process whose unix id is \(settingsProcessIdentifier)
            on error
                return "absent"
            end try
            tell settingsProcess
            """
        } else {
            processPrelude = """
            if not (exists process "\(settingsProcessName)") then return "absent"
            tell process "\(settingsProcessName)"
            """
        }
        return """
        set paneTitles to {\(titleLiterals)}
        set identifierPrefixes to {\(prefixLiterals)}
        tell application id "com.apple.systemevents"
            \(processPrelude)
                repeat with settingsWindow in windows
                    try
                        set windowName to name of settingsWindow as string
                        repeat with paneTitle in paneTitles
                            if windowName is (paneTitle as string) then return "already"
                        end repeat
                    end try
                end repeat
                set summary to "missing"
                repeat with settingsWindow in windows
                    try
                        set summary to summary & " [" & (name of settingsWindow as string) & "]"
                    end try
                    try
                        set contentScrollArea to scroll area 1 of group 1 of group 3 of splitter group 1 of group 1 of settingsWindow
                        set contentGroups to groups of contentScrollArea
                        repeat with groupIndex from (count of contentGroups) to 1 by -1
                            set contentGroup to item groupIndex of contentGroups
                            repeat with rowButton in buttons of contentGroup
                                try
                                    set rowIdentifier to value of attribute "AXIdentifier" of rowButton as string
                                    repeat with identifierPrefix in identifierPrefixes
                                        if rowIdentifier starts with (identifierPrefix as string) then
                                            click rowButton
                                            return "clicked"
                                        end if
                                    end repeat
                                end try
                            end repeat
                        end repeat
                    end try
                end repeat
                return summary
            end tell
        end tell
        return "missing"
        """
    }

    static func appleScriptString(_ value: String) -> String {
        let escaped = value
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
            .replacingOccurrences(of: "\n", with: "\\n")
            .replacingOccurrences(of: "\r", with: "\\r")
        return "\"\(escaped)\""
    }

    @MainActor
    private static func systemLocalizedTitles() -> [String] {
        if let cachedTitles { return cachedTitles }
        let titles = localizedTitles(
            in: loadLocalizationTable(),
            preferredLanguages: Locale.preferredLanguages
        )
        cachedTitles = titles
        return titles
    }

    private static func loadLocalizationTable() -> [String: [String: String]] {
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: loctablePath)),
              let root = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any]
        else {
            return [fallbackTitle: [localizationKey: fallbackTitle]]
        }

        var table: [String: [String: String]] = [:]
        for (locale, value) in root {
            guard let entries = value as? [String: String] else { continue }
            table[locale] = entries
        }
        if table.isEmpty {
            table[fallbackTitle] = [localizationKey: fallbackTitle]
        }
        return table
    }

    private enum RevealResult: Sendable {
        case already
        case clicked
        case notReady
        case absent
        case failed
    }

    private static func revealFullDiskAccess(titles: [String]) -> RevealResult {
        let settingsProcessIdentifier = NSRunningApplication
            .runningApplications(withBundleIdentifier: "com.apple.systempreferences")
            .first?
            .processIdentifier
        let source = selectionScript(titles: titles, settingsProcessIdentifier: settingsProcessIdentifier)
        var errorInfo: NSDictionary?
        guard let script = NSAppleScript(source: source) else { return .failed }
        let result = script.executeAndReturnError(&errorInfo)
        if errorInfo != nil { return .failed }
        switch result.stringValue {
        case "already":
            return .already
        case "clicked":
            return .clicked
        case "absent":
            return .absent
        default:
            return .notReady
        }
    }
}
#endif
