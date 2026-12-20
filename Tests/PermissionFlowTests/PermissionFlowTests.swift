import Combine
import Foundation
import Testing
@testable import PermissionFlow
@testable import SystemSettingsKit
#if os(macOS)
import AppKit
import SwiftUI
@testable import PermissionFlowStatusStore
#endif

@Test
func systemSettingsExposesPackageVersion() {
    #expect(SystemSettings.version == "3.0.0")
}

#if os(macOS)
@Test
func permissionFlowVersionMatchesPackageVersion() {
    #expect(PermissionFlow.version == SystemSettings.version)
}
#endif

@Test
func paneURLsUseSecuritySettingsDeepLink() {
    #expect(
        PermissionFlowPane.fullDiskAccess.settingsURL.absoluteString ==
        "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_AllFiles"
    )
    #expect(
        PermissionFlowPane.accessibility.settingsURL.absoluteString ==
        "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_Accessibility"
    )
}

@Test
func accessibilityPaneTitleFollowsSystemSettingsRename() {
    let macOS26 = OperatingSystemVersion(majorVersion: 26, minorVersion: 0, patchVersion: 0)
    let macOS27 = OperatingSystemVersion(majorVersion: 27, minorVersion: 0, patchVersion: 0)
    let macOS272 = OperatingSystemVersion(majorVersion: 27, minorVersion: 2, patchVersion: 0)
    let macOS273 = OperatingSystemVersion(majorVersion: 27, minorVersion: 3, patchVersion: 0)
    let macOS28 = OperatingSystemVersion(majorVersion: 28, minorVersion: 0, patchVersion: 0)

    #expect(
        PermissionFlowResources.accessibilityName(operatingSystemVersion: macOS26)
            == PermissionFlowResources.accessibilityNameKey
    )
    #expect(
        PermissionFlowResources.accessibilityName(operatingSystemVersion: macOS27)
            == PermissionFlowResources.deviceControlAndDataAccessNameKey
    )
    #expect(
        PermissionFlowResources.accessibilityName(operatingSystemVersion: macOS272)
            == PermissionFlowResources.deviceControlAndDataAccessNameKey
    )
    #expect(
        PermissionFlowResources.accessibilityName(operatingSystemVersion: macOS273)
            == PermissionFlowResources.systemAndAppProtectionOverrideNameKey
    )
    #expect(
        PermissionFlowResources.accessibilityName(operatingSystemVersion: macOS28)
            == PermissionFlowResources.systemAndAppProtectionOverrideNameKey
    )
    #expect(PermissionFlowResources.accessibilityNameKey == "permission_flow.pane.accessibility")
    #expect(
        PermissionFlowResources.deviceControlAndDataAccessNameKey
            == "permission_flow.pane.device_control_and_data_access"
    )
    #expect(
        PermissionFlowResources.systemAndAppProtectionOverrideNameKey
            == "permission_flow.pane.system_and_app_protection_override"
    )

    #expect(PermissionFlowPane.usesDeviceControlAndDataAccessTitle(operatingSystemVersion: macOS26) == false)
    #expect(PermissionFlowPane.usesDeviceControlAndDataAccessTitle(operatingSystemVersion: macOS27))
    #expect(PermissionFlowPane.usesDeviceControlAndDataAccessTitle(operatingSystemVersion: macOS272))
    #expect(PermissionFlowPane.usesDeviceControlAndDataAccessTitle(operatingSystemVersion: macOS273) == false)
    #expect(
        PermissionFlowResources.usesSystemAndAppProtectionOverrideTitle(operatingSystemVersion: macOS272) == false
    )
    #expect(PermissionFlowResources.usesSystemAndAppProtectionOverrideTitle(operatingSystemVersion: macOS273))

    #expect(
        PermissionFlowPane.accessibility.localizedTitle(
            localeIdentifier: "en",
            operatingSystemVersion: macOS26
        ) == "Accessibility"
    )
    #expect(
        PermissionFlowPane.accessibility.localizedTitle(
            localeIdentifier: "en",
            operatingSystemVersion: macOS27
        ) == "Device Control and Data Access"
    )
    #expect(
        PermissionFlowPane.accessibility.localizedTitle(
            localeIdentifier: "en",
            operatingSystemVersion: macOS273
        ) == "System & App Protection Override"
    )
    #expect(
        PermissionFlowPane.accessibility.localizedTitle(
            localeIdentifier: "zh-Hans",
            operatingSystemVersion: macOS27
        ) == "设备控制和数据访问"
    )
    #expect(
        PermissionFlowPane.accessibility.localizedTitle(
            localeIdentifier: "zh-Hans",
            operatingSystemVersion: macOS273
        ) == "系统与App保护覆盖"
    )
    #expect(
        PermissionFlowPane.accessibility.localizedTitle(
            localeIdentifier: "zh-Hant",
            operatingSystemVersion: macOS27
        ) == "裝置控制和資料取用"
    )
    #expect(
        PermissionFlowPane.accessibility.localizedTitle(
            localeIdentifier: "zh-Hant",
            operatingSystemVersion: macOS273
        ) == "覆蓋系統與App防護"
    )
    #expect(
        PermissionFlowResources.accessibilityNameResource(operatingSystemVersion: macOS26).key
            == PermissionFlowResources.accessibilityNameKey
    )
    #expect(
        PermissionFlowResources.accessibilityNameResource(operatingSystemVersion: macOS27).key
            == PermissionFlowResources.deviceControlAndDataAccessNameKey
    )
    #expect(
        PermissionFlowResources.accessibilityNameResource(operatingSystemVersion: macOS273).key
            == PermissionFlowResources.systemAndAppProtectionOverrideNameKey
    )
}

