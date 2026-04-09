#!/usr/bin/env swift
// Generates an .icns for SnapCam — a camera lens on a gradient background.

import AppKit

let sizes: [(Int, String)] = [
    (16, "icon_16x16"),
    (32, "icon_16x16@2x"),
    (32, "icon_32x32"),
    (64, "icon_32x32@2x"),
    (128, "icon_128x128"),
    (256, "icon_128x128@2x"),
    (256, "icon_256x256"),
    (512, "icon_256x256@2x"),
    (512, "icon_512x512"),
    (1024, "icon_512x512@2x"),
]

func renderIcon(size: Int) -> NSImage {
    let s = CGFloat(size)
    let img = NSImage(size: NSSize(width: s, height: s))
    img.lockFocus()

    let ctx = NSGraphicsContext.current!.cgContext
    let rect = CGRect(x: 0, y: 0, width: s, height: s)

    // Rounded-rect background with gradient
    let corner = s * 0.22
    let path = CGPath(roundedRect: rect.insetBy(dx: s * 0.02, dy: s * 0.02),
                      cornerWidth: corner, cornerHeight: corner, transform: nil)
    ctx.addPath(path)
    ctx.clip()

    // Gradient: dark blue-gray to lighter blue
    let colors = [
        CGColor(red: 0.12, green: 0.13, blue: 0.18, alpha: 1),
        CGColor(red: 0.22, green: 0.28, blue: 0.42, alpha: 1),
    ] as CFArray
    let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                               colors: colors, locations: [0, 1])!
    ctx.drawLinearGradient(gradient, start: CGPoint(x: 0, y: s),
                           end: CGPoint(x: s, y: 0), options: [])

    // Camera body
    let bodyW = s * 0.56, bodyH = s * 0.38
    let bodyX = (s - bodyW) / 2, bodyY = (s - bodyH) / 2 - s * 0.02
    let bodyRect = CGRect(x: bodyX, y: bodyY, width: bodyW, height: bodyH)
    let bodyPath = CGPath(roundedRect: bodyRect,
                          cornerWidth: s * 0.06, cornerHeight: s * 0.06, transform: nil)
    ctx.setFillColor(CGColor(red: 0.85, green: 0.88, blue: 0.95, alpha: 1))
    ctx.addPath(bodyPath)
    ctx.fillPath()

    // Flash hump
    let humpW = s * 0.18, humpH = s * 0.08
    let humpX = bodyX + bodyW * 0.22
    let humpY = bodyY + bodyH
    let humpRect = CGRect(x: humpX, y: humpY, width: humpW, height: humpH)
    let humpPath = CGPath(roundedRect: humpRect,
                          cornerWidth: s * 0.03, cornerHeight: s * 0.03, transform: nil)
    ctx.addPath(humpPath)
    ctx.fillPath()

    // Lens circle (outer)
    let lensR = s * 0.13
    let lensCX = bodyX + bodyW / 2, lensCY = bodyY + bodyH / 2
    ctx.setFillColor(CGColor(red: 0.18, green: 0.20, blue: 0.28, alpha: 1))
    ctx.fillEllipse(in: CGRect(x: lensCX - lensR, y: lensCY - lensR,
                                width: lensR * 2, height: lensR * 2))

    // Lens inner
    let innerR = lensR * 0.65
    ctx.setFillColor(CGColor(red: 0.35, green: 0.55, blue: 0.85, alpha: 1))
    ctx.fillEllipse(in: CGRect(x: lensCX - innerR, y: lensCY - innerR,
                                width: innerR * 2, height: innerR * 2))

    // Lens highlight
    let hlR = lensR * 0.25
    let hlX = lensCX - lensR * 0.25, hlY = lensCY + lensR * 0.25
    ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.45))
    ctx.fillEllipse(in: CGRect(x: hlX - hlR, y: hlY - hlR,
                                width: hlR * 2, height: hlR * 2))

    img.unlockFocus()
    return img
}

// Create .iconset directory
let iconsetPath = "/tmp/SnapCam.iconset"
let fm = FileManager.default
try? fm.removeItem(atPath: iconsetPath)
try! fm.createDirectory(atPath: iconsetPath, withIntermediateDirectories: true)

for (size, name) in sizes {
    let img = renderIcon(size: size)
    let rep = NSBitmapImageRep(data: img.tiffRepresentation!)!
    let png = rep.representation(using: .png, properties: [:])!
    try! png.write(to: URL(fileURLWithPath: "\(iconsetPath)/\(name).png"))
}

print("Created iconset at \(iconsetPath)")
