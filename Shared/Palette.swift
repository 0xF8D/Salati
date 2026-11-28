// صلاتي — © 0xF8D · Voidenns

import SwiftUI

enum Palette {
    static let bg = Color(hex: 0xF7F4EC)
    static let card = Color(hex: 0xFFFDF8)
    static let paper = Color(hex: 0xFFFDF6)
    static let green = Color(hex: 0x0E4A3A)
    static let green2 = Color(hex: 0x082C22)
    static let greenLight = Color(hex: 0x0F5240)
    static let gold = Color(hex: 0xC9A24F)
    static let goldLight = Color(hex: 0xE8C878)
    static let ink = Color(hex: 0x16302A)
    static let sub = Color(hex: 0x6F7F76)
    static let line = Color(hex: 0xE7E1D2)
    static let mint = Color(hex: 0xB9D6C7)
    static let cream = Color(hex: 0xF6ECD2)
    static let danger = Color(hex: 0xB4533C)

    static var heroGradient: LinearGradient {
        LinearGradient(colors: [Color(hex: 0x0F5240), Color(hex: 0x082C22)],
                       startPoint: .topTrailing, endPoint: .bottomLeading)
    }

    static var goldGradient: LinearGradient {
        LinearGradient(colors: [goldLight, gold], startPoint: .leading, endPoint: .trailing)
    }
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: alpha)
    }
}

/// نجمة رباعية بدائرة (زخرفة الخلفية)
struct EightStar: Shape {
    func path(in r: CGRect) -> Path {
        let c = CGPoint(x: r.midX, y: r.midY)
        let R = min(r.width, r.height) / 2
        let inner = R * 0.38
        var p = Path()
        for i in 0..<8 {
            let a = Double(i) * .pi / 4 - .pi / 2
            let rad = i % 2 == 0 ? R : inner
            let pt = CGPoint(x: c.x + CGFloat(cos(a)) * rad, y: c.y + CGFloat(sin(a)) * rad)
            if i == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
        }
        p.closeSubpath()
        let cr = R * 0.23
        p.addEllipse(in: CGRect(x: c.x - cr, y: c.y - cr, width: cr * 2, height: cr * 2))
        return p
    }
}

/// نقش النجوم المتكرر
struct StarPattern: View {
    var tile: CGFloat = 64
    var color: Color = Palette.gold
    var opacity: Double = 0.18

    var body: some View {
        Canvas { ctx, size in
            let star = EightStar().path(in: CGRect(x: 0, y: 0, width: tile * 0.82, height: tile * 0.82))
            var y: CGFloat = -tile / 2
            var row = 0
            while y < size.height + tile {
                var x: CGFloat = row % 2 == 0 ? 0 : -tile / 2
                while x < size.width + tile {
                    let t = star.offsetBy(dx: x + tile * 0.09, dy: y + tile * 0.09)
                    ctx.stroke(t, with: .color(color.opacity(opacity)), lineWidth: 1)
                    x += tile
                }
                y += tile
                row += 1
            }
        }
        .allowsHitTesting(false)
    }
}
