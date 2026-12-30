// صلاتي — © 0xF8D · Voidenns

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// لون يتبدّل حسب الوضع الفاتح/الداكن تلقائياً.
func dynColor(_ light: UInt32, _ dark: UInt32) -> Color {
    #if canImport(UIKit)
    return Color(UIColor { tc in
        let h = tc.userInterfaceStyle == .dark ? dark : light
        return UIColor(red: CGFloat((h >> 16) & 0xFF) / 255,
                       green: CGFloat((h >> 8) & 0xFF) / 255,
                       blue: CGFloat(h & 0xFF) / 255, alpha: 1)
    })
    #else
    return Color(hex: light)
    #endif
}

enum Palette {
    static let bg = dynColor(0xF7F4EC, 0x0C1511)
    static let card = dynColor(0xFFFDF8, 0x16211B)
    static let paper = dynColor(0xFFFDF6, 0x1B271F)
    static let green = dynColor(0x0E4A3A, 0x1FA373)
    static let green2 = Color(hex: 0x082C22)            // نص على خلفية ذهبية — غامق دائماً
    static let greenLight = dynColor(0x0F5240, 0x2EA67C)
    static let gold = dynColor(0xC9A24F, 0xDDB867)
    static let goldLight = Color(hex: 0xE8C878)          // على خلفية خضراء — فاتح دائماً
    static let ink = dynColor(0x16302A, 0xEAF3EC)
    static let sub = dynColor(0x6F7F76, 0x9CB2A4)
    static let line = dynColor(0xE7E1D2, 0x273228)
    static let mint = Color(hex: 0xB9D6C7)               // على خلفية خضراء — فاتح دائماً
    static let cream = Color(hex: 0xF6ECD2)              // على خلفية خضراء — فاتح دائماً
    static let danger = dynColor(0xB4533C, 0xE0795E)

    static var heroGradient: LinearGradient {
        LinearGradient(colors: [dynColor(0x0F5240, 0x114F3C), dynColor(0x082C22, 0x072018)],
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
