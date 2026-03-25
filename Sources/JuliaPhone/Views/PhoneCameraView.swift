import AVKit
import CoreImage
import JuliaKit
import SwiftUI

struct PhoneCameraView: View {
  @EnvironmentObject var camera: CameraManager
  @EnvironmentObject var state: SharedState
  @State private var showControls = true
  private let ciContext = CIContext()

  var body: some View {
    ZStack {
      Color.black.ignoresSafeArea()

      // Camera/fractal feed
      GeometryReader { geo in
        if let ciImage = camera.ciImage,
          let cgImage = ciContext.createCGImage(ciImage, from: ciImage.extent)
        {
          let uiImage = UIImage(cgImage: cgImage)

          if state.isExternalDisplayConnected {
            // External display mode: show small preview + prominent controls
            VStack(spacing: 0) {
              Image(uiImage: uiImage)
                .resizable()
                .scaledToFit()
                .frame(height: geo.size.height * 0.35)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.top, 8)

              controlPanel
                .padding(.top, 12)

              Spacer()
            }
          } else {
            // Standalone mode: full-screen fractal with overlay controls
            let imageSize = CGSize(
              width: ciImage.extent.width, height: ciImage.extent.height)
            let fittedRect = fittedImageRect(imageSize: imageSize, in: geo.size)

            ZStack {
              Image(uiImage: uiImage)
                .resizable()
                .scaledToFit()
                .gesture(
                  DragGesture(minimumDistance: 0)
                    .onChanged { value in
                      camera.center = normalizedPoint(
                        from: value.location,
                        in: geo.size,
                        fittedRect: fittedRect
                      )
                    }
                )

              // Tap to toggle controls
              Color.clear
                .contentShape(Rectangle())
                .onTapGesture { showControls.toggle() }
                .allowsHitTesting(showControls ? false : true)
            }

            if showControls {
              VStack {
                Spacer()
                controlPanel
              }
              .transition(.move(edge: .bottom))
            }
          }
        } else {
          VStack(spacing: 16) {
            ProgressView()
              .tint(.white)
            Text("Starting camera...")
              .foregroundStyle(.white)
          }
        }
      }
    }
    .animation(.easeInOut(duration: 0.2), value: showControls)
    .statusBarHidden(!showControls)
  }

  // MARK: - Control Panel

  private var controlPanel: some View {
    VStack(spacing: 12) {
      // AirPlay status / route picker
      HStack {
        AirPlayPickerView()
          .frame(width: 44, height: 44)

        if state.isExternalDisplayConnected {
          Label("AirPlay Connected", systemImage: "airplayvideo")
            .font(.caption)
            .foregroundStyle(.green)
        } else {
          Text("Tap to connect AirPlay display")
            .font(.caption)
            .foregroundStyle(.secondary)
        }

        Spacer()
      }
      .padding(.horizontal)

      // Camera selection (if multiple)
      if camera.availableCameras.count > 1 {
        Picker(
          "Camera",
          selection: Binding(
            get: { camera.selectedCamera?.uniqueID ?? "" },
            set: { newID in
              if let device = camera.availableCameras.first(where: { $0.uniqueID == newID }) {
                camera.selectCamera(device)
              }
            }
          )
        ) {
          ForEach(camera.availableCameras, id: \.uniqueID) { device in
            Text(device.localizedName).tag(device.uniqueID)
          }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal)
      }

      // Warp function + AA
      HStack(spacing: 16) {
        Picker("Function", selection: $camera.warpFunction) {
          ForEach(WarpFunction.allCases) { fn in
            Text(fn.rawValue).tag(fn)
          }
        }
        .pickerStyle(.segmented)

        Picker("AA", selection: $camera.antialiasingMode) {
          ForEach(AntialiasingMode.allCases) { mode in
            Text(mode.rawValue).tag(mode)
          }
        }
        .pickerStyle(.menu)
      }
      .padding(.horizontal)

      // Zoom slider
      HStack(spacing: 8) {
        Text("Zoom")
          .font(.caption)
        Slider(value: $camera.zoomLevel, in: 1.0...1.5, step: 0.01)
        Text(String(format: "%.0f%%", (camera.zoomLevel - 1) * 100))
          .font(.caption)
          .frame(width: 30)
      }
      .padding(.horizontal)

      // Effect toggles
      HStack(spacing: 16) {
        Toggle("Chromatic", isOn: $camera.chromaticAberrationEnabled)
          .toggleStyle(.button)
          .font(.caption)

        Toggle("Neutral Tint", isOn: $camera.temperatureTintEnabled)
          .toggleStyle(.button)
          .font(.caption)

        Spacer()
      }
      .padding(.horizontal)
    }
    .padding(.vertical, 12)
    .background(.ultraThinMaterial)
    .clipShape(RoundedRectangle(cornerRadius: 16))
    .padding(.horizontal, 8)
    .padding(.bottom, 8)
  }

  // MARK: - Geometry Helpers

  private func fittedImageRect(imageSize: CGSize, in viewSize: CGSize) -> CGRect {
    let imageAspect = imageSize.width / imageSize.height
    let viewAspect = viewSize.width / viewSize.height

    let fittedSize: CGSize
    if imageAspect > viewAspect {
      fittedSize = CGSize(width: viewSize.width, height: viewSize.width / imageAspect)
    } else {
      fittedSize = CGSize(width: viewSize.height * imageAspect, height: viewSize.height)
    }

    let origin = CGPoint(
      x: (viewSize.width - fittedSize.width) / 2,
      y: (viewSize.height - fittedSize.height) / 2
    )
    return CGRect(origin: origin, size: fittedSize)
  }

  private func normalizedPoint(from viewPoint: CGPoint, in viewSize: CGSize, fittedRect: CGRect)
    -> CGPoint
  {
    let x = (viewPoint.x - fittedRect.origin.x) / fittedRect.width
    let y = 1.0 - (viewPoint.y - fittedRect.origin.y) / fittedRect.height
    return CGPoint(
      x: min(max(x, 0), 1),
      y: min(max(y, 0), 1)
    )
  }
}
