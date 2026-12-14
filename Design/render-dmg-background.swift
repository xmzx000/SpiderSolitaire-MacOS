import AppKit
import Foundation

let canvasWidth = 660
let canvasHeight = 420

guard CommandLine.arguments.count == 2 else {
    fputs("用法：render-dmg-background.swift <输出 PNG 路径>\n", stderr)
    exit(1)
}

let outputURL = URL(fileURLWithPath: CommandLine.arguments[1])
guard let bitmap = NSBitmapImageRep(
    bitmapDataPlanes: nil,
    pixelsWide: canvasWidth,
    pixelsHigh: canvasHeight,
    bitsPerSample: 8,
    samplesPerPixel: 4,
    hasAlpha: true,
    isPlanar: false,
    colorSpaceName: .deviceRGB,
    bytesPerRow: 0,
    bitsPerPixel: 0
) else {
    fatalError("无法创建 DMG 背景画布")
}

guard let graphics = NSGraphicsContext(bitmapImageRep: bitmap) else {
    fatalError("无法创建绘图上下文")
}

NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = graphics
let context = graphics.cgContext
context.setShouldAntialias(true)

let bounds = CGRect(x: 0, y: 0, width: canvasWidth, height: canvasHeight)
let colorSpace = CGColorSpaceCreateDeviceRGB()
let tableGradient = CGGradient(
    colorsSpace: colorSpace,
    colors: [
        NSColor(calibratedRed: 0.031, green: 0.475, blue: 0.678, alpha: 1).cgColor,
        NSColor(calibratedRed: 0.027, green: 0.337, blue: 0.553, alpha: 1).cgColor,
        NSColor(calibratedRed: 0.012, green: 0.216, blue: 0.400, alpha: 1).cgColor
    ] as CFArray,
    locations: [0, 0.52, 1]
)!
context.drawLinearGradient(
    tableGradient,
    start: CGPoint(x: 0, y: canvasHeight),
    end: CGPoint(x: canvasWidth, y: 0),
    options: []
)

let glowGradient = CGGradient(
    colorsSpace: colorSpace,
    colors: [
        NSColor(calibratedRed: 0.34, green: 0.78, blue: 0.93, alpha: 0.22).cgColor,
        NSColor(calibratedRed: 0.34, green: 0.78, blue: 0.93, alpha: 0).cgColor
    ] as CFArray,
    locations: [0, 1]
)!
context.drawRadialGradient(
    glowGradient,
    startCenter: CGPoint(x: 145, y: 390),
    startRadius: 0,
    endCenter: CGPoint(x: 145, y: 390),
    endRadius: 430,
    options: []
)

context.saveGState()
context.clip(to: bounds)
context.setStrokeColor(NSColor.white.withAlphaComponent(0.025).cgColor)
context.setLineWidth(1)
for x in stride(from: -canvasHeight, through: canvasWidth, by: 7) {
    context.move(to: CGPoint(x: CGFloat(x), y: 0))
    context.addLine(to: CGPoint(x: CGFloat(x) + CGFloat(canvasHeight) * 0.16, y: CGFloat(canvasHeight)))
}
context.strokePath()
context.restoreGState()

