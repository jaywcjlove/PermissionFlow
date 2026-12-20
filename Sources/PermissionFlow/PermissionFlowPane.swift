#if os(macOS)
import Foundation
import SystemSettingsKit

@available(macOS 13.0, *)
public enum PermissionFlowPane: String, CaseIterable, Codable, Sendable {
    /// App Management permissions list.
    case appManagement
    /// Accessibility permissions list.
    ///
    /// System Settings labels this page "Accessibility" before macOS 27,
    /// "Device Control and Data Access" on macOS 27.0 through 27.2, and
    /// "System & App Protection Override" on macOS 27.3 and later.
    /// The deeplink remains `Privacy_Accessibility`.
    case accessibility
    /// Bluetooth permissions list.
    case bluetooth
    /// Calendars permissions list.
    ///
    /// Requires calendar usage description keys in the host `Info.plist`.
    /// Does not use the floating drag panel; opens System Settings only.
    case calendars
    /// Camera permissions list.
    ///
    /// Requires `NSCameraUsageDescription` in the host `Info.plist`.
    /// Does not use the floating drag panel; opens System Settings only.
    case camera
    /// Developer Tools permissions list.
    case developerTools
    /// Full Disk Access permissions list.
    case fullDiskAccess
    /// Input Monitoring permissions list.
    case inputMonitoring
    /// Media & Apple Music permissions list.
    case mediaAppleMusic
    /// Microphone permissions list.
    case microphone
    /// Reminders permissions list.
    ///
    /// Requires reminders usage description keys in the host `Info.plist`.
    /// Does not use the floating drag panel; opens System Settings only.
    case reminders
    /// Screen Recording permissions list.
    case screenRecording

    /// The matching typed Privacy & Security anchor in SystemSettingsKit.
    public var privacyAnchor: PrivacySecurityAnchor {
        switch self {
        case .appManagement: .privacyAppBundles
        case .accessibility: .privacyAccessibility
        case .bluetooth: .privacyBluetooth
        case .calendars: .privacyCalendars
        case .camera: .privacyCamera
        case .developerTools: .privacyDevTools
        case .fullDiskAccess: .privacyAllFiles
        case .inputMonitoring: .privacyListenEvent
        case .mediaAppleMusic: .privacyMedia
        case .microphone: .privacyMicrophone
        case .reminders: .privacyReminders
        case .screenRecording: .privacyScreenCapture
        }
    }

    /// Whether this pane supports the floating authorization guide.
    public var supportsFloatingAuthorizationPanel: Bool {
        switch self {
        case .calendars, .camera, .microphone, .reminders:
            false
        default:
            true
        }
    }

    struct PickerGuide {
        let key: String
        let fallback: String

        func instructions(appName: String, localeIdentifier: String?) -> AttributedString {
            var text = AttributedString(PermissionFlowLocalizer.string(
                key, defaultValue: fallback, localeIdentifier: localeIdentifier
            ))
            // Insert the literal name at the placeholder, even when the same
            // word occurs in the pane title or the name contains Markdown.
            if let placeholder = text.range(of: "%@") {
                var name = AttributedString(appName)
                name.inlinePresentationIntent = .stronglyEmphasized
                text.replaceSubrange(placeholder, with: name)
            }
            return text
        }
    }

    /// A nil result keeps the existing panel behavior. Keep the version
    /// boundary here so we can narrow it if Settings restores drag support.
    func pickerGuide(
        operatingSystemVersion version: OperatingSystemVersion = ProcessInfo.processInfo.operatingSystemVersion
    ) -> PickerGuide? {
        guard (version.majorVersion, version.minorVersion) >= (27, 3) else { return nil }

        switch self {
        case .appManagement:
            return PickerGuide(
                key: "permission_flow.picker.app_management",
                fallback: "Turn on %@ in App Management. If it’s missing, click + to add it."
            )
        case .accessibility:
            return PickerGuide(
                key: "permission_flow.picker.accessibility",
                fallback: "Click + in System & App Protection Override. Select %@ under Recently Requested or click Choose App…"
            )
        case .bluetooth:
            return PickerGuide(
                key: "permission_flow.picker.bluetooth",
                fallback: "Turn on %@ in Bluetooth. If it’s missing, click + to add it."
            )
        case .developerTools:
            return PickerGuide(
                key: "permission_flow.picker.developer_tools",
                fallback: "Turn on %@ in Developer Tools. If it’s missing, click + to add it."
            )
        case .fullDiskAccess:
            return PickerGuide(
                key: "permission_flow.picker.full_disk_access",
                fallback: "Open Full Disk Access if needed. Select %@ or click + to add it."
            )
        case .inputMonitoring:
            return PickerGuide(
                key: "permission_flow.picker.input_monitoring",
                fallback: "Turn on %@ in Input Monitoring. If it’s missing, click + to add it."
            )
        case .mediaAppleMusic:
            return PickerGuide(
                key: "permission_flow.picker.media_apple_music",
                fallback: "Turn on %@ in Media & Apple Music. If it’s missing, click + to add it."
            )
        case .screenRecording:
            return PickerGuide(
                key: "permission_flow.picker.screen_recording",
                fallback: "For screen recording, turn on %@ in the upper list. Use the upper + to add it."
            )
        default:
            return nil
        }
    }

