import AVKit
import SwiftUI

/// Wraps AVRoutePickerView so the user can select an AirPlay destination.
struct AirPlayPickerView: UIViewRepresentable {
  func makeUIView(context: Context) -> AVRoutePickerView {
    let picker = AVRoutePickerView()
    picker.tintColor = .white
    picker.activeTintColor = .systemBlue
    // Prioritize video routes (AirPlay displays)
    picker.prioritizesVideoDevices = true
    return picker
  }

  func updateUIView(_ uiView: AVRoutePickerView, context: Context) {}
}
