import SwiftUI

enum NoctaTheme {
    static let accent = Color(red: 0.55, green: 0.45, blue: 1.0)
    static let background = Color(red: 0.035, green: 0.04, blue: 0.07)
    static let card = Color.white.opacity(0.065)
    static let red = Color(red: 0.88, green: 0.28, blue: 0.25)
    static let gold = Color(red: 0.95, green: 0.77, blue: 0.33)
    static let muted = Color.white.opacity(0.62)
}

extension Color {
    init(noctaHex: String, fallback: Color = .gray) {
        if let value = NoctaHexColor(hex: noctaHex) {
            self.init(red: value.red, green: value.green, blue: value.blue)
        } else {
            self = fallback
        }
    }
}

struct NoctaCard<Content: View>: View {
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(NoctaTheme.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(Color.white.opacity(0.07), lineWidth: 1)
            )
    }
}

struct NoctaBadgePill: View {
    let badge: NoctaBadge

    var body: some View {
        Text(badge.label)
            .font(.system(size: 11, weight: .bold, design: .rounded))
            .lineLimit(1)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(
                Capsule(style: .continuous)
                    .fill(Color(noctaHex: badge.backgroundHex))
            )
            .foregroundStyle(Color(noctaHex: badge.foregroundHex))
    }
}

struct NoctaBackground: View {
    var body: some View {
        LinearGradient(
            colors: [
                NoctaTheme.background,
                Color(red: 0.09, green: 0.06, blue: 0.17),
                NoctaTheme.background
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}

struct NoctaCatIcon: View {
    var size: CGFloat = 30

    var body: some View {
        Canvas { context, canvasSize in
            let s = min(canvasSize.width, canvasSize.height) / 108.0
            func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * s, y: y * s) }

            context.fill(
                Path(CGRect(origin: .zero, size: canvasSize)),
                with: .color(Color(red: 0.91, green: 0.19, blue: 0.19))
            )

            var ears = Path()
            ears.move(to: pt(30, 44)); ears.addLine(to: pt(24, 19)); ears.addLine(to: pt(51, 31)); ears.closeSubpath()
            ears.move(to: pt(78, 44)); ears.addLine(to: pt(84, 19)); ears.addLine(to: pt(57, 31)); ears.closeSubpath()
            context.fill(ears, with: .color(.white))

            var innerEars = Path()
            innerEars.move(to: pt(33, 40)); innerEars.addLine(to: pt(30, 25)); innerEars.addLine(to: pt(45, 31)); innerEars.closeSubpath()
            innerEars.move(to: pt(75, 40)); innerEars.addLine(to: pt(78, 25)); innerEars.addLine(to: pt(63, 31)); innerEars.closeSubpath()
            context.fill(innerEars, with: .color(Color(red: 1.0, green: 0.76, blue: 0.86)))

            context.fill(
                Path(ellipseIn: CGRect(x: 27 * s, y: 35 * s, width: 54 * s, height: 54 * s)),
                with: .color(.white)
            )

            let ink = Color(red: 0.17, green: 0.14, blue: 0.31)
            for center in [pt(45, 58), pt(63, 58)] {
                context.fill(
                    Path(ellipseIn: CGRect(x: center.x - 3.4 * s, y: center.y - 3.4 * s, width: 6.8 * s, height: 6.8 * s)),
                    with: .color(ink)
                )
            }
            for center in [pt(46.4, 56.6), pt(64.4, 56.6)] {
                context.fill(
                    Path(ellipseIn: CGRect(x: center.x - 1.1 * s, y: center.y - 1.1 * s, width: 2.2 * s, height: 2.2 * s)),
                    with: .color(.white.opacity(0.9))
                )
            }

            var nose = Path()
            nose.move(to: pt(54, 66)); nose.addLine(to: pt(50.6, 62.4)); nose.addLine(to: pt(57.4, 62.4)); nose.closeSubpath()
            context.fill(nose, with: .color(Color(red: 1.0, green: 0.62, blue: 0.75)))

            var whiskers = Path()
            whiskers.move(to: pt(34, 62)); whiskers.addLine(to: pt(20, 58))
            whiskers.move(to: pt(34, 68)); whiskers.addLine(to: pt(20, 69))
            whiskers.move(to: pt(74, 62)); whiskers.addLine(to: pt(88, 58))
            whiskers.move(to: pt(74, 68)); whiskers.addLine(to: pt(88, 69))
            context.stroke(whiskers, with: .color(.white), style: StrokeStyle(lineWidth: 2.2 * s, lineCap: .round))
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.22, style: .continuous))
    }
}
