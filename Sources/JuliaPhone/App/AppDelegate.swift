import UIKit

@MainActor
final class AppDelegate: NSObject, UIApplicationDelegate {
  nonisolated func application(
    _ application: UIApplication,
    configurationForConnecting connectingSceneSession: UISceneSession,
    options: UIScene.ConnectionOptions
  ) -> UISceneConfiguration {
    if connectingSceneSession.role == .windowExternalDisplayNonInteractive {
      let config = UISceneConfiguration(
        name: "External Display",
        sessionRole: connectingSceneSession.role
      )
      config.delegateClass = ExternalDisplaySceneDelegate.self
      return config
    }
    return UISceneConfiguration(
      name: "Default",
      sessionRole: connectingSceneSession.role
    )
  }
}
