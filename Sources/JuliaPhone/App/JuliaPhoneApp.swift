import SwiftUI
import JuliaKit

@main
struct JuliaPhoneApp: App {
  @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

  var body: some Scene {
    WindowGroup {
      PhoneCameraView()
        .environmentObject(SharedState.shared.camera)
        .environmentObject(SharedState.shared)
    }
  }
}
