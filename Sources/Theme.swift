// صلاتي — © 0xF8D · Voidenns

import SwiftUI

extension Font {
    enum AppWeight { case medium, bold, heavy }

    /// خط Tajawal للواجهة
    static func app(_ size: CGFloat, _ w: AppWeight = .bold) -> Font {
        switch w {
        case .medium: return .custom("Tajawal-Medium", size: size)
        case .bold: return .custom("Tajawal-Bold", size: size)
        case .heavy: return .custom("Tajawal-ExtraBold", size: size)
        }
    }

    /// خط Amiri للعناوين
    static func amiri(_ size: CGFloat, bold: Bool = true) -> Font {
        .custom(bold ? "Amiri-Bold" : "Amiri-Regular", size: size)
    }

    /// خط المصحف
    static func quran(_ size: CGFloat) -> Font {
        .custom("AmiriQuran-Regular", size: size)
    }
}

struct AppBackground: View {
    var body: some View {
        ZStack {
            Palette.bg
            StarPattern(tile: 64, opacity: 0.16)
        }
        .ignoresSafeArea()
    }
}

struct CardBackground: ViewModifier {
    var radius: CGFloat = 24
    var padding: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Palette.card)
                    .shadow(color: Palette.green.opacity(0.06), radius: 10, y: 6)
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(Palette.line, lineWidth: 1)
            )
    }
}

extension View {
    func card(radius: CGFloat = 24, padding: CGFloat = 0) -> some View {
        modifier(CardBackground(radius: radius, padding: padding))
    }

    /// عرض مريح على الآيباد
    func readableWidth(_ w: CGFloat = 560) -> some View {
        frame(maxWidth: w).frame(maxWidth: .infinity)
    }
}

/// كرت أخضر بزخرفة ذهبية
struct GreenPanel<Content: View>: View {
    var radius: CGFloat = 30
    @ViewBuilder var content: Content

    var body: some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                ZStack {
                    Palette.heroGradient
                    RadialGradient(colors: [Color(hex: 0x1D6A55), .clear], center: .topLeading,
                                   startRadius: 0, endRadius: 240)
                    StarPattern(tile: 56, opacity: 0.16)
                    // أقواس القبة
                    Circle()
                        .stroke(Palette.gold.opacity(0.33), lineWidth: 1)
                        .frame(width: 180, height: 180)
                        .background(Circle().stroke(Palette.gold.opacity(0.07), lineWidth: 36))
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                        .offset(x: -50, y: -50)
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .shadow(color: Palette.green.opacity(0.25), radius: 20, y: 14)
    }
}

/// رقم داخل مثمن ذهبي
struct OctagonNumber: View {
    let n: Int
    var size: CGFloat = 38

    var body: some View {
        ZStack {
            OctagonShape()
                .stroke(Palette.gold, lineWidth: 1.4)
            Text(Fmt.number(n))
                .font(.app(n > 99 ? 11 : 13, .heavy))
                .foregroundStyle(Palette.green)
        }
        .frame(width: size, height: size)
    }
}

struct OctagonShape: Shape {
    func path(in r: CGRect) -> Path {
        let pts: [(CGFloat, CGFloat)] = [(20, 1), (26, 7), (35, 7), (35, 15), (39, 20), (35, 25), (35, 33), (26, 33),
                                         (20, 39), (14, 33), (5, 33), (5, 25), (1, 20), (5, 15), (5, 7), (14, 7)]
        var p = Path()
        for (i, pt) in pts.enumerated() {
            let q = CGPoint(x: r.minX + pt.0 / 40 * r.width, y: r.minY + pt.1 / 40 * r.height)
            if i == 0 { p.move(to: q) } else { p.addLine(to: q) }
        }
        p.closeSubpath()
        return p
    }
}

struct PageHeader: View {
    let small: String
    let title: String
    var trailing: AnyView? = nil

    var body: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 0) {
                Text(small)
                    .font(.app(13, .bold))
                    .foregroundStyle(Palette.sub)
                Text(title)
                    .font(.amiri(34))
                    .foregroundStyle(Palette.green)
            }
            Spacer()
            if let trailing { trailing }
        }
        .padding(.horizontal, 22)
        .padding(.top, 8)
    }
}

struct Pill: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(Palette.gold)
            Text(text)
                .font(.app(12, .heavy))
                .foregroundStyle(Palette.green)
                .lineLimit(1)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Capsule().fill(Palette.card))
        .overlay(Capsule().stroke(Palette.line, lineWidth: 1))
    }
}

struct SectionTitle: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.app(13, .heavy))
            .foregroundStyle(Palette.sub)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 6)
    }
}