    /// Deep link to the corresponding page inside System Settings.
    public var settingsURL: URL {
        SystemSettingsDestination.privacy(anchor: privacyAnchor).url
    }

    /// Whether System Settings labels the Accessibility privacy page
    /// "Device Control and Data Access".
    ///
    /// That label is used on macOS 27.0 through 27.2. macOS 27.3 and later
    /// use "System & App Protection Override". The settings URL and
    /// `Privacy_Accessibility` anchor did not change.
    static func usesDeviceControlAndDataAccessTitle(
        operatingSystemVersion: OperatingSystemVersion = ProcessInfo.processInfo.operatingSystemVersion
    ) -> Bool {
        PermissionFlowResources.accessibilityName(operatingSystemVersion: operatingSystemVersion)
            == PermissionFlowResources.deviceControlAndDataAccessNameKey
    }

    /// Returns the localized permission name for the requested locale.
    func localizedTitle(
        localeIdentifier: String?,
        operatingSystemVersion: OperatingSystemVersion = ProcessInfo.processInfo.operatingSystemVersion
    ) -> String {
        switch self {
        case .appManagement:
            return PermissionFlowLocalizer.string(
                "permission_flow.pane.app_management",
                defaultValue: "App Management",
                localeIdentifier: localeIdentifier
            )
        case .accessibility:
            let nameKey = PermissionFlowResources.accessibilityName(
                operatingSystemVersion: operatingSystemVersion
            )
            let defaultValue = Self.accessibilityTitleDefault(for: nameKey)
            return PermissionFlowLocalizer.string(
                nameKey,
                defaultValue: defaultValue,
                localeIdentifier: localeIdentifier
            )
        case .bluetooth:
            return PermissionFlowLocalizer.string(
                "permission_flow.pane.bluetooth",
                defaultValue: "Bluetooth",
                localeIdentifier: localeIdentifier
            )
        case .calendars:
            return PermissionFlowLocalizer.string(
                "permission_flow.pane.calendars",
                defaultValue: "Calendars",
                localeIdentifier: localeIdentifier
            )
        case .camera:
            return PermissionFlowLocalizer.string(
                "permission_flow.pane.camera",
                defaultValue: "Camera",
                localeIdentifier: localeIdentifier
            )
        case .developerTools:
            return PermissionFlowLocalizer.string(
                "permission_flow.pane.developer_tools",
                defaultValue: "Developer Tools",
                localeIdentifier: localeIdentifier
            )
        case .fullDiskAccess:
            return PermissionFlowLocalizer.string(
                "permission_flow.pane.full_disk_access",
                defaultValue: "Full Disk Access",
                localeIdentifier: localeIdentifier
            )
        case .inputMonitoring:
            return PermissionFlowLocalizer.string(
                "permission_flow.pane.input_monitoring",
                defaultValue: "Input Monitoring",
                localeIdentifier: localeIdentifier
            )
        case .mediaAppleMusic:
            return PermissionFlowLocalizer.string(
                "permission_flow.pane.media_apple_music",
                defaultValue: "Media & Apple Music",
                localeIdentifier: localeIdentifier
            )
        case .microphone:
            return PermissionFlowLocalizer.string(
                "permission_flow.pane.microphone",
                defaultValue: "Microphone",
                localeIdentifier: localeIdentifier
            )
        case .reminders:
            return PermissionFlowLocalizer.string(
                "permission_flow.pane.reminders",
                defaultValue: "Reminders",
                localeIdentifier: localeIdentifier
            )
        case .screenRecording:
            return PermissionFlowLocalizer.string(
                "permission_flow.pane.screen_recording",
                defaultValue: "Screen Recording",
                localeIdentifier: localeIdentifier
            )
        }
    }

    private static func accessibilityTitleDefault(for nameKey: String) -> String {
        switch nameKey {
        case PermissionFlowResources.systemAndAppProtectionOverrideNameKey:
            "System & App Protection Override"
        case PermissionFlowResources.deviceControlAndDataAccessNameKey:
            "Device Control and Data Access"
        default:
            "Accessibility"
        }
    }
}
#endif
