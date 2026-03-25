import CoreImage
import JuliaKit
import SwiftUI

/// Full-screen fractal view rendered on the AirPlay external display.
struct ExternalFractalView: View {
  @EnvironmentObject var camera: CameraManager
  private let ciContext = CIContext()

  var body: some View {
    GeometryReader { _ in
      if let ciImage = camera.ciImage,
        let cgImage = ciContext.createCGImage(ciImage, from: ciImage.extent)
      {
        let uiImage = UIImage(cgImage: cgImage)
        Image(uiImage: uiImage)
          .resizable()
          .scaledToFill()
          .ignoresSafeArea()
      } else {
        Color.black
          .ignoresSafeArea()
      }
    }
    .ignoresSafeArea()
  }
}
