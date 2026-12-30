// صلاتي — © 0xF8D · Voidenns
//
// الرئيسية: العداد للأذان/الإقامة، وجدول صلوات اليوم.
// قبل الأذان بأكثر من ٣٠ دقيقة: «بعد ١ س ١٢ د». آخر ٣٠ دقيقة: عداد بالثواني.
// بعد الأذان: عداد للإقامة.

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var model: AppModel

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { ctx in
            let now = ctx.date
            let m = model.moment(at: now)
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    header(now)
                    UpdateBanner()
                        .padding(.horizontal, 16)
                        .padding(.top, 10)
                    if m.phase == .iqama {
                        AdhanBanner(prayer: m.prayer, date: m.adhan)
                            .padding(.horizontal, 16)
                            .padding(.top, 12)
                    }
                    HeroCard(moment: m, now: now)
                        .padding(.horizontal, 16)
                        .padding(.top, 14)
                    PrayerList(now: now, moment: m)
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                    HStack(spacing: 12) {
                        Shortcut(icon: "hands.sparkles.fill", title: L("الأذكار","Adhkar"), sub: L("الصباح والمساء وغيرها","Morning, evening & more")) {
                            model.adhkarSegment = 0
                            model.tab = .adhkar
                        }
                        Shortcut(icon: "circle.dotted", title: L("المسبحة","Tasbih"), sub: L("سبّح وعد","Count your dhikr")) {
                            model.adhkarSegment = 1
                            model.tab = .adhkar
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    if !model.hasRealLocation {
                        LocationHint()
                            .padding(.horizontal, 16)
                            .padding(.top, 12)
                    }
                    Color.clear.frame(height: 100)
                }
                .readableWidth()
            }
        }
    }

    private func greeting(_ now: Date) -> String {
        let h = Calendar.current.component(.hour, from: now)
        return (4..<12).contains(h) ? L("صباح الخير","Good morning") : L("مساء الخير","Good evening")
    }

    private func header(_ now: Date) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(greeting(now))
                        .font(.app(13, .bold))
                        .foregroundStyle(Palette.sub)
                    Text(L("ميقات","Miqat"))
                        .font(.amiri(36))
                        .foregroundStyle(Palette.green)
                }
                Spacer()
                Button {
                    model.tab = .settings
                } label: {
                    Pill(icon: "mappin.circle.fill", text: model.place.name)
                }
                .buttonStyle(.plain)
            }
            HStack(spacing: 4) {
                Text(Fmt.hijri(now) + L(" هـ",""))
                    .foregroundStyle(Palette.gold)
                Text("·")
                Text(Fmt.gregorian(now))
            }
            .font(.app(13, .bold))
            .foregroundStyle(Palette.sub)
        }
        .padding(.horizontal, 22)
        .padding(.top, 8)
    }
}

struct HeroCard: View {
    let moment: PrayerMoment
    let now: Date

    private var remaining: TimeInterval { moment.target.timeIntervalSince(now) }
    private var close: Bool { moment.phase == .iqama || remaining <= 30 * 60 }

    var body: some View {
        GreenPanel {
            VStack(alignment: .leading, spacing: 0) {
                Text(moment.phase == .iqama ? L("باقي على إقامة","Until Iqama") : L("باقي على أذان","Until Adhan"))
                    .font(.app(13, .bold))
                    .foregroundStyle(Palette.mint)
                Text(moment.prayer.name(on: moment.adhan))
                    .font(.amiri(42))
                    .foregroundStyle(Palette.goldLight)
                    .padding(.top, -2)

                Group {
                    if close {
                        Text(Fmt.clock(remaining))
                            .font(.system(size: 60, weight: .heavy, design: .rounded))
                            .monospacedDigit()
                            .environment(\.layoutDirection, .leftToRight)
                    } else {
                        Text(L("بعد ","in ") + Fmt.remaining(remaining))
                            .font(.app(40, .heavy))
                    }
                }
                .foregroundStyle(Palette.cream)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.top, -6)
                .contentTransition(.numericText())

                Spacer(minLength: 14)

                GeometryReader { g in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.white.opacity(0.12))
                        Capsule().fill(Palette.goldGradient)
                            .frame(width: max(6, g.size.width * moment.progress(at: now)))
                    }
                }
                .frame(height: 6)

                HStack {
                    Text("\(L("الأذان","Adhan")) \(Fmt.time(moment.adhan))")
                    Spacer()
                    Text("\(L("الإقامة","Iqama")) \(Fmt.time(moment.iqama))")
                }
                .font(.app(12, .bold))
                .foregroundStyle(Palette.mint)
                .padding(.top, 8)
            }
            .padding(.horizontal, 22)
            .padding(.top, 22)
            .padding(.bottom, 18)
            .frame(height: 236)
        }
    }
}