@Test
func localizedStringResolvesNameKeyFromPackageBundle() {
    #expect(
        PermissionFlowResources.localizedString(
            for: PermissionFlowResources.accessibilityNameKey,
            localeIdentifier: "en"
        ) == "Accessibility"
    )
    #expect(
        PermissionFlowResources.localizedString(
            for: PermissionFlowResources.accessibilityNameKey,
            localeIdentifier: "zh-Hans"
        ) == "辅助功能"
    )
    #expect(
        PermissionFlowResources.localizedString(
            for: PermissionFlowResources.deviceControlAndDataAccessNameKey,
            localeIdentifier: "zh-Hans"
        ) == "设备控制和数据访问"
    )
    #expect(
        PermissionFlowResources.localizedString(
            for: PermissionFlowResources.deviceControlAndDataAccessNameKey,
            localeIdentifier: "zh-Hant"
        ) == "裝置控制和資料取用"
    )
    #expect(
        PermissionFlowResources.localizedString(
            for: PermissionFlowResources.systemAndAppProtectionOverrideNameKey,
            localeIdentifier: "en"
        ) == "System & App Protection Override"
    )
    #expect(
        PermissionFlowResources.localizedString(
            for: PermissionFlowResources.systemAndAppProtectionOverrideNameKey,
            localeIdentifier: "zh-Hans"
        ) == "系统与App保护覆盖"
    )
    #expect(
        PermissionFlowResources.localizedString(
            for: PermissionFlowResources.systemAndAppProtectionOverrideNameKey,
            localeIdentifier: "zh-Hant"
        ) == "覆蓋系統與App防護"
    )
    let currentNameKey = PermissionFlowResources.accessibilityName()
    let currentName = PermissionFlowResources.localizedString(for: currentNameKey, localeIdentifier: "en")
    #expect(
        currentName == "Accessibility"
            || currentName == "Device Control and Data Access"
            || currentName == "System & App Protection Override"
    )
    #expect(
        PermissionFlowResources.localizedStringResource(for: PermissionFlowResources.accessibilityNameKey).key
            == PermissionFlowResources.accessibilityNameKey
    )
    #expect(
        PermissionFlowResources.localizedStringResource(
            for: PermissionFlowResources.deviceControlAndDataAccessNameKey
        ).key == PermissionFlowResources.deviceControlAndDataAccessNameKey
    )
    #expect(
        PermissionFlowResources.localizedStringResource(
            for: PermissionFlowResources.systemAndAppProtectionOverrideNameKey
        ).key == PermissionFlowResources.systemAndAppProtectionOverrideNameKey
    )
}

@Test
func typedDisplaysAnchorBuildsDeepLink() {
    #expect(
        SystemSettingsDestination.displays(anchor: .resolutionSection).url.absoluteString ==
        "x-apple.systempreferences:com.apple.Displays-Settings.extension?resolutionSection"
    )
}

@Test
func typedLoginItemsAnchorBuildsDeepLink() {
    #expect(
        SystemSettingsDestination.loginItems(anchor: .extensionItems).url.absoluteString ==
        "x-apple.systempreferences:com.apple.LoginItems-Settings.extension?ExtensionItems"
    )
    #expect(
        SystemSettingsDestination.loginItems(extensionPointIdentifier: .quickLookPreview).url.absoluteString ==
        "x-apple.systempreferences:com.apple.ExtensionsPreferences?extensionPointIdentifier=com.apple.quicklook.preview"
    )
    #expect(
        SystemSettingsDestination.loginItems(extensionPointIdentifier: "com.apple.quicklook.preview").url.absoluteString ==
        "x-apple.systempreferences:com.apple.ExtensionsPreferences?extensionPointIdentifier=com.apple.quicklook.preview"
    )

    for extensionPointIdentifier in LoginItemsExtensionPointIdentifier.allCases {
        #expect(
            SystemSettingsDestination.loginItems(extensionPointIdentifier: extensionPointIdentifier).url.absoluteString ==
            "x-apple.systempreferences:com.apple.ExtensionsPreferences?extensionPointIdentifier=\(extensionPointIdentifier.rawValue)"
        )
    }
}

