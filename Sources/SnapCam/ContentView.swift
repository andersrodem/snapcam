import SwiftUI

struct ContentView: View {
    @EnvironmentObject var camera: CameraManager
    @State private var showFlash = false

    var body: some View {
        VStack(spacing: 0) {
            // Live camera preview with snap overlay
            ZStack {
                if camera.isSessionRunning {
                    CameraPreview(session: camera.captureSession)
                        .background(.black)
                } else {
                    placeholderView
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color(nsColor: .controlBackgroundColor))
                }

                // Snapped image freeze-frame
                if let image = camera.snappedImage {
                    Image(nsImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)

                    // "Copied" badge
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            Label("Copied", systemImage: "checkmark.circle.fill")
                                .font(.caption.bold())
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 6))
                                .padding(8)
                        }
                    }
                }

                // White flash on snap
                if showFlash {
                    Color.white
                }
            }
            .aspectRatio(16.0 / 9.0, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.secondary.opacity(0.2)))
            .padding([.top, .horizontal])
            .onChange(of: camera.snappedImage != nil) {
                guard camera.snappedImage != nil else { return }
                // Brief white flash
                withAnimation(.easeOut(duration: 0.15)) { showFlash = true }
                withAnimation(.easeOut(duration: 0.15).delay(0.1)) { showFlash = false }
                // Clear the frozen image after 2s
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    withAnimation(.easeOut(duration: 0.4)) {
                        camera.snappedImage = nil
                    }
                }
            }

            Spacer().frame(height: 16)

            // Status + connect/disconnect
            HStack {
                Image(systemName: camera.isSessionRunning ? "iphone" : "iphone.slash")
                    .foregroundStyle(camera.isSessionRunning ? .green : .secondary)
                Text(camera.deviceName ?? "No camera")
                    .foregroundStyle(camera.isDeviceAvailable ? .primary : .secondary)
                Spacer()

                if camera.isConnected {
                    Button("Disconnect") { camera.disconnect() }
                        .controlSize(.small)
                } else {
                    Button("Connect") { camera.connect() }
                        .controlSize(.small)
                        .disabled(!camera.isDeviceAvailable)
                }
            }
            .padding(.horizontal)

            Spacer().frame(height: 16)

            // Snap button
            Button(action: { camera.snapAndCopy() }) {
                Label("Snap to Clipboard", systemImage: "camera.shutter.button")
                    .frame(maxWidth: .infinity)
            }
            .controlSize(.large)
            .keyboardShortcut(.return)
            .disabled(!camera.isSessionRunning)
            .padding(.horizontal)

            Spacer().frame(height: 12)

            // Feedback + hotkey hint
            HStack {
                if let result = camera.lastResult {
                    Group {
                        switch result {
                        case .success(let bytes):
                            Label("Copied (\(bytes / 1024) KB)", systemImage: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                        case .failure(let msg):
                            Label(msg, systemImage: "exclamationmark.triangle.fill")
                                .foregroundStyle(.orange)
                        }
                    }
                    .font(.caption)
                }
                Spacer()
                Text("\u{21E7}\u{2303}\u{2325}\u{2318} Space")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
    }

    private var placeholderView: some View {
        VStack(spacing: 12) {
            Image(systemName: camera.isDeviceAvailable ? "iphone.radiowaves.left.and.right" : "iphone.slash")
                .font(.system(size: 40))
                .foregroundStyle(.secondary)

            if camera.isConnected {
                Text("Starting camera...")
                    .foregroundStyle(.secondary)
            } else if camera.isDeviceAvailable {
                Text("Camera available — tap Connect")
                    .foregroundStyle(.secondary)
            } else {
                Text("No iPhone camera detected")
                    .foregroundStyle(.secondary)
                Text("Make sure your iPhone is nearby with Bluetooth & WiFi on")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
    }
}
