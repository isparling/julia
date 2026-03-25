import SwiftUI

@MainActor
final class ExternalDisplaySceneDelegate: UIResponder, UIWindowSceneDelegate {
  var window: UIWindow?

  nonisolated func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    guard let windowScene = scene as? UIWindowScene else { return }

    let window = UIWindow(windowScene: windowScene)
    let fractalView = ExternalFractalView()
      .environmentObject(SharedState.shared.camera)
    window.rootViewController = UIHostingController(rootView: fractalView)
    window.makeKeyAndVisible()

    Task { @MainActor in
      self.window = window
      SharedState.shared.isExternalDisplayConnected = true
      let screenBounds = windowScene.screen.bounds
      print("External display connected: \(screenBounds.width)x\(screenBounds.height)")
    }
  }

  nonisolated func sceneDidDisconnect(_ scene: UIScene) {
    Task { @MainActor in
      self.window = nil
      SharedState.shared.isExternalDisplayConnected = false
      print("External display disconnected")
    }
  }
}
