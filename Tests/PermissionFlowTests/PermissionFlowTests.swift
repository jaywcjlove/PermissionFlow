import Combine
import Foundation
import Testing
@testable import PermissionFlow
@testable import SystemSettingsKit
#if os(macOS)
import AppKit
@testable import PermissionFlowStatusStore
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
func fullDiskAccessAnchorNeedsDirectNavigationStartingWithMacOS273() {
    let macOS272 = OperatingSystemVersion(majorVersion: 27, minorVersion: 2, patchVersion: 0)
    let macOS273 = OperatingSystemVersion(majorVersion: 27, minorVersion: 3, patchVersion: 0)
    let macOS28 = OperatingSystemVersion(majorVersion: 28, minorVersion: 0, patchVersion: 0)
    let fullDiskAccessURL = PermissionFlowPane.fullDiskAccess.settingsURL
    let accessibilityURL = PermissionFlowPane.accessibility.settingsURL

    #expect(FullDiskAccessSettingsOpener.requiresDirectNavigation(operatingSystemVersion: macOS272) == false)
    #expect(FullDiskAccessSettingsOpener.requiresDirectNavigation(operatingSystemVersion: macOS273))
    #expect(FullDiskAccessSettingsOpener.requiresDirectNavigation(operatingSystemVersion: macOS28))
    #expect(FullDiskAccessSettingsOpener.needsFallback(url: fullDiskAccessURL, operatingSystemVersion: macOS272) == false)
    #expect(FullDiskAccessSettingsOpener.needsFallback(url: fullDiskAccessURL, operatingSystemVersion: macOS273))
    #expect(FullDiskAccessSettingsOpener.needsFallback(url: accessibilityURL, operatingSystemVersion: macOS273) == false)
}

@Test
func fullDiskAccessNavigatorIdentifierFollowsSystemLocalization() {
    let table = [
        "en": ["ALL_FILES": "Full Disk Access"],
        "zh_CN": ["ALL_FILES": "完全磁盘访问权限"],
        "zh_HK": ["ALL_FILES": "完全取用磁碟 HK"],
        "zh_TW": ["ALL_FILES": "完全取用磁碟"],
        "ja": ["ALL_FILES": "フルディスクアクセス"],
    ]

    #expect(
        FullDiskAccessSettingsOpener.localizedTitle(in: table, preferredLanguages: ["en"])
            == "Full Disk Access"
    )
    #expect(
        FullDiskAccessSettingsOpener.localizedTitle(in: table, preferredLanguages: ["zh-Hans"])
            == "完全磁盘访问权限"
    )
    #expect(
        FullDiskAccessSettingsOpener.localizedTitle(in: table, preferredLanguages: ["zh-Hant-TW"])
            == "完全取用磁碟"
    )
    #expect(
        FullDiskAccessSettingsOpener.localizedTitle(in: table, preferredLanguages: ["zh-Hant-HK"])
            == "完全取用磁碟 HK"
    )
    #expect(
        FullDiskAccessSettingsOpener.localizedTitle(in: table, preferredLanguages: ["ja-JP"])
            == "フルディスクアクセス"
    )
    #expect(
        FullDiskAccessSettingsOpener.localizedTitle(in: table, preferredLanguages: ["fr"])
            == "Full Disk Access"
    )

    #expect(
        FullDiskAccessSettingsOpener.matchesNavigatorIdentifier(
            "Full Disk Access_Navigator",
            localizedTitle: "Full Disk Access"
        )
    )
    #expect(
        FullDiskAccessSettingsOpener.matchesNavigatorIdentifier(
            "Full Disk Access_Navigator, 7",
            localizedTitle: "Full Disk Access"
        )
    )
    #expect(
        FullDiskAccessSettingsOpener.matchesNavigatorIdentifier(
            "Files & Folders_Navigator",
            localizedTitle: "Full Disk Access"
        ) == false
    )
}

