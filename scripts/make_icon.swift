// Draws the LectureLift app icon: ./scripts/make_icon.sh → packaging/AppIcon.icns (+ docs/images/icon.png)
// usage: swift scripts/make_icon.swift <out.png> [size]
// Motif: the menu-bar "building.columns" hall, with the columns drawn as level-meter bars.
import AppKit

let args = CommandLine.arguments
guard args.count >= 2 else { fputs("usage: make_icon.swift <out.png> [size]\n", stderr); exit(2) }
let size = args.count > 2 ? Int(args[2])! : 1024
let s = CGFloat(size) / 1024

let cs = CGColorSpace(name: CGColorSpace.sRGB)!
let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                    space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
// work in a 1024 grid with y pointing down
ctx.scaleBy(x: s, y: s)
ctx.translateBy(x: 0, y: 1024)
ctx.scaleBy(x: 1, y: -1)

func rgb(_ hex: UInt32, _ a: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: CGFloat((hex >> 16) & 0xff) / 255, green: CGFloat((hex >> 8) & 0xff) / 255,
            blue: CGFloat(hex & 0xff) / 255, alpha: a)
}

// macOS icon grid: 824×824 body centred in 1024, continuous-ish corners
let body = CGRect(x: 100, y: 100, width: 824, height: 824)
let bodyPath = CGPath(roundedRect: body, cornerWidth: 185, cornerHeight: 185, transform: nil)

// drop shadow
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: 12), blur: 28, color: rgb(0x000000, 0.30))
ctx.addPath(bodyPath); ctx.setFillColor(rgb(0x1450C8)); ctx.fillPath()
ctx.restoreGState()

// background gradient (top lighter)
ctx.saveGState()
ctx.addPath(bodyPath); ctx.clip()
let bg = CGGradient(colorsSpace: cs, colors: [rgb(0x3D9BFF), rgb(0x0A63E0), rgb(0x0B3FA8)] as CFArray,
                    locations: [0, 0.55, 1])!
ctx.drawLinearGradient(bg, start: CGPoint(x: 512, y: 100), end: CGPoint(x: 512, y: 924), options: [])
// soft top highlight
let hl = CGGradient(colorsSpace: cs, colors: [rgb(0xFFFFFF, 0.18), rgb(0xFFFFFF, 0)] as CFArray,
                    locations: [0, 1])!
ctx.drawLinearGradient(hl, start: CGPoint(x: 512, y: 100), end: CGPoint(x: 512, y: 460), options: [])
ctx.restoreGState()

// the hall, in white with a faint shadow
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: 8), blur: 18, color: rgb(0x001A4D, 0.35))
ctx.beginTransparencyLayer(auxiliaryInfo: nil)
ctx.setFillColor(rgb(0xFFFFFF))
ctx.setStrokeColor(rgb(0xFFFFFF))

// pediment (roof), rounded by stroking with a round join
let roof = CGMutablePath()
roof.move(to: CGPoint(x: 276, y: 392))
roof.addLine(to: CGPoint(x: 512, y: 262))
roof.addLine(to: CGPoint(x: 748, y: 392))
roof.closeSubpath()
ctx.addPath(roof); ctx.fillPath()
ctx.addPath(roof); ctx.setLineWidth(28); ctx.setLineJoin(.round); ctx.strokePath()

func capsule(_ r: CGRect) {
    let rad = min(r.width, r.height) / 2
    ctx.addPath(CGPath(roundedRect: r, cornerWidth: rad, cornerHeight: rad, transform: nil)); ctx.fillPath()
}
func bar(_ r: CGRect, _ rad: CGFloat) {
    ctx.addPath(CGPath(roundedRect: r, cornerWidth: rad, cornerHeight: rad, transform: nil)); ctx.fillPath()
}

// architrave
bar(CGRect(x: 268, y: 424, width: 488, height: 34), 14)

// columns as level-meter bars, centred on one line like a waveform
let colW: CGFloat = 58, gap: CGFloat = 36
let heights: [CGFloat] = [0.50, 0.80, 1.0, 0.80, 0.50]
let full: CGFloat = 226, mid: CGFloat = 600
let x0 = 512 - (colW * 5 + gap * 4) / 2
for (i, h) in heights.enumerated() {
    let hh = full * h
    capsule(CGRect(x: x0 + CGFloat(i) * (colW + gap), y: mid - hh / 2, width: colW, height: hh))
}

// stepped base
bar(CGRect(x: 268, y: 742, width: 488, height: 34), 14)
bar(CGRect(x: 232, y: 794, width: 560, height: 34), 14)

ctx.endTransparencyLayer()
ctx.restoreGState()

let img = ctx.makeImage()!
let rep = NSBitmapImageRep(cgImage: img)
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: args[1]))
