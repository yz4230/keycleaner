// アイコン描画: swift icon.swift out.png
import Cocoa

let S: CGFloat = 1024
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(S), pixelsHigh: Int(S),
                           bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                           colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
let ctx = NSGraphicsContext.current!.cgContext

func star(_ c: CGPoint, _ r: CGFloat, _ color: NSColor) {
    let p = NSBezierPath()
    let k = r * 0.22
    p.move(to: CGPoint(x: c.x, y: c.y + r))
    p.curve(to: CGPoint(x: c.x + r, y: c.y), controlPoint1: CGPoint(x: c.x + k, y: c.y + k), controlPoint2: CGPoint(x: c.x + k, y: c.y + k))
    p.curve(to: CGPoint(x: c.x, y: c.y - r), controlPoint1: CGPoint(x: c.x + k, y: c.y - k), controlPoint2: CGPoint(x: c.x + k, y: c.y - k))
    p.curve(to: CGPoint(x: c.x - r, y: c.y), controlPoint1: CGPoint(x: c.x - k, y: c.y - k), controlPoint2: CGPoint(x: c.x - k, y: c.y - k))
    p.curve(to: CGPoint(x: c.x, y: c.y + r), controlPoint1: CGPoint(x: c.x - k, y: c.y + k), controlPoint2: CGPoint(x: c.x - k, y: c.y + k))
    color.setFill(); p.fill()
}

// 背景(macOS 標準グリッド: 824px の角丸四角)
let inset: CGFloat = 100
let bgRect = CGRect(x: inset, y: inset, width: S - inset * 2, height: S - inset * 2)
let bg = NSBezierPath(roundedRect: bgRect, xRadius: 185, yRadius: 185)
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -12), blur: 28, color: NSColor(white: 0, alpha: 0.45).cgColor)
NSColor.black.setFill(); bg.fill()
ctx.restoreGState()
ctx.saveGState()
bg.addClip()
NSGradient(colors: [NSColor(red: 0.04, green: 0.05, blue: 0.12, alpha: 1),
                    NSColor(red: 0.10, green: 0.12, blue: 0.30, alpha: 1),
                    NSColor(red: 0.18, green: 0.10, blue: 0.38, alpha: 1)])!.draw(in: bgRect, angle: 60)
// 上からの光
NSGradient(colors: [NSColor(red: 0.35, green: 0.85, blue: 1, alpha: 0.35), .clear])!
    .draw(fromCenter: CGPoint(x: 512, y: 700), radius: 0, toCenter: CGPoint(x: 512, y: 700), radius: 460, options: [])
ctx.restoreGState()

// キーキャップ
let capRect = CGRect(x: 292, y: 262, width: 440, height: 420)
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -26), blur: 40, color: NSColor(red: 0, green: 0, blue: 0.05, alpha: 0.7).cgColor)
let capBase = NSBezierPath(roundedRect: capRect, xRadius: 70, yRadius: 70)
NSColor(red: 0.62, green: 0.68, blue: 0.80, alpha: 1).setFill(); capBase.fill()
ctx.restoreGState()
let topRect = capRect.insetBy(dx: 30, dy: 30).offsetBy(dx: 0, dy: 22)
let capTop = NSBezierPath(roundedRect: topRect, xRadius: 52, yRadius: 52)
NSGradient(colors: [NSColor(white: 1, alpha: 1), NSColor(red: 0.84, green: 0.89, blue: 0.97, alpha: 1)])!
    .draw(in: capTop, angle: -90)

// キートップの記号(ロック)
let lockBody = NSBezierPath(roundedRect: CGRect(x: 437, y: 380, width: 150, height: 120), xRadius: 22, yRadius: 22)
let shackle = NSBezierPath()
shackle.appendArc(withCenter: CGPoint(x: 512, y: 500), radius: 48, startAngle: 180, endAngle: 0, clockwise: true)
shackle.lineWidth = 26
shackle.lineCapStyle = .round
let ink = NSColor(red: 0.16, green: 0.20, blue: 0.42, alpha: 1)
ink.setStroke(); shackle.stroke()
ink.setFill(); lockBody.fill()
NSColor(white: 1, alpha: 0.9).setFill()
NSBezierPath(ovalIn: CGRect(x: 498, y: 428, width: 28, height: 28)).fill()

// きらめき
star(CGPoint(x: 735, y: 715), 78, NSColor(red: 0.55, green: 0.95, blue: 1, alpha: 1))
star(CGPoint(x: 640, y: 790), 34, NSColor(white: 1, alpha: 0.95))
star(CGPoint(x: 268, y: 730), 44, NSColor(red: 0.85, green: 0.75, blue: 1, alpha: 0.95))
star(CGPoint(x: 760, y: 250), 30, NSColor(white: 1, alpha: 0.8))

NSGraphicsContext.current = nil
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