func drawWeb(center: CGPoint, radii: [CGFloat], endpoints: [CGPoint]) {
    context.saveGState()
    context.setStrokeColor(NSColor(calibratedRed: 0.75, green: 0.93, blue: 1, alpha: 0.11).cgColor)
    context.setLineWidth(1)
    for radius in radii {
        context.strokeEllipse(in: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
    }
    for endpoint in endpoints {
        context.move(to: center)
        context.addLine(to: endpoint)
    }
    context.strokePath()
    context.restoreGState()
}

drawWeb(
    center: CGPoint(x: 34, y: 376),
    radii: [28, 54, 81],
    endpoints: [CGPoint(x: 0, y: 420), CGPoint(x: 90, y: 420), CGPoint(x: 0, y: 312), CGPoint(x: 112, y: 318)]
)
drawWeb(
    center: CGPoint(x: 628, y: 35),
    radii: [30, 58, 88],
    endpoints: [CGPoint(x: 660, y: 76), CGPoint(x: 570, y: 0), CGPoint(x: 660, y: 0), CGPoint(x: 560, y: 88)]
)

func drawCenteredText(_ text: String, y: CGFloat, font: NSFont, color: NSColor) {
    let value = NSAttributedString(string: text, attributes: [.font: font, .foregroundColor: color])
    let size = value.size()
    value.draw(at: CGPoint(x: (CGFloat(canvasWidth) - size.width) / 2, y: y))
}

func drawText(_ text: String, at point: CGPoint, font: NSFont, color: NSColor) {
    NSAttributedString(string: text, attributes: [.font: font, .foregroundColor: color]).draw(at: point)
}

drawCenteredText(
    "安装蜘蛛纸牌",
    y: 358,
    font: .systemFont(ofSize: 24, weight: .bold),
    color: .white
)
drawCenteredText(
    "将左侧应用拖到右侧“应用程序”文件夹",
    y: 331,
    font: .systemFont(ofSize: 13, weight: .regular),
    color: NSColor(calibratedRed: 0.85, green: 0.95, blue: 1, alpha: 0.78)
)

let pillRect = CGRect(x: 268, y: 223, width: 124, height: 34)
let pill = NSBezierPath(roundedRect: pillRect, xRadius: 17, yRadius: 17)
NSColor(calibratedRed: 0, green: 0.11, blue: 0.22, alpha: 0.28).setFill()
pill.fill()
NSColor(calibratedRed: 0.62, green: 0.91, blue: 1, alpha: 0.24).setStroke()
pill.lineWidth = 1
pill.stroke()
drawCenteredText(
    "拖到这里安装",
    y: 233,
    font: .systemFont(ofSize: 12, weight: .semibold),
    color: NSColor(calibratedRed: 0.90, green: 0.98, blue: 1, alpha: 1)
)

context.saveGState()
context.setLineCap(.round)
context.setStrokeColor(NSColor(calibratedRed: 0.58, green: 0.91, blue: 1, alpha: 0.75).cgColor)
context.setLineWidth(4)
context.move(to: CGPoint(x: 260, y: 198))
context.addLine(to: CGPoint(x: 386, y: 198))
context.strokePath()
context.setStrokeColor(NSColor(calibratedRed: 0.91, green: 0.98, blue: 1, alpha: 1).cgColor)
context.move(to: CGPoint(x: 374, y: 213))
context.addLine(to: CGPoint(x: 392, y: 198))
context.addLine(to: CGPoint(x: 374, y: 183))
context.strokePath()
context.restoreGState()

drawText(
    "蜘蛛纸牌 1.0",
    at: CGPoint(x: 24, y: 20),
    font: .systemFont(ofSize: 11),
    color: NSColor(calibratedRed: 0.85, green: 0.95, blue: 1, alpha: 0.68)
)
let supportText = NSAttributedString(
    string: "macOS 12+ · Intel / Apple Silicon",
    attributes: [
        .font: NSFont.systemFont(ofSize: 11),
        .foregroundColor: NSColor(calibratedRed: 0.85, green: 0.95, blue: 1, alpha: 0.68)
    ]
)
supportText.draw(at: CGPoint(x: 636 - supportText.size().width, y: 20))

let border = NSBezierPath(roundedRect: bounds.insetBy(dx: 0.5, dy: 0.5), xRadius: 12, yRadius: 12)
NSColor.white.withAlphaComponent(0.18).setStroke()
border.lineWidth = 1
border.stroke()

NSGraphicsContext.restoreGraphicsState()

guard let pngData = bitmap.representation(using: .png, properties: [:]) else {
    fatalError("无法编码 DMG 背景 PNG")
}
try pngData.write(to: outputURL, options: .atomic)
