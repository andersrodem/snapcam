# SnapCam

A macOS menu bar app that captures a photo from your iPhone via Continuity Camera, compresses it, and copies it to the clipboard.

![macOS 14+](https://img.shields.io/badge/macOS-14%2B-blue)
![Swift](https://img.shields.io/badge/Swift-5.9-orange)

## What it does

1. Your iPhone acts as a wireless camera via Continuity Camera
2. You see a live preview and position the shot
3. Press **Snap** (or the global hotkey) and the photo lands on your clipboard
4. Paste it wherever you need it

The image is automatically resized (1500px max) and compressed to JPEG (~300-500 KB) -- perfect for pasting into chats, docs, or AI tools.

## Requirements

- macOS 14 Sonoma or later
- iPhone and Mac on the same Apple ID
- Bluetooth + WiFi enabled on both devices
- iPhone nearby and unlocked

## Install

```bash
git clone https://github.com/andersrodem/snapcam.git
cd snapcam
make install
```

This builds the binary, creates `SnapCam.app` in `/Applications`, and installs it. Launch from Finder or:

```bash
open /Applications/SnapCam.app
```

To uninstall:

```bash
make uninstall
```

## Usage

1. Open SnapCam -- a window and menu bar icon appear
2. Click **Connect** when your iPhone is detected
3. Position your phone using the live preview
4. Click **Snap to Clipboard** or press **Return**
5. Click **Disconnect** when done to free your phone

### Global hotkey

**Shift + Ctrl + Opt + Cmd + Space** snaps a photo from anywhere, even when SnapCam is in the background.

### Menu bar

The camera icon in the menu bar lets you snap, connect/disconnect, or show the window.

## Build from source

```bash
# Build only
make build

# Build and run directly (without installing)
make run
```

## How it works

- **AVFoundation** discovers the iPhone via Continuity Camera and captures full-resolution stills
- **CoreGraphics + ImageIO** resize and compress to JPEG
- **NSPasteboard** puts the image on the clipboard
- **Carbon** registers the global hotkey
- **SwiftUI** provides the window and menu bar UI

No third-party dependencies -- everything uses native Apple frameworks.

## License

MIT
