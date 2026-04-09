import AppKit

enum ClipboardManager {
    static func copy(_ jpegData: Data) {
        guard let image = NSImage(data: jpegData) else { return }
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.writeObjects([image])
    }
}