@Test
func typedWiFiAnchorBuildsDeepLink() {
    #expect(
        SystemSettingsDestination.wifi.url.absoluteString ==
        "x-apple.systempreferences:com.apple.wifi-settings-extension"
    )
    #expect(
        SystemSettingsDestination.wifi(anchor: .advanced).url.absoluteString ==
        "x-apple.systempreferences:com.apple.wifi-settings-extension?Advanced"
    )
    #expect(
        SystemSettingsDestination.wifi(anchor: .generalDetails).url.absoluteString ==
        "x-apple.systempreferences:com.apple.wifi-settings-extension?General_Details"
    )
    #expect(
        SystemSettingsDestination.wifi(anchor: .generalJoin).url.absoluteString ==
        "x-apple.systempreferences:com.apple.wifi-settings-extension?General_Join"
    )
    #expect(
        SystemSettingsDestination.wifi(anchor: .generalMain).url.absoluteString ==
        "x-apple.systempreferences:com.apple.wifi-settings-extension?General_Main"
    )
}

@Test
func typedVPNAnchorBuildsDeepLink() {
    #expect(
        SystemSettingsDestination.vpn.url.absoluteString ==
        "x-apple.systempreferences:com.apple.NetworkExtensionSettingsUI.NESettingsUIExtension*vpn"
    )
    #expect(
        SystemSettingsDestination.vpn(anchor: .vpn).url.absoluteString ==
        "x-apple.systempreferences:com.apple.NetworkExtensionSettingsUI.NESettingsUIExtension*vpn?VPN"
    )
    #expect(
        SystemSettingsDestination.vpn(anchor: .vpnOnDemand).url.absoluteString ==
        "x-apple.systempreferences:com.apple.NetworkExtensionSettingsUI.NESettingsUIExtension*vpn?VPN%20on%20Demand"
    )
}

@Test
func accessibilityAnchorBuildsDeepLink() {
    #expect(
        SystemSettingsDestination.accessibility.url.absoluteString ==
        "x-apple.systempreferences:com.apple.Accessibility-Settings.extension"
    )
    #expect(
        SystemSettingsDestination.accessibility(anchor: .voiceOver).url.absoluteString ==
        "x-apple.systempreferences:com.apple.Accessibility-Settings.extension?AX_feature.voiceOver"
    )
    #expect(
        SystemSettingsDestination.accessibility(anchor: .spokenContent).url.absoluteString ==
        "x-apple.systempreferences:com.apple.Accessibility-Settings.extension?AX_FEATURE_SPOKENCONTENT"
    )
    #expect(
        SystemSettingsDestination.accessibility(anchor: "AX_ZOOM_MAX_FACTOR").url.absoluteString ==
        "x-apple.systempreferences:com.apple.Accessibility-Settings.extension?AX_ZOOM_MAX_FACTOR"
    )
}

@Test
@MainActor
func controllerAcceptsOnlyUniqueAppBundles() {
    let controller = PermissionFlowController()
    let appURL = URL(fileURLWithPath: "/Applications/Test.app")

    controller.registerDroppedApp(appURL)
    controller.registerDroppedApp(appURL)
    controller.registerDroppedApp(URL(fileURLWithPath: "/tmp/not-an-app.txt"))

    #expect(controller.droppedApps == [appURL])
}

#if os(macOS)
@Test(arguments: PermissionFlowPane.allCases)
func pickerInstructionsAreLimitedToAffectedPanesAndVersions(_ pane: PermissionFlowPane) {
    func guide(_ major: Int, _ minor: Int, _ patch: Int = 0) -> PermissionFlowPane.PickerGuide? {
        pane.pickerGuide(
            operatingSystemVersion: .init(majorVersion: major, minorVersion: minor, patchVersion: patch)
        )
    }

    #expect(guide(26, 5) == nil)
    #expect(guide(27, 2, 1) == nil)
    let affected: [PermissionFlowPane] = [
        .appManagement, .accessibility, .bluetooth, .developerTools,
        .fullDiskAccess, .inputMonitoring, .mediaAppleMusic, .screenRecording
    ]
    let usesPicker = affected.contains(pane)
    #expect((guide(27, 3) != nil) == usesPicker)
    #expect((guide(27, 4) != nil) == usesPicker)
    #expect((guide(28, 0) != nil) == usesPicker)
    if usesPicker {
        #expect(pane.supportsFloatingAuthorizationPanel)
    }
}

