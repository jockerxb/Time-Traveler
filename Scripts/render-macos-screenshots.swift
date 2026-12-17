import AppKit
import SwiftUI

// Compile with -D DOCUMENTATION_SCREENSHOTS alongside the app's Sources.
@main
struct RenderMacOSScreenshots {
    @MainActor
    static func main() throws {
        let args = CommandLine.arguments
        guard args.count == 3, let icon = NSImage(contentsOfFile: args[1]) else {
            fatalError("Usage: render-macos-screenshots <TimeTraveler.icns> <output-directory>")
        }
        NSApplication.shared.applicationIconImage = icon
        NSApplication.shared.appearance = NSAppearance(named: .aqua)
        let assets = URL(fileURLWithPath: args[2], isDirectory: true)

        for (language, filename) in [
            (AppLanguage.chinese, "App-Screenshot-macOS-zh.png"),
            (AppLanguage.english, "App-Screenshot-macOS-en.png")
        ] {
            let defaults = UserDefaults(suiteName: "TimeTraveler.preview.\(UUID().uuidString)")!
            defaults.register(defaults: [
                "appLanguage.v1": language.rawValue,
                "selectedLaunchTimeZone.v2": "Asia/Shanghai"
            ])
            let host = NSHostingView(rootView: TimeTravelerView(model: AppModel(defaults: defaults)))
            host.frame = NSRect(origin: .zero, size: host.fittingSize)
            host.layoutSubtreeIfNeeded()
            let size = host.bounds.size
            precondition(size.width > 0 && size.height > 0)
            let bitmap = NSBitmapImageRep(
                bitmapDataPlanes: nil, pixelsWide: Int(ceil(size.width * 2)), pixelsHigh: Int(ceil(size.height * 2)),
                bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                bytesPerRow: 0, bitsPerPixel: 0
            )!
            bitmap.size = size
            host.cacheDisplay(in: host.bounds, to: bitmap)
            try bitmap.representation(using: .png, properties: [:])!.write(to: assets.appendingPathComponent(filename))
        }
    }
}
