// Draws the app icon into the Xcode asset catalog. Run: swift icon.swift
import AppKit

func render(_ px: Int) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let ctx = NSGraphicsContext.current!.cgContext
    let s = CGFloat(px) / 1024
    ctx.scaleBy(x: s, y: s)

    // Background tile (Apple's grid: 824pt tile inset 100pt in a 1024 canvas).
    let tile = NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 185, yRadius: 185)
    NSGradient(starting: NSColor(red: 0.22, green: 0.42, blue: 0.95, alpha: 1),
               ending: NSColor(red: 0.08, green: 0.14, blue: 0.40, alpha: 1))!.draw(in: tile, angle: -90)

    // Face.
    let c = CGPoint(x: 512, y: 512), r: CGFloat = 300
    NSColor.white.setFill()
    NSBezierPath(ovalIn: NSRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r)).fill()

    func line(_ angleDeg: CGFloat, from: CGFloat, to: CGFloat, width: CGFloat, color: NSColor) {
        let a = (90 - angleDeg) * .pi / 180
        let p = NSBezierPath()
        p.move(to: CGPoint(x: c.x + from * cos(a), y: c.y + from * sin(a)))
        p.line(to: CGPoint(x: c.x + to * cos(a), y: c.y + to * sin(a)))
        p.lineWidth = width
        p.lineCapStyle = .round
        color.setStroke()
        p.stroke()
    }

    let ink = NSColor(red: 0.10, green: 0.12, blue: 0.20, alpha: 1)
    for h in 0..<12 { line(CGFloat(h) * 30, from: h % 3 == 0 ? 225 : 245, to: 270, width: h % 3 == 0 ? 22 : 12, color: ink) }
    line(305, from: -20, to: 150, width: 30, color: ink)  // hour hand ~10
    line(60, from: -20, to: 225, width: 22, color: ink)   // minute hand ~10
    line(180, from: -40, to: 240, width: 9, color: NSColor(red: 0.95, green: 0.35, blue: 0.20, alpha: 1)) // second hand
    NSColor(red: 0.95, green: 0.35, blue: 0.20, alpha: 1).setFill()
    NSBezierPath(ovalIn: NSRect(x: c.x - 20, y: c.y - 20, width: 40, height: 40)).fill()

    return rep.representation(using: .png, properties: [:])!
}

let dir = URL(fileURLWithPath: "Assets.xcassets/AppIcon.appiconset")
try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
var images: [[String: String]] = []
for size in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let name = "icon_\(size)x\(size)\(scale == 2 ? "@2x" : "").png"
        try! render(size * scale).write(to: dir.appendingPathComponent(name))
        images.append(["idiom": "mac", "size": "\(size)x\(size)", "scale": "\(scale)x", "filename": name])
    }
}
let contents: [String: Any] = ["images": images, "info": ["author": "xcode", "version": 1]]
try! JSONSerialization.data(withJSONObject: contents, options: [.prettyPrinted, .sortedKeys])
    .write(to: dir.appendingPathComponent("Contents.json"))
try! #"{"info":{"author":"xcode","version":1}}"#.write(toFile: "Assets.xcassets/Contents.json", atomically: true, encoding: .utf8)
