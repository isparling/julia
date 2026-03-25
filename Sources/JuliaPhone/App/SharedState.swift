import JuliaKit
import SwiftUI

/// Shared state accessible to both the main phone scene and the external display scene.
@MainActor
final class SharedState: ObservableObject {
  static let shared = SharedState()

  let camera = CameraManager()
  @Published var isExternalDisplayConnected = false

  private init() {}
}
