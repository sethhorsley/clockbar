// Draws the DMG window background (600x400pt, 1x and 2x).
// Run: swift dmg-background.swift && tiffutil -cathidpicheck bg.png bg@2x.png -out dmg-background.tiff && rm bg*.png
// The icon spots (150,190) and (450,190) must match the positions in dmg.sh.
import AppKit

func render(scale: Int) -> Data {
    let w = 600, h = 400
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: w * scale, pixelsHigh: h * scale, bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    rep.size = NSSize(width: w, height: h) // draw in points; also makes the 2x image report 600x400pt
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

    NSGradient(starting: NSColor(white: 1, alpha: 1), ending: NSColor(white: 0.93, alpha: 1))!
        .draw(in: NSRect(x: 0, y: 0, width: w, height: h), angle: -90)

    // Arrow between the two icons (AppKit's origin is bottom-left, so y = 400 - 190).
    let blue = NSColor(red: 0.22, green: 0.42, blue: 0.95, alpha: 1)
    blue.set()
    let y: CGFloat = 210
    let shaft = NSBezierPath()
    shaft.move(to: NSPoint(x: 245, y: y))
    shaft.line(to: NSPoint(x: 340, y: y))
    shaft.lineWidth = 10
    shaft.lineCapStyle = .round
    shaft.stroke()
    let head = NSBezierPath()
    head.move(to: NSPoint(x: 360, y: y))
    head.line(to: NSPoint(x: 332, y: y + 22))
    head.line(to: NSPoint(x: 332, y: y - 22))
    head.close()
    head.lineJoinStyle = .round
    head.lineWidth = 6
    head.fill()
    head.stroke()

    let text = NSAttributedString(string: "Drag ClockBar to Applications to install", attributes: [
        .font: NSFont.systemFont(ofSize: 15, weight: .medium),
        .foregroundColor: NSColor(white: 0.35, alpha: 1),
    ])
    text.draw(at: NSPoint(x: (CGFloat(w) - text.size().width) / 2, y: 60))

    return rep.representation(using: .png, properties: [:])!
}

try! render(scale: 1).write(to: URL(fileURLWithPath: "bg.png"))
try! render(scale: 2).write(to: URL(fileURLWithPath: "bg@2x.png"))