/// «حان وقت صلاة المغرب»
struct AdhanBanner: View {
    let prayer: Prayer
    let date: Date

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "speaker.wave.2.fill")
                .font(.system(size: 16, weight: .bold))
            VStack(alignment: .leading, spacing: 1) {
                Text(L("حان وقت صلاة ","Time for ") + prayer.name(on: date) + L("","") )
                    .font(.app(15, .heavy))
                Text(L("الله أكبر","Allahu Akbar"))
                    .font(.amiri(15))
                    .opacity(0.85)
            }
            Spacer()
            Text(Fmt.time(date))
                .font(.app(14, .heavy))
        }
        .foregroundStyle(Palette.green2)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Palette.goldGradient)
        )
    }
}

struct PrayerList: View {
    @EnvironmentObject var model: AppModel
    let now: Date
    let moment: PrayerMoment

    var body: some View {
        let day = PrayerCalculator.times(for: now, at: model.place.coords)
        VStack(spacing: 0) {
            ForEach(Prayer.allCases) { p in
                let t = model.adhan(p, on: day)
                let isNext = p == moment.prayer && Calendar.current.isDate(moment.adhan, inSameDayAs: now)
                let done = t <= now && !isNext
                row(p, t, done: done, next: isNext)
                if p != .isha {
                    DashedLine()
                        .stroke(Palette.line, style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                        .frame(height: 1)
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 6)
        .card()
    }

    private func row(_ p: Prayer, _ t: Date, done: Bool, next: Bool) -> some View {
        HStack(spacing: 12) {
            Image(systemName: p.symbol)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(next ? Palette.goldLight : Palette.green)
                .frame(width: 34, height: 34)
                .background(
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(next ? Palette.green : Palette.green.opacity(0.05))
                )
            Text(p.name(on: t))
                .font(.app(p.isPrayer ? 16 : 14, .heavy))
            if next {
                Text(moment.phase == .iqama ? L("الحين","Now") : L("الجاية","Next"))
                    .font(.app(10, .heavy))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(Palette.gold))
            }
            Spacer()
            HStack(spacing: 3) {
                Text(Fmt.time(t))
                    .font(.app(16, .heavy))
                Text(Fmt.ampm(t))
                    .font(.app(11, .bold))
                    .foregroundStyle(Palette.sub)
            }
        }
        .foregroundStyle(next ? Palette.green : Palette.ink)
        .padding(.vertical, 10)
        .padding(.horizontal, next ? 10 : 4)
        .background(
            Group {
                if next {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(LinearGradient(colors: [Palette.gold.opacity(0.14), .clear],
                                             startPoint: .leading, endPoint: .trailing))
                }
            }
        )
        .padding(.horizontal, next ? -6 : 0)
        .opacity(done ? 0.42 : (p.isPrayer ? 1 : 0.7))
    }
}

struct DashedLine: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.minX, y: r.midY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.midY))
        return p
    }
}

struct LocationHint: View {
    @EnvironmentObject var model: AppModel

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "location.fill")
                .foregroundStyle(Palette.gold)
            VStack(alignment: .leading, spacing: 2) {
                Text(L("المواقيت حالياً على الرياض","Times are set to Riyadh"))
                    .font(.app(14, .heavy))
                    .foregroundStyle(Palette.ink)
                Text(L("اسمح بالموقع عشان تطلع على مدينتك بالضبط، أو اختر مدينتك من الإعدادات.","Allow location for your exact city, or pick it in Settings."))
                    .font(.app(12, .medium))
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            Button(L("فعّل","Enable")) { model.useAutomaticLocation() }
                .font(.app(13, .heavy))
                .foregroundStyle(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Capsule().fill(Palette.green))
        }
        .padding(14)
        .card(radius: 18)
    }
}

struct Shortcut: View {
    let icon: String
    let title: String
    let sub: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Palette.goldLight)
                    .frame(width: 36, height: 36)
                    .background(RoundedRectangle(cornerRadius: 11, style: .continuous).fill(Palette.green))
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(.app(14, .heavy))
                        .foregroundStyle(Palette.ink)
                    Text(sub)
                        .font(.app(11, .bold))
                        .foregroundStyle(Palette.sub)
                }
                Spacer(minLength: 0)
            }
            .padding(12)
            .card(radius: 18)
        }
        .buttonStyle(.plain)
    }
}
