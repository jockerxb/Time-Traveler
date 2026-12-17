import AppKit
import ImageIO

// Run from the repository root: swift Scripts/render-readme-hero.swift
let assets = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent("Assets")
let logoURL = assets.appendingPathComponent("AppIcon.png")
guard let source = CGImageSourceCreateWithURL(logoURL as CFURL, nil),
      let logo = CGImageSourceCreateImageAtIndex(source, 0, nil) else { fatalError("Cannot read the master logo") }

let width = 1600, height = 540
let bounds = CGRect(x: 0, y: 0, width: width, height: height)
let colors = CGColorSpace(name: CGColorSpace.sRGB)!

for (file, tagline) in [
    ("README-Hero.jpg", "系统时区随处走，聊天时间由你选"),
    ("README-Hero-en.jpg", "Change your system time zone. Keep chat time where it belongs.")
] {
    guard let ctx = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
        bytesPerRow: width * 4, space: colors, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else {
        fatalError("Cannot create a rendering context")
    }
    ctx.setFillColor(CGColor(red: 0.98, green: 0.985, blue: 1, alpha: 1))
    ctx.fill(bounds)
    let glow = CGGradient(colorsSpace: colors, colors: [
        CGColor(red: 0.85, green: 0.91, blue: 1, alpha: 1),
        CGColor(red: 0.98, green: 0.985, blue: 1, alpha: 0)
    ] as CFArray, locations: [0, 1])!
    let glowCenter = CGPoint(x: 274, y: 235)
    ctx.drawRadialGradient(glow, startCenter: glowCenter, startRadius: 14, endCenter: glowCenter,
        endRadius: 450, options: [])
    ctx.interpolationQuality = .high
    ctx.draw(logo, in: CGRect(x: 100, y: 96, width: 348, height: 348))

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
    let title: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 89, weight: .bold),
        .foregroundColor: NSColor(srgbRed: 0.04, green: 0.08, blue: 0.18, alpha: 1)
    ]
    let subtitle: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: file.contains("-en") ? 34 : 41, weight: .medium),
        .foregroundColor: NSColor(srgbRed: 0.28, green: 0.34, blue: 0.45, alpha: 1)
    ]
    let caption = NSAttributedString(string: tagline, attributes: subtitle)
    precondition(caption.size().width <= 1020, "Tagline exceeds the available width")
    NSAttributedString(string: "Time Traveler", attributes: title).draw(at: CGPoint(x: 490, y: 255))
    caption.draw(at: CGPoint(x: 495, y: 190))
    NSGraphicsContext.restoreGraphicsState()

    let output = assets.appendingPathComponent(file)
    guard let result = ctx.makeImage(),
          let target = CGImageDestinationCreateWithURL(output as CFURL, "public.jpeg" as CFString, 1, nil) else {
        fatalError("Cannot create \(file)")
    }
    CGImageDestinationAddImage(target, result, [kCGImageDestinationLossyCompressionQuality: 0.94] as CFDictionary)
    precondition(CGImageDestinationFinalize(target), "Cannot save \(file)")
    print(output.path)
}
