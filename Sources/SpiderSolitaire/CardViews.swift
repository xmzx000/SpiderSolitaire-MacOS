import SwiftUI

struct PlayingCardView: View {
    let card: PlayingCard
    let highlighted: Bool
    let animationsEnabled: Bool

    var body: some View {
        ZStack {
            face
                .opacity(card.isFaceUp ? 1 : 0)
                .rotation3DEffect(.degrees(card.isFaceUp ? 0 : -90), axis: (x: 0, y: 1, z: 0))
            CardBackView()
                .opacity(card.isFaceUp ? 0 : 1)
                .rotation3DEffect(.degrees(card.isFaceUp ? 90 : 0), axis: (x: 0, y: 1, z: 0))
        }
        .animation(animationsEnabled ? .easeInOut(duration: 0.26) : nil, value: card.isFaceUp)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(highlighted ? Color.cyan.opacity(0.95) : .black.opacity(0.24), lineWidth: highlighted ? 3 : 1)
        )
        .scaleEffect(highlighted ? 1.018 : 1, anchor: .top)
        .animation(animationsEnabled ? .easeOut(duration: 0.12) : nil, value: highlighted)
    }

    private var face: some View {
        GeometryReader { proxy in
            let color = card.suit.isRed ? Color(red: 0.84, green: 0.08, blue: 0.10) : Color(red: 0.04, green: 0.06, blue: 0.08)
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(LinearGradient(colors: [.white, Color(white: 0.92)], startPoint: .topLeading, endPoint: .bottomTrailing))

                VStack(spacing: -2) {
                    Text(card.rankText)
                        .font(.system(size: proxy.size.width * 0.30, weight: .bold, design: .serif))
                    Text(card.suit.rawValue)
                        .font(.system(size: proxy.size.width * 0.28, weight: .bold, design: .serif))
                }
                .foregroundStyle(color)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .padding(.leading, proxy.size.width * 0.09)
                .padding(.top, proxy.size.width * 0.05)

                if card.rank >= 11 {
                    VStack(spacing: -proxy.size.width * 0.06) {
                        Text(card.rankText)
                            .font(.system(size: proxy.size.width * 0.40, weight: .black, design: .serif))
                        Text(card.suit.rawValue)
                            .font(.system(size: proxy.size.width * 0.28, weight: .bold, design: .serif))
                    }
                        .foregroundStyle(color)
                        .offset(y: proxy.size.height * 0.13)
                } else {
                    Text(card.suit.rawValue)
                        .font(.system(size: proxy.size.width * 0.56, weight: .bold, design: .serif))
                        .foregroundStyle(color.opacity(0.92))
                        .offset(y: proxy.size.height * 0.16)
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

private struct CardBackStyleEnvironmentKey: EnvironmentKey {
    static let defaultValue = CardBackStyle.deepSeaDots
}

extension EnvironmentValues {
    var cardBackStyle: CardBackStyle {
        get { self[CardBackStyleEnvironmentKey.self] }
        set { self[CardBackStyleEnvironmentKey.self] = newValue }
    }
}

struct CardBackView: View {
    @Environment(\.cardBackStyle) private var environmentStyle
    private let explicitStyle: CardBackStyle?

    init(style: CardBackStyle? = nil) {
        explicitStyle = style
    }

    private var style: CardBackStyle { explicitStyle ?? environmentStyle }

    var body: some View {
        GeometryReader { proxy in
            let edgeInset = min(4.5, max(2, proxy.size.width * 0.045))
            let detailInset = edgeInset + 4
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 0.98, green: 0.97, blue: 0.93), Color(red: 0.89, green: 0.88, blue: 0.84)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                RoundedRectangle(cornerRadius: 5.5)
                    .fill(backgroundGradient)
                    .padding(edgeInset)

                Canvas { context, size in
                    drawPattern(context: &context, size: size)
                }
                .padding(detailInset + 1)

                if style != .deepSeaDots {
                    Circle()
                        .fill(emblemBackground)
                        .overlay {
                            Circle().stroke(emblemColor.opacity(0.58), lineWidth: 1)
                        }
                        .frame(width: proxy.size.width * 0.42, height: proxy.size.width * 0.42)

                    Text(emblem)
                        .font(.system(size: proxy.size.width * 0.23, weight: .bold, design: .serif))
                        .foregroundStyle(emblemColor)
                        .shadow(color: .black.opacity(0.30), radius: 1, y: 1)
                }

                RoundedRectangle(cornerRadius: 3)
                    .stroke(innerBorderColor.opacity(0.76), lineWidth: 1)
                    .padding(detailInset)

                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.black.opacity(0.30), lineWidth: 1)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private var backgroundGradient: LinearGradient {
        let colors: [Color]
        switch style {
        case .deepSeaDots:
            colors = [Color(red: 0.08, green: 0.31, blue: 0.56), Color(red: 0.02, green: 0.12, blue: 0.30)]
        case .emeraldWeb:
            colors = [Color(red: 0.04, green: 0.36, blue: 0.28), Color(red: 0.01, green: 0.14, blue: 0.12)]
        case .burgundyWeave:
            colors = [Color(red: 0.50, green: 0.12, blue: 0.20), Color(red: 0.23, green: 0.035, blue: 0.07)]
        case .midnightSilverWeb:
            colors = [Color(red: 0.07, green: 0.23, blue: 0.38), Color(red: 0.01, green: 0.045, blue: 0.09)]
        case .porcelain:
            colors = [Color(red: 0.91, green: 0.96, blue: 0.98), Color(red: 0.67, green: 0.82, blue: 0.91)]
        case .royalBlueGold:
            colors = [Color(red: 0.07, green: 0.32, blue: 0.64), Color(red: 0.025, green: 0.10, blue: 0.29)]
        }
        return LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    private var innerBorderColor: Color {
        switch style {
        case .porcelain:
            Color(red: 0.08, green: 0.29, blue: 0.55)
        default:
            .white
        }
    }

    private var emblemColor: Color {
        switch style {
        case .emeraldWeb, .burgundyWeave, .royalBlueGold:
            Color(red: 0.96, green: 0.80, blue: 0.40)
        case .porcelain:
            Color(red: 0.06, green: 0.27, blue: 0.53)
        default:
            Color(red: 0.82, green: 0.91, blue: 0.98)
        }
    }

    private var emblemBackground: Color {
        style == .porcelain ? .white.opacity(0.48) : .black.opacity(0.20)
    }

    private var emblem: String {
        switch style {
        case .burgundyWeave: "✦"
        case .midnightSilverWeb: "✧"
        case .porcelain: "✤"
        case .royalBlueGold: "♛"
        default: "♠"
        }
    }

    private func drawPattern(context: inout GraphicsContext, size: CGSize) {
        switch style {
        case .deepSeaDots:
            drawDots(context: &context, size: size)
        case .emeraldWeb:
            drawWeb(context: &context, size: size, color: Color(red: 0.94, green: 0.75, blue: 0.32).opacity(0.56))
        case .burgundyWeave:
            drawDiamondLattice(context: &context, size: size, color: Color(red: 0.95, green: 0.78, blue: 0.52).opacity(0.34), step: 14)
        case .midnightSilverWeb:
            drawWeb(context: &context, size: size, color: Color(red: 0.66, green: 0.80, blue: 0.91).opacity(0.38))
        case .porcelain:
            drawPorcelain(context: &context, size: size)
        case .royalBlueGold:
            drawDiamondLattice(context: &context, size: size, color: Color(red: 0.94, green: 0.75, blue: 0.30).opacity(0.48), step: 17)
        }
    }

    private func drawDots(context: inout GraphicsContext, size: CGSize) {
        let step = max(8, min(size.width, size.height) * 0.105)
        let radius = max(1.1, step * 0.14)
        for x in stride(from: step * 0.55, through: size.width, by: step) {
            for y in stride(from: step * 0.55, through: size.height, by: step) {
                let dot = Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2))
                context.fill(dot, with: .color(.white.opacity(0.48)))
            }
        }
    }

    private func drawWeb(context: inout GraphicsContext, size: CGSize, color: Color) {
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let reach = hypot(size.width, size.height)
        for index in 0..<12 {
            let angle = Double(index) / 12 * Double.pi * 2
            var spoke = Path()
            spoke.move(to: center)
            spoke.addLine(to: CGPoint(x: center.x + cos(angle) * reach, y: center.y + sin(angle) * reach))
            context.stroke(spoke, with: .color(color), lineWidth: 0.8)
        }
        let ringStep = max(10, min(size.width, size.height) * 0.15)
        for radius in stride(from: ringStep, through: reach, by: ringStep) {
            let ring = Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
            context.stroke(ring, with: .color(color), lineWidth: 0.8)
        }
    }

    private func drawDiamondLattice(context: inout GraphicsContext, size: CGSize, color: Color, step: CGFloat) {
        for offset in stride(from: -size.height, through: size.width + size.height, by: step) {
            var down = Path()
            down.move(to: CGPoint(x: offset, y: 0))
            down.addLine(to: CGPoint(x: offset + size.height, y: size.height))
            context.stroke(down, with: .color(color), lineWidth: 0.75)

            var up = Path()
            up.move(to: CGPoint(x: offset, y: size.height))
            up.addLine(to: CGPoint(x: offset + size.height, y: 0))
            context.stroke(up, with: .color(color), lineWidth: 0.75)
        }
    }

    private func drawPorcelain(context: inout GraphicsContext, size: CGSize) {
        let step = max(18, min(size.width, size.height) * 0.23)
        let blue = Color(red: 0.05, green: 0.30, blue: 0.58).opacity(0.52)
        for x in stride(from: 0.0, through: size.width + step, by: step) {
            for y in stride(from: 0.0, through: size.height + step, by: step) {
                let ring = Path(ellipseIn: CGRect(x: x - step * 0.38, y: y - step * 0.38, width: step * 0.76, height: step * 0.76))
                context.stroke(ring, with: .color(blue), lineWidth: 0.9)
                let dot = Path(ellipseIn: CGRect(x: x - 1.5, y: y - 1.5, width: 3, height: 3))
                context.fill(dot, with: .color(blue.opacity(0.9)))
            }
        }
    }
}

struct CompletedCard: View {
    let suit: CardSuit?

    var body: some View {
        GeometryReader { proxy in
            RoundedRectangle(cornerRadius: 5)
                .fill(suit == nil ? Color.white.opacity(0.10) : .white)
                .overlay(
                    RoundedRectangle(cornerRadius: 5)
                        .stroke(.white.opacity(0.78), lineWidth: 1.5)
                )
                .overlay(alignment: .topLeading) {
                    if let suit {
                        VStack(spacing: -3) {
                            Text("K")
                            Text(suit.rawValue)
                        }
                        .font(.system(size: proxy.size.width * 0.29, weight: .bold, design: .serif))
                        .foregroundStyle(suit.isRed ? .red : .black)
                        .padding(.leading, 4)
                        .padding(.top, 2)
                    }
                }
                .overlay {
                    if let suit {
                        Text(suit.rawValue)
                            .font(.system(size: proxy.size.width * 0.48, weight: .bold, design: .serif))
                            .foregroundStyle(suit.isRed ? .red : .black)
                            .offset(y: proxy.size.height * 0.13)
                    }
                }
        }
    }
}

struct CompletionBurstView: View {
    let startDate: Date
    @State private var progress = 0.0

    var body: some View {
        Canvas { drawing, size in
            guard progress > 0, progress < 1 else { return }
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            for index in 0..<14 {
                let angle = Double(index) / 14 * Double.pi * 2
                let distance = CGFloat(10 + progress * 34)
                let point = CGPoint(
                    x: center.x + cos(angle) * distance,
                    y: center.y + sin(angle) * distance
                )
                let particleSize = CGFloat(3.5 + Double(index % 3)) * CGFloat(1 - progress * 0.55)
                let particle = Path(roundedRect: CGRect(
                    x: point.x - particleSize / 2,
                    y: point.y - particleSize / 2,
                    width: particleSize,
                    height: particleSize
                ), cornerRadius: 1)
                drawing.fill(particle, with: .color(.white.opacity(1 - progress)))
            }
        }
        .onAppear {
            Task { @MainActor in
                let delay = max(0, startDate.timeIntervalSinceNow)
                try? await Task<Never, Never>.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                withAnimation(.easeOut(duration: 0.44)) { progress = 1 }
            }
        }
    }
}

struct TableBackground: View {
    let theme: TableTheme

    var colors: [Color] {
        switch theme {
        case .blue: [Color(red: 0.02, green: 0.39, blue: 0.63), Color(red: 0.01, green: 0.19, blue: 0.38)]
        case .green: [Color(red: 0.02, green: 0.43, blue: 0.26), Color(red: 0.01, green: 0.20, blue: 0.12)]
        case .red: [Color(red: 0.55, green: 0.09, blue: 0.12), Color(red: 0.25, green: 0.02, blue: 0.04)]
        case .walnut: [Color(red: 0.34, green: 0.19, blue: 0.10), Color(red: 0.13, green: 0.065, blue: 0.025)]
        }
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
            Canvas { context, size in
                for x in stride(from: 0.0, through: size.width, by: 5) {
                    let opacity = 0.018 + Double(Int(x) % 13) / 1500
                    context.stroke(Path { path in
                        path.move(to: CGPoint(x: x, y: 0))
                        path.addLine(to: CGPoint(x: x + 80, y: size.height))
                    }, with: .color(.white.opacity(opacity)), lineWidth: 1)
                }
            }
            RadialGradient(colors: [.white.opacity(0.12), .clear], center: .topLeading, startRadius: 0, endRadius: 700)
        }
    }
}

struct ToolbarButton: View {
    let title: String
    let systemImage: String
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: systemImage).font(.system(size: 20, weight: .semibold))
                Text(title).font(.system(size: 12, weight: .bold))
            }
            .foregroundStyle(isEnabled ? .white : .white.opacity(0.32))
            .frame(width: 60, height: 54)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .focusable(false)
        .disabled(!isEnabled)
    }
}
