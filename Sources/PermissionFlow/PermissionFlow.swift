#if os(macOS)
import SystemSettingsKit

@available(macOS 13.0, *)
public enum PermissionFlow {
    /// Semantic version of the PermissionFlow package.
    public static let version = SystemSettings.version

    /// Creates the object that owns System Settings navigation, window
    /// tracking, and the floating drag panel lifecycle.
    @MainActor
    public static func makeController(
        configuration: PermissionFlowConfiguration = .init()
    ) -> PermissionFlowController {
        PermissionFlowController(configuration: configuration)
    }
}
#endif