@Test
func pickerInstructionsIdentifyTheRightControlsAndApp() throws {
    let version = OperatingSystemVersion(majorVersion: 27, minorVersion: 3, patchVersion: 0)
    let expected: [PermissionFlowPane: String] = [
        .appManagement: "App Management",
        .accessibility: "Recently Requested",
        .bluetooth: "Bluetooth",
        .developerTools: "Developer Tools",
        .fullDiskAccess: "Open Full Disk Access",
        .inputMonitoring: "Input Monitoring",
        .mediaAppleMusic: "Media & Apple Music",
        .screenRecording: "upper +"
    ]
    for (pane, control) in expected {
        let guide = try #require(pane.pickerGuide(operatingSystemVersion: version))
        let instructions = guide.instructions(appName: "Example **测试**", localeIdentifier: "en")
        #expect(instructions.range(of: control) != nil)
        let app = try #require(instructions.range(of: "Example **测试**"))
        #expect(instructions[app].inlinePresentationIntent == .stronglyEmphasized)
    }
    let guide = try #require(PermissionFlowPane.fullDiskAccess.pickerGuide(operatingSystemVersion: version))
    let localized = guide.instructions(appName: "示例", localeIdentifier: "zh-Hans")
    #expect(localized.range(of: "完全磁盘访问权限") != nil)
    #expect(localized.range(of: "示例") != nil)
    let appManagement = try #require(PermissionFlowPane.appManagement.pickerGuide(operatingSystemVersion: version))
    let localizedAppManagement = appManagement.instructions(appName: "示例", localeIdentifier: "zh-Hans")
    #expect(localizedAppManagement.range(of: "App管理") != nil)
    #expect(localizedAppManagement.range(of: "示例") != nil)
    let bluetooth = try #require(PermissionFlowPane.bluetooth.pickerGuide(operatingSystemVersion: version))
    #expect(bluetooth.instructions(appName: "示例", localeIdentifier: "zh-Hans").range(of: "蓝牙") != nil)
    let developerTools = try #require(PermissionFlowPane.developerTools.pickerGuide(operatingSystemVersion: version))
    #expect(developerTools.instructions(appName: "示例", localeIdentifier: "zh-Hans").range(of: "开发者工具") != nil)
    let media = try #require(PermissionFlowPane.mediaAppleMusic.pickerGuide(operatingSystemVersion: version))
    #expect(media.instructions(appName: "示例", localeIdentifier: "zh-Hans").range(of: "媒体与Apple Music") != nil)
}

@Test
@MainActor
func pickerHeaderKeepsItsHeightWhenSettingsLosesFocus() throws {
    let version = OperatingSystemVersion(majorVersion: 27, minorVersion: 3, patchVersion: 0)
    let guide = try #require(PermissionFlowPane.accessibility.pickerGuide(operatingSystemVersion: version))
    let app = URL(fileURLWithPath: "/Applications/Example.app")

    for (locale, width) in [("fr", 470.0), ("ru", 240.0)] {
        let controller = PermissionFlowController(
            configuration: .init(requiredAppURLs: [app], localeIdentifier: locale)
        )
        func headerHeight(frontmost: Bool) -> CGFloat {
            controller.isSettingsFrontmost = frontmost
            let header = PermissionFlowPanelView(controller: controller)
                .header(guide: guide)
                .frame(width: width - 24) // 12 pt of padding on each side
            return NSHostingView(rootView: header).fittingSize.height
        }

        let focused = headerHeight(frontmost: true)
        #expect(focused > 0)
        let unfocused = headerHeight(frontmost: false)
        #expect(unfocused == focused, "Header height changed for \(locale) at \(width) pt")
    }
}

