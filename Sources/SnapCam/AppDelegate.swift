import AppKit

class AppDelegate: NSObject, NSApplicationDelegate {
    let cameraManager = CameraManager()
    private let hotkeyManager = HotkeyManager()

    func applicationDidFinishLaunching(_ notification: Notification) {
        hotkeyManager.onHotkey = { [weak self] in
            self?.cameraManager.snapAndCopy()
        }
        hotkeyManager.register()
        cameraManager.startDiscovery()
    }
}
