// Draws Icon/HideGlass.icon/Assets/icon.png: a white eye.slash on frosted grey glass, in
// the style of PomoGlass's icon. Run: swiftc -o /tmp/render Icon/render.swift &&
//   /tmp/render eye.slash Icon/HideGlass.icon/Assets/icon.png
import AppKit
let S: CGFloat = 1024
let symbol = CommandLine.arguments[1], out = CommandLine.arguments[2]
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 1024, pixelsHigh: 1024, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
let ctx = NSGraphicsContext.current!.cgContext
func g(_ v: CGFloat, _ a: CGFloat = 1) -> NSColor { NSColor(srgbRed: v - 0.012, green: v, blue: v + 0.012, alpha: a) }
// Outside the square (masked away by the system, kept like PomoGlass's asset)
g(0.515).setFill(); NSRect(x: 0, y: 0, width: S, height: S).fill()
// Glass square: soft top-to-bottom grey
let sq = NSBezierPath(roundedRect: NSRect(x: 2, y: 2, width: S - 4, height: S - 4), xRadius: 236, yRadius: 236)
NSGradient(colors: [g(0.57), g(0.60), g(0.645)], atLocations: [0, 0.55, 1], colorSpace: .sRGB)!.draw(in: sq, angle: 90)
// Rim: bright edge, strongest top-left, like light on glass
ctx.saveGState(); sq.addClip()
let rim = NSBezierPath(roundedRect: NSRect(x: 2, y: 2, width: S - 4, height: S - 4), xRadius: 236, yRadius: 236)
rim.lineWidth = 34
let rimGrad = NSGradient(colors: [g(1, 0.10), g(1, 0.22), g(1, 0.42)], atLocations: [0, 0.5, 1], colorSpace: .sRGB)!
ctx.saveGState(); rim.setClip()
let stroked = CGPath(__byStroking: rim.cgPath, transform: nil, lineWidth: 34, lineCap: .round, lineJoin: .round, miterLimit: 1)!
ctx.addPath(stroked); ctx.clip()
rimGrad.draw(in: NSRect(x: 0, y: 0, width: S, height: S), angle: -45 + 180)
ctx.restoreGState()
// thin crisp highlight line just inside
let line = NSBezierPath(roundedRect: NSRect(x: 7, y: 7, width: S - 14, height: S - 14), xRadius: 231, yRadius: 231)
line.lineWidth = 3; g(1, 0.16).setStroke(); line.stroke()
ctx.restoreGState()
// Glyph: white SF Symbol with a soft shadow
let cfg = NSImage.SymbolConfiguration(pointSize: 470, weight: .bold)
let sym = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)!.withSymbolConfiguration(cfg)!
let white = NSImage(size: sym.size, flipped: false) { r in sym.draw(in: r); NSColor.white.setFill(); r.fill(using: .sourceAtop); return true }
let scale = min(730 / white.size.width, 730 / white.size.height)
let w = white.size.width * scale, h = white.size.height * scale
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -14), blur: 34, color: NSColor(white: 0, alpha: 0.22).cgColor)
white.draw(in: NSRect(x: (S - w) / 2, y: (S - h) / 2, width: w, height: h))
ctx.restoreGState()
NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