@Test(.enabled(if: PermissionFlowPane.accessibility.pickerGuide() != nil))
@MainActor
func pickerLaunchUsesTheNewLocaleHeightThroughoutTheAnimation() {
    let app = URL(fileURLWithPath: "/Applications/PermissionFlowExampleTestApplication.app")
    let controller = PermissionFlowController(
        configuration: .init(requiredAppURLs: [app], localeIdentifier: "en")
    )
    controller.currentPane = .accessibility
    let panel = FloatingDropPanel(controller: controller)
    defer { panel.close() }

    // Prepare the flight without showing a window or starting a timer.
    let anchor = CGPoint(x: 120, y: 400)
    let settings = CGRect(x: 100, y: 290, width: 700, height: 640)
    panel.prepareLaunch(from: anchor, to: settings.offsetBy(dx: 0, dy: 80))
    panel.snap(to: settings)
    let english = panel.launchFrame(at: 1)
    controller.setLocaleIdentifier("fr")
    panel.updateLocaleIdentifier("fr")
    let halfway = panel.launchFrame(at: 0.5)
    let destination = panel.launchFrame(at: 1)

    panel.prepareLaunch(from: anchor, to: settings)
    let french = panel.launchFrame(at: 1)
    #expect(french.height > english.height)
    #expect(halfway.size == french.size)
    #expect(destination == french)
}

@Test
@MainActor
func pickerCopiesThePreferredAppAsAPlainFilePath() throws {
    let app = URL(fileURLWithPath: "/Applications/Example 测试.app")
    let controller = PermissionFlowController(configuration: .init(requiredAppURLs: [app]))
    let pasteboard = NSPasteboard.withUniqueName()
    defer { pasteboard.releaseGlobally() }

    let preferred = try #require(controller.preferredAppURL)
    #expect(AppPathCopyView.copyPath(preferred, to: pasteboard))
    #expect(pasteboard.string(forType: .string) == app.path)

    let remote = try #require(URL(string: "https://example.com/Other.app"))
    #expect(!AppPathCopyView.copyPath(remote, to: pasteboard))
    #expect(pasteboard.string(forType: .string) == app.path)
}

@Test
@MainActor
func statusStoreInitPublishesRealStatesWithoutASecondWrite() {
    let store = PermissionFlowStatusStore(
        panes: [.accessibility],
        refreshOnAppActivation: false
    )

    let expected = PermissionStatusRegistry.provider(for: .accessibility).authorizationState()
    #expect(store.states[.accessibility] == expected)
    #expect(store.state(for: .accessibility) == expected)
}

@Test
@MainActor
func statusStoreRefreshDoesNotPublishWhenStatesAreUnchanged() {
    let store = PermissionFlowStatusStore(
        panes: [.accessibility],
        refreshOnAppActivation: false
    )
    var publishCount = 0
    let cancellable = store.objectWillChange.sink { _ in
        publishCount += 1
    }

    store.refresh()
    store.refresh(.accessibility)

    #expect(publishCount == 0)
    _ = cancellable
}

@Test
@MainActor
func statusStoreTrackSeedsMissingPanesWithoutImmediateRefresh() {
    let store = PermissionFlowStatusStore(
        panes: [.accessibility],
        refreshOnAppActivation: false
    )
    var publishCount = 0
    let cancellable = store.objectWillChange.sink { _ in
        publishCount += 1
    }

    store.track([.accessibility, .fullDiskAccess], refreshImmediately: false)

    #expect(store.states[.fullDiskAccess] == .checking)
    #expect(publishCount == 1)

    store.track([.accessibility, .fullDiskAccess], refreshImmediately: false)
    #expect(publishCount == 1)
    _ = cancellable
}

@Test
@MainActor
func statusStoreRefreshesWhenAppBecomesActive() async {
    let pane = PermissionFlowPane.appManagement
    let previous = PermissionStatusRegistry.provider(for: pane)
    let mock = MutablePermissionStatusProvider(authorizationStateValue: .notGranted)
    PermissionStatusRegistry.register(provider: mock, for: pane)
    defer { PermissionStatusRegistry.register(provider: previous, for: pane) }

    let store = PermissionFlowStatusStore(panes: [pane], refreshOnAppActivation: true)
    #expect(store.states[pane] == .notGranted)

    mock.authorizationStateValue = .granted
    NotificationCenter.default.post(name: NSApplication.didBecomeActiveNotification, object: nil)

    for _ in 0..<5 {
        if store.states[pane] == .granted { break }
        await waitForNextRunLoop()
    }

    #expect(store.states[pane] == .granted)
}

private final class MutablePermissionStatusProvider: PermissionStatusProviding, @unchecked Sendable {
    var capability: PermissionStatusCapability { .preflightSupported }
    var authorizationStateValue: PermissionAuthorizationState

    init(authorizationStateValue: PermissionAuthorizationState) {
        self.authorizationStateValue = authorizationStateValue
    }

    func authorizationState() -> PermissionAuthorizationState {
        authorizationStateValue
    }
}

@MainActor
private func waitForNextRunLoop() async {
    await withCheckedContinuation { continuation in
        DispatchQueue.main.async {
            continuation.resume()
        }
    }
}
#endif


