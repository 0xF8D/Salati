// صلاتي — © 0xF8D · Voidenns
//
// البوصلة: الكعبة ثابتة فوق، والقرص يلف حسب اتجاه الجوال.
// لما يكون الجوال باتجاه القبلة (±٥ درجات) يصير أخضر ويهتز خفيف.

import SwiftUI
import UIKit

struct QiblaView: View {
    @EnvironmentObject var model: AppModel
    @ObservedObject private var loc = AppModel.shared.location
    @State private var aligned = false

    private var qibla: Double { PrayerCalculator.qibla(from: model.place.coords) }

    /// فرق الزاوية بين وجه الجوال والقبلة (-180...180)
    private var delta: Double? {
        guard let h = loc.heading else { return nil }
        var d = qibla - h
        d = fmod(d + 540, 360) - 180
        return d
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                PageHeader(small: L("اتجاه الكعبة المشرفة","Direction of the Kaaba"), title: L("القبلة","Qibla"),
                           trailing: AnyView(Pill(icon: "mappin.circle.fill", text: model.place.name)))

                compass
                    .padding(.top, 26)

                status
                    .padding(.top, 22)

                HStack(spacing: 12) {
                    info(L("الاتجاه","Direction"), "\(Fmt.number(Int(qibla.rounded())))°")
                    info(L("المسافة لمكة","Distance to Mecca"), "\(Fmt.number(Int(PrayerCalculator.distanceToMecca(from: model.place.coords).rounded()))) \(L("كم","km"))")
                }
                .padding(.horizontal, 16)
                .padding(.top, 18)

                Text(L("حط الجوال على سطح مستوي وبعيد عن المغناطيس والحديد. لو البوصلة مو دقيقة، حرك الجوال على شكل ٨.","Place the phone on a flat surface away from magnets and metal. If the compass is off, move the phone in a figure-8."))
                    .font(.app(12, .medium))
                    .foregroundStyle(Palette.sub)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)
                    .padding(.top, 16)

                Color.clear.frame(height: 100)
            }
            .readableWidth()
        }
        .onAppear { loc.startHeading() }
        .onDisappear { loc.stopHeading() }
        .onChange(of: delta.map { abs($0) < 5 } ?? false) { now in
            if now && !aligned {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            }
            aligned = now
        }
    }

    private var compass: some View {
        let dialRotation = -(loc.heading ?? 0)
        let on = delta.map { abs($0) < 5 } ?? false
        return ZStack {
            // القرص
            ZStack {
                Circle()
                    .fill(Palette.card)
                    .shadow(color: Palette.green.opacity(0.12), radius: 24, y: 12)
                Circle()
                    .stroke(Palette.line, lineWidth: 1)
                Circle()
                    .stroke(Palette.gold.opacity(0.5), lineWidth: 1)
                    .padding(16)
                ForEach(0..<72) { i in
                    Rectangle()
                        .fill(i % 18 == 0 ? Palette.green : Palette.gold.opacity(i % 2 == 0 ? 0.7 : 0.35))
                        .frame(width: i % 18 == 0 ? 2.5 : 1.2, height: i % 2 == 0 ? 12 : 7)
                        .offset(y: -128)
                        .rotationEffect(.degrees(Double(i) * 5))
                }
                ForEach(0..<4) { i in
                    Text(AppLang.english ? ["N","E","S","W"][i] : ["ش","ق","ج","غ"][i])
                        .font(.app(15, .heavy))
                        .foregroundStyle(i == 0 ? Palette.danger : Palette.sub)
                        .rotationEffect(.degrees(-Double(i) * 90 - dialRotation))
                        .offset(y: -104)
                        .rotationEffect(.degrees(Double(i) * 90))
                }
                // علامة القبلة على القرص
                Image(systemName: "triangle.fill")
                    .font(.system(size: 12))
                    .foregroundStyle(Palette.gold)
                    .offset(y: -146)
                    .rotationEffect(.degrees(qibla))
                StarPattern(tile: 40, opacity: 0.12)
                    .clipShape(Circle())
                    .padding(40)
            }
            .rotationEffect(.degrees(dialRotation))
            .animation(.easeOut(duration: 0.25), value: dialRotation)

            // السهم: يأشر للقبلة
            QiblaNeedle(color: on ? Palette.green : Palette.gold)
                .frame(width: 26, height: 190)
                .rotationEffect(.degrees(delta ?? qibla))
                .animation(.easeOut(duration: 0.25), value: delta ?? qibla)

            Circle()
                .fill(on ? Palette.green : Palette.gold)
                .frame(width: 18, height: 18)
                .overlay(Circle().stroke(.white, lineWidth: 3))

            // الكعبة فوق
            KaabaIcon()
                .frame(width: 38, height: 38)
                .offset(y: -186)
        }
        .frame(width: 300, height: 300)
        .padding(.top, 30)
        .environment(\.layoutDirection, .leftToRight)
    }

    private var status: some View {
        Group {
            if loc.heading == nil {
                Label(L("البوصلة مو متوفرة. وجه الجوال على ","Compass unavailable. Face ") + "\(Fmt.number(Int(qibla.rounded())))°" + L(" من الشمال"," from North"), systemImage: "location.north")
                    .foregroundStyle(Palette.sub)
            } else if let d = delta, abs(d) < 5 {
                Label(L("أنت باتجاه القبلة","You're facing the Qibla"), systemImage: "checkmark.circle.fill")
                    .foregroundStyle(Palette.green)
            } else if let d = delta {
                Label(d > 0 ? L("لف يمين شوي","Turn slightly right") : L("لف يسار شوي","Turn slightly left"),
                      systemImage: d > 0 ? "arrow.turn.up.right" : "arrow.turn.up.left")
                    .foregroundStyle(Palette.gold)
            }
        }
        .font(.app(17, .heavy))
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background(Capsule().fill(Palette.card))
        .overlay(Capsule().stroke(Palette.line, lineWidth: 1))
    }

    private func info(_ k: String, _ v: String) -> some View {
        VStack(spacing: 4) {
            Text(k)
                .font(.app(12, .bold))
                .foregroundStyle(Palette.sub)
            Text(v)
                .font(.app(20, .heavy))
                .foregroundStyle(Palette.green)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .card(radius: 18)
    }
}

struct QiblaNeedle: View {
    let color: Color

    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            ZStack {
                Path { p in
                    p.move(to: CGPoint(x: w / 2, y: 0))
                    p.addLine(to: CGPoint(x: w, y: h / 2))
                    p.addLine(to: CGPoint(x: 0, y: h / 2))
                    p.closeSubpath()
                }
                .fill(color)
                Path { p in
                    p.move(to: CGPoint(x: w / 2, y: h))
                    p.addLine(to: CGPoint(x: w, y: h / 2))
                    p.addLine(to: CGPoint(x: 0, y: h / 2))
                    p.closeSubpath()
                }
                .fill(Palette.line)
            }
        }
    }
}

struct KaabaIcon: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(Color(hex: 0x1B1B1B))
            VStack(spacing: 0) {
                Rectangle()
                    .fill(Palette.goldGradient)
                    .frame(height: 4)
                    .padding(.top, 9)
                Spacer()
            }
            RoundedRectangle(cornerRadius: 1)
                .fill(Palette.gold.opacity(0.85))
                .frame(width: 7, height: 11)
                .frame(maxHeight: .infinity, alignment: .bottom)
                .offset(x: 6, y: -1)
        }
        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
        .shadow(color: .black.opacity(0.2), radius: 4, y: 2)
    }
}
