import SwiftUI

@main
struct SnapCamApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Window("SnapCam", id: "main") {
            ContentView()
                .environmentObject(appDelegate.cameraManager)
                .frame(minWidth: 420, minHeight: 360)
        }
        .defaultSize(width: 640, height: 520)

        MenuBarExtra("SnapCam", systemImage: "camera.fill") {
            MenuBarView()
                .environmentObject(appDelegate.cameraManager)
        }
    }
}

struct MenuBarView: View {
    @Environment(\.openWindow) private var openWindow
    @EnvironmentObject var camera: CameraManager

    var body: some View {
        Button("Show Window") {
            openWindow(id: "main")
            NSApp.activate(ignoringOtherApps: true)
        }
        Divider()
        if camera.isConnected {
            Button("Snap Photo") { camera.snapAndCopy() }
            Button("Disconnect Camera") { camera.disconnect() }
        } else {
            Button("Connect Camera") { camera.connect() }
                .disabled(!camera.isDeviceAvailable)
        }
        Divider()
        Button("Quit") { NSApp.terminate(nil) }
    }
}
