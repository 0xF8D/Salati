// ميقات — © 0xF8D · Voidenns

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var model: AppModel
    @ObservedObject private var player = AdhanPlayer.shared
    @State private var pickCity = false
    @State private var showAdjust = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                PageHeader(small: L("ميقات","Miqat"), title: L("الإعدادات","Settings"))

                locationCard
                appearanceCard
                adhanCard
                iqamaCard
                adjustCard
                widgetCard
                aboutCard

                Color.clear.frame(height: 90)
            }
            .readableWidth()
        }
        .sheet(isPresented: $pickCity) {
            CityPicker { city in
                model.place = SavedPlace(name: city.name, coords: city.coords, automatic: false)
                pickCity = false
            }
        }
        .onDisappear { player.stop() }
    }

    // MARK: الموقع

    private var locationCard: some View {
        VStack(spacing: 0) {
            row(icon: "mappin.circle.fill", title: L("المدينة","City"), value: model.place.name)
            divider
            Button {
                model.useAutomaticLocation()
            } label: {
                HStack {
                    row(icon: "location.fill", title: L("حدد موقعي تلقائياً","Use my location"),
                        value: model.place.automatic ? L("مفعّل","On") : nil)
                    if model.place.automatic {
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(Palette.green)
                    }
                }
            }
            .buttonStyle(.plain)
            if model.location.denied && model.place.automatic {
                Text(L("الموقع مقفل. افتح الإعدادات ← ميقات ← الموقع، أو اختر مدينتك يدوي.","Location is off. Open Settings ← Miqat ← Location, or pick your city manually."))
                    .font(.app(12, .medium))
                    .foregroundStyle(Palette.danger)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 8)
            }
            divider
            Button {
                pickCity = true
            } label: {
                HStack {
                    row(icon: "list.bullet", title: L("اختر مدينة يدوي","Pick a city"), value: nil)
                    Image(systemName: "chevron.left").font(.system(size: 13, weight: .bold)).foregroundStyle(Palette.sub)
                }
            }
            .buttonStyle(.plain)
            divider
            row(icon: "function", title: L("طريقة الحساب","Method"), value: L("أم القرى","Umm al-Qura"))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
        .card(radius: 20)
        .padding(.horizontal, 16)
    }

    // MARK: الأذان

    private var appearanceCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                icon("circle.lefthalf.filled")
                Text(L("المظهر","Appearance"))
                    .font(.app(16, .heavy))
                    .foregroundStyle(Palette.ink)
                Spacer()
            }
            Segments(selection: Binding(
                get: { model.settings.appearance ?? 0 },
                set: { model.settings.appearance = $0 }
            ), items: [L("حسب النظام","System"), L("فاتح","Light"), L("داكن","Dark")])

            Rectangle().fill(Palette.line).frame(height: 1).padding(.vertical, 2)
            Toggle(isOn: Binding(
                get: { model.settings.english == true },
                set: { model.settings.english = $0 }
            )) {
                HStack(spacing: 10) {
                    icon("character.bubble")
                    Text(L("اللغة الإنقليزية", "English"))
                        .font(.app(15, .heavy))
                        .foregroundStyle(Palette.ink)
                }
            }
            .tint(Palette.green)
        }
        .padding(16)
        .card(radius: 20)
    }

    private var adhanCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(L("تنبيه الأذان","Adhan alert"))
                    .font(.app(16, .heavy))
                    .foregroundStyle(Palette.ink)
                Spacer()
                Button {
                    player.toggle()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: player.playing ? "stop.fill" : "play.fill")
                        Text(player.playing ? L("وقّف","Stop") : L("اسمع الصوت","Play sound"))
                    }
                    .font(.app(13, .heavy))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Palette.green))
                }
                .buttonStyle(.plain)
            }
            .padding(.vertical, 12)

            ForEach(Prayer.prayers) { p in
                divider
                Toggle(isOn: Binding(
                    get: { model.settings.adhanOn(p) },
                    set: { model.settings.adhanEnabled[p.rawValue] = $0 }
                )) {
                    HStack(spacing: 10) {
                        icon(p.symbol)
                        Text(p.name)
                            .font(.app(15, .heavy))
                            .foregroundStyle(Palette.ink)
                    }
                }
                .tint(Palette.green)
                .padding(.vertical, 8)
            }

            divider
            Toggle(isOn: Binding(
                get: { model.settings.preReminderOn },
                set: { model.settings.preReminderEnabled = $0 }
            )) {
                HStack(spacing: 10) {
                    icon("bell.badge")
                    VStack(alignment: .leading, spacing: 2) {
                        Text(L("تنبيه قبل الأذان","Pre-adhan reminder"))
                            .font(.app(15, .heavy))
                            .foregroundStyle(Palette.ink)
                        Text(L("جرس قبل الأذان بـ ","A bell ") + Fmt.number(model.settings.preMinutes) + L(" دقائق"," min before adhan"))
                            .font(.app(12, .medium))
                            .foregroundStyle(Palette.sub)
                    }
                }
            }
            .tint(Palette.green)
            .padding(.vertical, 8)

            Text(L("التنبيه يشغل بداية الأذان (٣٠ ثانية، أقصى مدة يسمح فيها الآيفون). تأكد إن الجوال مو صامت.","The alert plays the start of the adhan (30s, the iOS max). Make sure your phone isn't silent."))
                .font(.app(12, .medium))
                .foregroundStyle(Palette.sub)
                .padding(.vertical, 10)
        }
        .padding(.horizontal, 16)
        .card(radius: 20)
        .padding(.horizontal, 16)
    }

    // MARK: الإقامة

    private var iqamaCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(L("وقت الإقامة بعد الأذان","Iqama time after adhan"))
                .font(.app(16, .heavy))
                .foregroundStyle(Palette.ink)
                .padding(.vertical, 12)
            ForEach(Prayer.prayers) { p in
                divider
                MinuteStepper(title: p.name, symbol: p.symbol, range: 0...60,
                              value: Binding(
                                get: { model.settings.iqama(for: p) },
                                set: { model.settings.iqamaMinutes[p.rawValue] = $0 }
                              ), suffix: L("د","min"))
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 4)
        .card(radius: 20)
        .padding(.horizontal, 16)
    }

    // MARK: تعديل يدوي

    private var adjustCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation { showAdjust.toggle() }
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(L("تعديل المواقيت يدوي","Adjust times manually"))
                            .font(.app(16, .heavy))
                            .foregroundStyle(Palette.ink)
                        Text(L("لو مسجد حيكم يأذن قبل أو بعد بدقايق","If your local mosque calls a few minutes earlier or later"))
                            .font(.app(12, .medium))
                            .foregroundStyle(Palette.sub)
                    }
                    Spacer()
                    Image(systemName: showAdjust ? "chevron.up" : "chevron.down")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Palette.sub)
                }
                .padding(.vertical, 12)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if showAdjust {
                ForEach(Prayer.prayers) { p in
                    divider
                    MinuteStepper(title: p.name, symbol: p.symbol, range: -15...15,
                                  value: Binding(
                                    get: { model.settings.adjust(for: p) },
                                    set: { model.settings.adjustMinutes[p.rawValue] = $0 }
                                  ), suffix: L("د","min"), signed: true)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 4)
        .card(radius: 20)
        .padding(.horizontal, 16)
    }

    // MARK: الويدجت

    private var widgetCard: some View {
        HStack(alignment: .top, spacing: 12) {
            icon("lock.iphone")
            VStack(alignment: .leading, spacing: 4) {
                Text(L("ويدجت شاشة القفل","Lock-screen widget"))
                    .font(.app(15, .heavy))
                    .foregroundStyle(Palette.ink)
                Text(L("اضغط مطول على شاشة القفل ← تخصيص ← أضف ويدجت ← ميقات. فيه جدول الصلوات، والعداد للأذان والإقامة.","Long-press the lock screen ← Customize ← add a widget ← Miqat. It shows the prayer schedule and the adhan/iqama countdown."))
                    .font(.app(12, .medium))
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .card(radius: 20)
        .padding(.horizontal, 16)
    }

    // MARK: عن التطبيق

    private var aboutCard: some View {
        VStack(spacing: 10) {
            Text(L("ميقات","Miqat"))
                .font(.amiri(30))
                .foregroundStyle(Palette.green)
            Text(L("نسخة ","Version ") + UpdateChecker.shared.current)
                .font(.app(12, .bold))
                .foregroundStyle(Palette.sub)

            HStack(spacing: 8) {
                credit("0xF8D")
                Text("·").foregroundStyle(Palette.gold)
                credit("Voidenns")
            }
            .environment(\.layoutDirection, .leftToRight)
            .padding(.top, 2)

            HStack(spacing: 14) {
                Link(destination: AppLinks.privacy) {
                    Text(L("سياسة الخصوصية","Privacy Policy"))
                }
                Link(destination: AppLinks.support) {
                    Text(L("الدعم","Support"))
                }
                Link(destination: AppLinks.site) {
                    Text(L("الموقع","Website"))
                }
            }
            .font(.app(12, .heavy))
            .foregroundStyle(Palette.gold)
            Text("Saudi Made")
                .font(.app(11, .heavy))
                .foregroundStyle(Palette.green.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .card(radius: 20)
        .padding(.horizontal, 16)
    }

    private func credit(_ name: String) -> some View {
        Text(name)
            .font(.app(15, .heavy))
            .foregroundStyle(Palette.green)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Capsule().fill(Palette.gold.opacity(0.14)))
    }

    // MARK: أدوات

    private var divider: some View {
        Rectangle().fill(Palette.line).frame(height: 1)
    }

    private func icon(_ name: String) -> some View {
        Image(systemName: name)
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(Palette.green)
            .frame(width: 32, height: 32)
            .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Palette.green.opacity(0.06)))
    }

    private func row(icon name: String, title: String, value: String?) -> some View {
        HStack(spacing: 10) {
            icon(name)
            Text(title)
                .font(.app(15, .heavy))
                .foregroundStyle(Palette.ink)
            Spacer()
            if let value {
                Text(value)
                    .font(.app(14, .bold))
                    .foregroundStyle(Palette.sub)
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }
}

struct MinuteStepper: View {
    let title: String
    let symbol: String
    let range: ClosedRange<Int>
    @Binding var value: Int
    var suffix: String
    var signed = false

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Palette.green)
                .frame(width: 32, height: 32)
                .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Palette.green.opacity(0.06)))
            Text(title)
                .font(.app(15, .heavy))
                .foregroundStyle(Palette.ink)
            Spacer()
            HStack(spacing: 0) {
                button("minus", -1)
                Text(label)
                    .font(.app(15, .heavy))
                    .foregroundStyle(Palette.green)
                    .frame(minWidth: 52)
                button("plus", 1)
            }
            .background(Capsule().fill(Palette.green.opacity(0.05)))
        }
        .padding(.vertical, 8)
    }

    private var label: String {
        let sign = signed && value > 0 ? "+" : (value < 0 ? "-" : "")
        return "\(sign)\(Fmt.number(abs(value))) \(suffix)"
    }

    private func button(_ icon: String, _ d: Int) -> some View {
        Button {
            let v = value + d
            if range.contains(v) { value = v }
        } label: {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Palette.green)
                .frame(width: 34, height: 34)
        }
        .buttonStyle(.plain)
    }
}

struct CityPicker: View {
    let onPick: (City) -> Void
    @State private var query = ""
    @Environment(\.dismiss) private var dismiss

    private var list: [City] {
        let q = query.trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else { return City.all }
        return City.all.filter { $0.name.contains(q) || $0.region.contains(q) }
    }

    var body: some View {
        NavigationStack {
            List(list) { c in
                Button {
                    onPick(c)
                } label: {
                    HStack {
                        Text(c.name)
                            .font(.app(16, .heavy))
                            .foregroundStyle(Palette.ink)
                        Spacer()
                        Text(c.region)
                            .font(.app(13, .bold))
                            .foregroundStyle(Palette.sub)
                    }
                }
            }
            .searchable(text: $query, prompt: L("ابحث عن مدينة","Search for a city"))
            .navigationTitle(L("اختر مدينتك","Choose your city"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L("إغلاق","Done")) { dismiss() }
                }
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
}
