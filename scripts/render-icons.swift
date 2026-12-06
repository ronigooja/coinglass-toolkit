import AppKit
import Foundation

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let icons = root.appendingPathComponent("extension/icons")

for (source, sizes) in [("icon", [48, 96, 128, 256, 512, 1024]), ("icon-small", [16, 32])] {
    guard let image = NSImage(contentsOf: icons.appendingPathComponent("\(source).svg")) else {
        fatalError("Cannot read \(source).svg")
    }
    for size in sizes {
        guard let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size,
            bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
            colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0),
            let context = NSGraphicsContext(bitmapImageRep: bitmap) else {
            fatalError("Cannot create \(size)px bitmap")
        }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = context
        context.cgContext.clear(CGRect(x: 0, y: 0, width: size, height: size))
        image.draw(in: NSRect(x: 0, y: 0, width: size, height: size))
        context.flushGraphics()
        NSGraphicsContext.restoreGraphicsState()
        guard let data = bitmap.representation(using: .png, properties: [:]) else {
            fatalError("Cannot encode \(size)px PNG")
        }
        try data.write(to: icons.appendingPathComponent("icon-\(size).png"))
    }
}

let appIcons = root.appendingPathComponent("scripts/safari/appicon")
try FileManager.default.createDirectory(at: appIcons, withIntermediateDirectories: true)
for size in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let pixels = size * scale
        let source = pixels <= 32 ? "icon-small" : "icon"
        guard let image = NSImage(contentsOf: icons.appendingPathComponent("\(source).svg")),
            let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels,
                bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0),
            let context = NSGraphicsContext(bitmapImageRep: bitmap) else {
            fatalError("Cannot render \(pixels)px app icon")
        }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = context
        context.cgContext.clear(CGRect(x: 0, y: 0, width: pixels, height: pixels))
        let margin = CGFloat(pixels) * 100 / 1024
        let side = CGFloat(pixels) - 2 * margin
        image.draw(in: NSRect(x: margin, y: margin, width: side, height: side))
        context.flushGraphics()
        NSGraphicsContext.restoreGraphicsState()
        guard let data = bitmap.representation(using: .png, properties: [:]) else {
            fatalError("Cannot encode \(pixels)px app icon")
        }
        try data.write(to: appIcons.appendingPathComponent("mac-icon-\(size)@\(scale)x.png"))
    }
}
