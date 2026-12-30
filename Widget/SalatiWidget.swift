// صلاتي — © 0xF8D · Voidenns
//
// ويدجت شاشة القفل والرئيسية. يحسب المواقيت بنفسه (بدون نت) من الموقع والإعدادات
// اللي حفظها التطبيق، والعداد يمشي لحاله بالثانية.

import SwiftUI
import WidgetKit

@main
struct SalatiWidgets: WidgetBundle {
    var body: some Widget {
        TimesWidget()
        CountdownWidget()
        NextPrayerWidget()
    }
}

// MARK: - البيانات

struct PrayerEntry: TimelineEntry {
    let date: Date
    let place: String
    let day: [(Prayer, Date)]
    let moment: PrayerMoment

    static func make(at now: Date) -> PrayerEntry {
        let place = SharedStore.place ?? .fallback
        let settings = SharedStore.settings
        AppLang.english = settings.english == true
        CalcConfig.method = CalcMethod.by(settings.method ?? 0)
        let t = PrayerCalculator.times(for: now, at: place.coords)
        let day = Prayer.allCases.map { ($0, settings.adjusted(t.time($0), for: $0)) }
        let m = PrayerSchedule.moment(at: now, coords: place.coords, settings: settings)
        return PrayerEntry(date: now, place: place.name, day: day, moment: m)
    }
}

struct PrayerProvider: TimelineProvider {
    func placeholder(in context: Context) -> PrayerEntry { .make(at: Date()) }

    func getSnapshot(in context: Context, completion: @escaping (PrayerEntry) -> Void) {
        completion(.make(at: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PrayerEntry>) -> Void) {
        let now = Date()
        let place = SharedStore.place ?? .fallback
        let points = PrayerSchedule.changePoints(from: now, hours: 24, coords: place.coords, settings: SharedStore.settings)
        var entries = [PrayerEntry.make(at: now)]
        // ثانية بعد كل لحظة تغيير عشان الحالة تكون محسومة
        entries += points.map { PrayerEntry.make(at: $0.addingTimeInterval(1)) }
        completion(Timeline(entries: entries, policy: .after(now.addingTimeInterval(6 * 3600))))
    }
}

private let shortNames: [Prayer: String] = [
    .fajr: L("فجر","Fajr"), .sunrise: L("شروق","Sun"), .dhuhr: L("ظهر","Dhuhr"), .asr: L("عصر","Asr"), .maghrib: L("مغرب","Mgrb"), .isha: L("عشاء","Isha"),
]

// MARK: - ١) جدول الصلوات

struct TimesWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: SharedStore.widgetKind, provider: PrayerProvider()) { e in
            TimesView(entry: e).widgetBackgroundCompat()
        }
        .configurationDisplayName(L("مواقيت اليوم","Today's times"))
        .description(L("الصلوات الست، والجاية مظللة","The six prayers, next one highlighted"))
        .supportedFamilies([.accessoryRectangular, .systemMedium])
    }
}

struct TimesView: View {
    @Environment(\.widgetFamily) var family
    let entry: PrayerEntry

    private func isNext(_ p: Prayer) -> Bool {
        entry.moment.prayer == p && Calendar.current.isDate(entry.moment.adhan, inSameDayAs: entry.date)
    }

    var body: some View {
        if family == .systemMedium {
            medium
        } else {
            grid
        }
    }

    /// ٣ صفوف × عمودين، مثل صورة شاشة القفل
    private var grid: some View {
        let rows: [[Prayer]] = [[.fajr, .sunrise], [.dhuhr, .asr], [.maghrib, .isha]]
        return VStack(spacing: 1) {
            ForEach(0..<3, id: \.self) { r in
                HStack(spacing: 4) {
                    ForEach(rows[r]) { p in
                        cell(p)
                    }
                }
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }

    private func cell(_ p: Prayer) -> some View {
        let t = entry.day.first { $0.0 == p }?.1 ?? entry.date
        let on = isNext(p)
        return HStack(spacing: 2) {
            Text(shortNames[p] ?? "")
                .font(.system(size: 12, weight: on ? .heavy : .semibold, design: .rounded))
            Spacer(minLength: 2)
            Text(Fmt.time(t))
                .font(.system(size: 12, weight: on ? .heavy : .medium, design: .rounded))
                .monospacedDigit()
        }
        .padding(.horizontal, 5)
        .padding(.vertical, 1.5)
        .background(
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(Color.white.opacity(on ? 0.28 : 0))
        )
        .widgetAccentable(on)
    }

    private var medium: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(entry.moment.phase == .iqama ? L("الإقامة بعد","Iqama in") : L("الصلاة الجاية","Next prayer"))
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(Palette.mint)
                    Text(entry.moment.prayer.name(on: entry.moment.adhan))
                        .font(.custom("Amiri-Bold", size: 26))
                        .foregroundStyle(Palette.goldLight)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 0) {
                    Text(L("باقي","Left"))
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(Palette.mint)
                    Text(timerInterval: entry.date...max(entry.date, entry.moment.target), countsDown: true)
                        .font(.system(size: 26, weight: .heavy, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(Palette.cream)
                        .multilineTextAlignment(.trailing)
                        .environment(\.layoutDirection, .leftToRight)
                }
                .frame(maxWidth: 130, alignment: .trailing)
            }
            HStack(spacing: 0) {
                ForEach(Prayer.allCases) { p in
                    let t = entry.day.first { $0.0 == p }?.1 ?? entry.date
                    VStack(spacing: 2) {
                        Text(shortNames[p] ?? "")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                        Text(Fmt.time(t))
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                    }
                    .foregroundStyle(isNext(p) ? Palette.goldLight : Palette.cream.opacity(0.85))
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(.horizontal, 4)
        .environment(\.layoutDirection, .rightToLeft)
    }
}

// MARK: - ٢) العداد: أذان المغرب بعد ٢٨ د / إقامة المغرب بعد ٨:٤٢

struct CountdownWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "SalatiCountdown", provider: PrayerProvider()) { e in
            CountdownView(entry: e).widgetBackgroundCompat()
        }
        .configurationDisplayName(L("العداد","Countdown"))
        .description(L("كم باقي على الأذان، وبعد الأذان كم باقي على الإقامة","Time to adhan, then to iqama"))
        .supportedFamilies([.accessoryRectangular, .accessoryInline])
    }
}