@Test
func fullDiskAccessSelectionScriptCompiles() {
    let source = FullDiskAccessSettingsOpener.selectionScript(titles: [
        "Full Disk Access",
        "完全磁盘访问权限",
        "Quote \"and\\slash",
    ])
    #expect(source.contains("\"Full Disk Access_Navigator\""))
    #expect(source.contains("\"完全磁盘访问权限_Navigator\""))
    #expect(source.contains("\"Quote \\\"and\\\\slash_Navigator\""))
    #expect(source.contains("scroll area 1 of group 1 of group 3 of splitter group 1 of group 1"))
    #expect(FullDiskAccessSettingsOpener.appleScriptString("a\nb") == "\"a\\nb\"")

    var errorInfo: NSDictionary?
    let script = NSAppleScript(source: source)
    #expect(script?.compileAndReturnError(&errorInfo) == true)
    #expect(errorInfo == nil)

    let targeted = FullDiskAccessSettingsOpener.selectionScript(
        titles: ["Full Disk Access"],
        settingsProcessIdentifier: 123
    )
    #expect(targeted.contains("unix id is 123"))
    var targetedError: NSDictionary?
    #expect(NSAppleScript(source: targeted)?.compileAndReturnError(&targetedError) == true)
    #expect(targetedError == nil)
}

@Test
func accessibilityPaneTitleFollowsSystemSettingsRename() {
    let macOS26 = OperatingSystemVersion(majorVersion: 26, minorVersion: 0, patchVersion: 0)
    let macOS27 = OperatingSystemVersion(majorVersion: 27, minorVersion: 0, patchVersion: 0)

    #expect(
        PermissionFlowResources.accessibilityName(operatingSystemVersion: macOS26)
            == PermissionFlowResources.accessibilityNameKey
    )
    #expect(
        PermissionFlowResources.accessibilityName(operatingSystemVersion: macOS27)
            == PermissionFlowResources.deviceControlAndDataAccessNameKey
    )
    #expect(PermissionFlowResources.accessibilityNameKey == "permission_flow.pane.accessibility")
    #expect(
        PermissionFlowResources.deviceControlAndDataAccessNameKey
            == "permission_flow.pane.device_control_and_data_access"
    )

    #expect(PermissionFlowPane.usesDeviceControlAndDataAccessTitle(operatingSystemVersion: macOS26) == false)
    #expect(PermissionFlowPane.usesDeviceControlAndDataAccessTitle(operatingSystemVersion: macOS27))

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
            localeIdentifier: "zh-Hans",
            operatingSystemVersion: macOS27
        ) == "设备控制和数据访问"
    )
    #expect(
        PermissionFlowPane.accessibility.localizedTitle(
            localeIdentifier: "zh-Hant",
            operatingSystemVersion: macOS27
        ) == "裝置控制和資料取用"
    )
    #expect(
        PermissionFlowResources.accessibilityNameResource(operatingSystemVersion: macOS26).key
            == PermissionFlowResources.accessibilityNameKey
    )
    #expect(
        PermissionFlowResources.accessibilityNameResource(operatingSystemVersion: macOS27).key
            == PermissionFlowResources.deviceControlAndDataAccessNameKey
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
    let currentNameKey = PermissionFlowResources.accessibilityName()
    let currentName = PermissionFlowResources.localizedString(for: currentNameKey, localeIdentifier: "en")
    #expect(currentName == "Accessibility" || currentName == "Device Control and Data Access")
    #expect(
        PermissionFlowResources.localizedStringResource(for: PermissionFlowResources.accessibilityNameKey).key
            == PermissionFlowResources.accessibilityNameKey
    )
    #expect(
        PermissionFlowResources.localizedStringResource(
            for: PermissionFlowResources.deviceControlAndDataAccessNameKey
        ).key == PermissionFlowResources.deviceControlAndDataAccessNameKey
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


