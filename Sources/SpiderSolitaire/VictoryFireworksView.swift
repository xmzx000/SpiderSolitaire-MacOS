import SwiftUI

struct VictoryFireworksView: View {
    let startDate: Date

    private let bursts: [FireworkBurst] = [
        .init(delay: 0.00, x: 0.19, y: 0.25, color: Color(red: 1.00, green: 0.78, blue: 0.25), particles: 38, seed: 11),
        .init(delay: 0.34, x: 0.73, y: 0.22, color: Color(red: 0.34, green: 0.82, blue: 1.00), particles: 42, seed: 29),
        .init(delay: 0.95, x: 0.47, y: 0.34, color: Color(red: 1.00, green: 0.38, blue: 0.46), particles: 40, seed: 43),
        .init(delay: 1.48, x: 0.86, y: 0.37, color: Color(red: 0.46, green: 0.94, blue: 0.67), particles: 36, seed: 71),
        .init(delay: 2.06, x: 0.31, y: 0.19, color: Color(red: 0.82, green: 0.58, blue: 1.00), particles: 42, seed: 89),
        .init(delay: 2.72, x: 0.62, y: 0.28, color: Color(red: 1.00, green: 0.86, blue: 0.45), particles: 46, seed: 107),
        .init(delay: 3.35, x: 0.12, y: 0.40, color: Color(red: 0.30, green: 0.78, blue: 1.00), particles: 34, seed: 131),
        .init(delay: 3.82, x: 0.79, y: 0.18, color: Color(red: 1.00, green: 0.48, blue: 0.31), particles: 44, seed: 157),
        .init(delay: 4.56, x: 0.42, y: 0.24, color: Color(red: 0.42, green: 0.95, blue: 0.78), particles: 38, seed: 181),
        .init(delay: 5.12, x: 0.92, y: 0.32, color: Color(red: 1.00, green: 0.76, blue: 0.22), particles: 36, seed: 211),
        .init(delay: 5.74, x: 0.24, y: 0.33, color: Color(red: 1.00, green: 0.40, blue: 0.58), particles: 40, seed: 233),
        .init(delay: 6.38, x: 0.67, y: 0.17, color: Color(red: 0.42, green: 0.77, blue: 1.00), particles: 46, seed: 263),
        .init(delay: 7.02, x: 0.50, y: 0.39, color: Color(red: 1.00, green: 0.87, blue: 0.48), particles: 38, seed: 293),
        .init(delay: 7.60, x: 0.08, y: 0.23, color: Color(red: 0.58, green: 0.95, blue: 0.65), particles: 36, seed: 317),
        .init(delay: 8.18, x: 0.82, y: 0.30, color: Color(red: 0.84, green: 0.58, blue: 1.00), particles: 42, seed: 347),
        .init(delay: 8.86, x: 0.36, y: 0.16, color: Color(red: 1.00, green: 0.46, blue: 0.34), particles: 44, seed: 373),
        .init(delay: 9.44, x: 0.58, y: 0.29, color: Color(red: 0.35, green: 0.84, blue: 1.00), particles: 40, seed: 401),
        .init(delay: 10.08, x: 0.16, y: 0.36, color: Color(red: 1.00, green: 0.80, blue: 0.30), particles: 38, seed: 431),
        .init(delay: 10.62, x: 0.88, y: 0.20, color: Color(red: 1.00, green: 0.42, blue: 0.55), particles: 42, seed: 463),
        .init(delay: 11.20, x: 0.52, y: 0.21, color: Color(red: 0.51, green: 0.96, blue: 0.72), particles: 48, seed: 487)
    ]

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            Canvas { context, size in
                let elapsed = max(0, timeline.date.timeIntervalSince(startDate))
                let cycleDuration = 12.8
                let cycleTime = elapsed.truncatingRemainder(dividingBy: cycleDuration)

                context.blendMode = .plusLighter
                for burst in bursts {
                    draw(burst, at: cycleTime, in: &context, size: size)
                    if cycleTime < 2.3 {
                        draw(burst, at: cycleTime + cycleDuration, in: &context, size: size)
                    }
                }
            }
        }
        .accessibilityHidden(true)
    }

    private func draw(_ burst: FireworkBurst, at time: TimeInterval, in context: inout GraphicsContext, size: CGSize) {
        let rocketDuration = 0.72
        let localTime = time - burst.delay
        guard localTime >= 0 else { return }

        let destination = CGPoint(x: size.width * burst.x, y: size.height * burst.y)
        let launchPoint = CGPoint(x: size.width * (0.45 + seededValue(burst.seed) * 0.1), y: size.height - 54)

        if localTime < rocketDuration {
            let progress = localTime / rocketDuration
            let eased = 1 - pow(1 - progress, 2.2)
            let point = CGPoint(
                x: launchPoint.x + (destination.x - launchPoint.x) * eased,
                y: launchPoint.y + (destination.y - launchPoint.y) * eased
            )
            let previousProgress = max(0, progress - 0.08)
            let previousEased = 1 - pow(1 - previousProgress, 2.2)
            let previous = CGPoint(
                x: launchPoint.x + (destination.x - launchPoint.x) * previousEased,
                y: launchPoint.y + (destination.y - launchPoint.y) * previousEased
            )
            var trail = Path()
            trail.move(to: previous)
            trail.addLine(to: point)
            context.opacity = 0.86
            context.stroke(trail, with: .color(burst.color), lineWidth: 2)
            context.fill(Path(ellipseIn: CGRect(x: point.x - 2.5, y: point.y - 2.5, width: 5, height: 5)), with: .color(.white))
            context.opacity = 1
            return
        }

        let age = localTime - rocketDuration
        let lifetime = 2.35
        guard age <= lifetime else { return }
        let fade = pow(max(0, 1 - age / lifetime), 1.35)
        let previousAge = max(0, age - 0.075)

        for index in 0..<burst.particles {
            let angleJitter = (seededValue(burst.seed + index * 17) - 0.5) * 0.11
            let angle = Double(index) / Double(burst.particles) * Double.pi * 2 + angleJitter
            let speed = 72 + seededValue(burst.seed + index * 31) * 76
            let drag = 1 - seededValue(burst.seed + index * 47) * 0.12
            let distance = speed * age * pow(drag, age)
            let previousDistance = speed * previousAge * pow(drag, previousAge)
            let gravity = 33 + seededValue(burst.seed + index * 59) * 18
            let point = CGPoint(
                x: destination.x + cos(angle) * distance,
                y: destination.y + sin(angle) * distance + gravity * age * age
            )
            let previousPoint = CGPoint(
                x: destination.x + cos(angle) * previousDistance,
                y: destination.y + sin(angle) * previousDistance + gravity * previousAge * previousAge
            )

            var streak = Path()
            streak.move(to: previousPoint)
            streak.addLine(to: point)
            let alternateColor = index.isMultiple(of: 7) ? Color.white : burst.color
            context.opacity = fade * (0.58 + seededValue(index + burst.seed) * 0.36)
            context.stroke(streak, with: .color(alternateColor), lineWidth: index.isMultiple(of: 5) ? 2.1 : 1.25)
        }
        context.opacity = 1
    }

    private func seededValue(_ seed: Int) -> Double {
        let value = sin(Double(seed) * 12.9898 + 78.233) * 43_758.5453
        return value - floor(value)
    }
}

private struct FireworkBurst {
    let delay: TimeInterval
    let x: Double
    let y: Double
    let color: Color
    let particles: Int
    let seed: Int
}