struct CountdownView: View {
    @Environment(\.widgetFamily) var family
    let entry: PrayerEntry

    private var m: PrayerMoment { entry.moment }
    private var title: String {
        (m.phase == .iqama ? L("إقامة ","Iqama ") : L("أذان ","Adhan ")) + m.prayer.name(on: m.adhan)
    }

    var body: some View {
        if family == .accessoryInline {
            ViewThatFits {
                Text("\(title) \(Fmt.time(m.target))")
            }
        } else {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Image(systemName: m.phase == .iqama ? "person.2.fill" : "speaker.wave.2.fill")
                        .font(.system(size: 10, weight: .bold))
                    Text(title)
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                    Spacer(minLength: 0)
                    Text(Fmt.time(m.target))
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .opacity(0.75)
                }
                .widgetAccentable()
                HStack(spacing: 4) {
                    Text(L("بعد","In"))
                        .font(.system(size: 20, weight: .heavy, design: .rounded))
                    Text(timerInterval: entry.date...max(entry.date, m.target), countsDown: true)
                        .font(.system(size: 20, weight: .heavy, design: .rounded))
                        .monospacedDigit()
                        .environment(\.layoutDirection, .leftToRight)
                        .multilineTextAlignment(.leading)
                }
                ProgressView(timerInterval: m.periodStart...max(m.periodStart.addingTimeInterval(1), m.target),
                             countsDown: false) {
                    EmptyView()
                } currentValueLabel: {
                    EmptyView()
                }
                .progressViewStyle(.linear)
                .tint(.white)
            }
            .environment(\.layoutDirection, .rightToLeft)
        }
    }
}

// MARK: - ٣) الصلاة الجاية (دائري + مربع صغير)

struct NextPrayerWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "SalatiNext", provider: PrayerProvider()) { e in
            NextPrayerView(entry: e).widgetBackgroundCompat()
        }
        .configurationDisplayName(L("الصلاة الجاية","Next prayer"))
        .description(L("اسم الصلاة الجاية ووقتها","The next prayer and its time"))
        .supportedFamilies([.accessoryCircular, .systemSmall])
    }
}

struct NextPrayerView: View {
    @Environment(\.widgetFamily) var family
    let entry: PrayerEntry

    private var m: PrayerMoment { entry.moment }

    var body: some View {
        if family == .systemSmall {
            small
        } else {
            circular
        }
    }

    private var circular: some View {
        Gauge(value: m.progress(at: entry.date)) {
            EmptyView()
        } currentValueLabel: {
            VStack(spacing: -1) {
                Text(shortNames[m.prayer] ?? "")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                Text(Fmt.time(m.target))
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .minimumScaleFactor(0.7)
            }
        }
        .gaugeStyle(.accessoryCircularCapacity)
        .widgetAccentable()
    }

    private var small: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(m.phase == .iqama ? L("الإقامة","Iqama") : L("الصلاة الجاية","Next prayer"))
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(Palette.mint)
            Spacer(minLength: 0)
            Text(m.prayer.name(on: m.adhan))
                .font(.custom("Amiri-Bold", size: 30))
                .foregroundStyle(Palette.goldLight)
            HStack(spacing: 4) {
                Text(L("بعد","In"))
                Text(timerInterval: entry.date...max(entry.date, m.target), countsDown: true)
                    .monospacedDigit()
                    .environment(\.layoutDirection, .leftToRight)
            }
            .font(.system(size: 18, weight: .heavy, design: .rounded))
            .foregroundStyle(Palette.cream)
            Text("\(Fmt.time(m.target)) · \(entry.place)")
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundStyle(Palette.mint)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .environment(\.layoutDirection, .rightToLeft)
    }
}

// MARK: - الخلفية (iOS 17 يطلب containerBackground)

struct WidgetBG: ViewModifier {
    @Environment(\.widgetFamily) var family

    private var isAccessory: Bool {
        family == .accessoryCircular || family == .accessoryRectangular || family == .accessoryInline
    }

    @ViewBuilder
    private var bg: some View {
        if isAccessory {
            Color.clear
        } else {
            ZStack {
                Palette.heroGradient
                StarPattern(tile: 44, opacity: 0.14)
            }
        }
    }

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOSApplicationExtension 17.0, *) {
            content.containerBackground(for: .widget) { bg }
        } else {
            content.padding(isAccessory ? 0 : 14).background(bg)
        }
    }
}

extension View {
    func widgetBackgroundCompat() -> some View { modifier(WidgetBG()) }
}
