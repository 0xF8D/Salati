// صلاتي — © 0xF8D · Voidenns

import SwiftUI
import WidgetKit
import UserNotifications

@main
struct SalatiApp: App {
    @StateObject private var model = AppModel.shared
    @Environment(\.scenePhase) private var phase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(model)
                .environment(\.layoutDirection, model.settings.english == true ? .leftToRight : .rightToLeft)
                .environment(\.locale, Locale(identifier: model.settings.english == true ? "en" : "ar"))
                .preferredColorScheme(model.colorScheme)
                .id(model.settings.english == true ? "en" : "ar")
                .onAppear { model.start() }
        }
        .onChange(of: phase) { p in
            if p == .active { model.refresh() }
            if p == .background { model.reschedule() }
        }
    }
}

/// الحالة العامة: الموقع، الإعدادات، والمواقيت
final class AppModel: ObservableObject {
    static let shared = AppModel()

    @Published var place: SavedPlace {
        didSet {
            SharedStore.place = place
            recompute()
        }
    }
    @Published var settings: PrayerSettings {
        didSet {
            SharedStore.settings = settings
            AppLang.english = settings.english == true
            CalcConfig.method = CalcMethod.by(settings.method ?? 0)
            recompute()
        }
    }
    @Published private(set) var today: DayTimes
    @Published var tab: Tab = .times
    @Published var adhkarSegment = 0

    enum Tab: Int { case times, quran, adhkar, qibla, settings }

    let location = LocationService()
    private var started = false

    init() {
        let p = SharedStore.place ?? .fallback
        place = p
        let s = SharedStore.settings
        settings = s
        AppLang.english = s.english == true
        CalcConfig.method = CalcMethod.by(s.method ?? 0)
        today = PrayerCalculator.times(for: Date(), at: p.coords)
    }

    var hasRealLocation: Bool { SharedStore.place != nil }

    /// المظهر المختار: فاتح/داكن/حسب النظام
    var colorScheme: ColorScheme? {
        switch settings.appearance {
        case 1: return .light
        case 2: return .dark
        default: return nil
        }
    }

    func start() {
        guard !started else { return }
        started = true
        UNUserNotificationCenter.current().delegate = NotificationDelegate.shared
        location.onUpdate = { [weak self] coords, name, precise in
            guard let self, self.place.automatic else { return }
            let moved = abs(coords.latitude - self.place.coords.latitude) > 0.02
                || abs(coords.longitude - self.place.coords.longitude) > 0.02
            if moved || SharedStore.place == nil {
                self.place = SavedPlace(name: name, coords: coords, automatic: true)
            } else if precise && self.place.name != name {
                self.place.name = name
            }
        }
        if place.automatic { location.request() }
        Notifier.requestPermission { [weak self] in self?.reschedule() }
        UpdateChecker.shared.check()
    }

    func refresh() {
        recompute()
        if place.automatic { location.request() }
        UpdateChecker.shared.check()
    }

    private func recompute() {
        today = PrayerCalculator.times(for: Date(), at: place.coords)
        reschedule()
    }

    func reschedule() {
        Notifier.schedule(place: place, settings: settings)
        WidgetCenter.shared.reloadAllTimelines()
    }

    func useAutomaticLocation() {
        place.automatic = true
        location.request()
    }

    func moment(at now: Date) -> PrayerMoment {
        PrayerSchedule.moment(at: now, coords: place.coords, settings: settings)
    }

    func adhan(_ p: Prayer, on day: DayTimes) -> Date {
        settings.adjusted(day.time(p), for: p)
    }
}

struct RootView: View {
    @EnvironmentObject var model: AppModel

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch model.tab {
                case .times: HomeView()
                case .quran: QuranHomeView()
                case .adhkar: AdhkarView()
                case .qibla: QiblaView()
                case .settings: SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            TabBar(selection: $model.tab)
                .padding(.horizontal, 16)
                .padding(.bottom, 6)
        }
        .background(AppBackground())
    }
}

struct TabBar: View {
    @Binding var selection: AppModel.Tab

    private struct Item: Identifiable {
        let tab: AppModel.Tab
        let title: String
        let icon: String
        var id: Int { tab.rawValue }
    }

    private let items: [Item] = [
        Item(tab: .times, title: L("المواقيت", "Times"), icon: "building.columns.fill"),
        Item(tab: .quran, title: L("القرآن", "Quran"), icon: "book.closed.fill"),
        Item(tab: .adhkar, title: L("الأذكار", "Adhkar"), icon: "hands.sparkles.fill"),
        Item(tab: .qibla, title: L("القبلة", "Qibla"), icon: "location.north.circle.fill"),
        Item(tab: .settings, title: L("الإعدادات", "Settings"), icon: "gearshape.fill"),
    ]

    var body: some View {
        HStack(spacing: 4) {
            ForEach(items) { item in
                let on = selection == item.tab
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { selection = item.tab }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: item.icon)
                            .font(.system(size: 19, weight: .semibold))
                        Text(item.title)
                            .font(.app(11, .heavy))
                    }
                    .foregroundStyle(on ? Palette.green : Palette.sub)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(on ? Palette.green.opacity(0.07) : .clear)
                    )
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(6)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Palette.card.opacity(0.96))
                .shadow(color: Palette.green.opacity(0.12), radius: 15, y: 10)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Palette.line, lineWidth: 1)
        )
    }
}
