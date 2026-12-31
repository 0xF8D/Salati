// صلاتي — © 0xF8D · Voidenns
//
// أذكار بعد الصلاة (من حصن المسلم) والمسبحة الإلكترونية.

import SwiftUI
import UIKit

// MARK: - البيانات

struct Dhikr: Identifiable {
    enum Source {
        case text(String)
        case ayah(AyahRef)
        case surah(Int)
    }

    let id: Int
    let source: Source
    let count: Int
    /// العدد بعد الفجر والمغرب لو يختلف
    var fajrMaghribCount: Int? = nil
    /// يقال بعد الفجر والمغرب بس
    var fajrMaghribOnly = false
    /// يقال بعد الفجر بس
    var fajrOnly = false
    var note: String? = nil
    var en: String? = nil        // ترجمة المعنى بالإنقليزي
    var enNote: String? = nil    // ترجمة الملاحظة

    func times(fajrMaghrib: Bool) -> Int {
        fajrMaghrib ? (fajrMaghribCount ?? count) : count
    }

    var text: String {
        switch source {
        case .text(let t):
            return t
        case .ayah(let r):
            return Quran.shared.text(r)
        case .surah(let n):
            guard let s = Quran.shared.surah(n) else { return "" }
            let body = (1...s.ayahCount).map { a in
                Quran.shared.text(AyahRef(surah: n, ayah: a)) + " \u{06DD}" + Fmt.number(a)
            }.joined(separator: " ")
            return Quran.basmala + "\n" + body
        }
    }

    var isQuran: Bool {
        if case .text = source { return false }
        return true
    }

    static let afterPrayer: [Dhikr] = [
        Dhikr(id: 1, source: .text("أستغفر الله"), count: 3, en: "I seek the forgiveness of Allah."),
        Dhikr(id: 2, source: .text("اللهم أنت السلام، ومنك السلام، تباركت يا ذا الجلال والإكرام"), count: 1, en: "O Allah, You are Peace and from You comes peace. Blessed are You, O Possessor of majesty and honour."),
        Dhikr(id: 3, source: .text("لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء قدير، اللهم لا مانع لما أعطيت، ولا معطي لما منعت، ولا ينفع ذا الجد منك الجد"), count: 1, en: "None has the right to be worshipped but Allah alone, without partner. To Him belongs sovereignty and praise, and He is over all things omnipotent. O Allah, none can withhold what You grant, and none can grant what You withhold, and no might or wealth can benefit anyone against You."),
        Dhikr(id: 4, source: .text("لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء قدير، لا حول ولا قوة إلا بالله، لا إله إلا الله، ولا نعبد إلا إياه، له النعمة وله الفضل وله الثناء الحسن، لا إله إلا الله مخلصين له الدين ولو كره الكافرون"), count: 1, en: "None has the right to be worshipped but Allah alone, without partner. To Him belongs sovereignty and praise, and He is over all things omnipotent. There is no might or power except with Allah. None has the right to be worshipped but Allah, and we worship none but Him. To Him belongs all favour, grace, and glorious praise. None has the right to be worshipped but Allah, and we are sincere in faith and devotion to Him even though the disbelievers detest it."),
        Dhikr(id: 5, source: .text("سبحان الله"), count: 33, en: "Glory is to Allah."),
        Dhikr(id: 6, source: .text("الحمد لله"), count: 33, en: "Praise is to Allah."),
        Dhikr(id: 7, source: .text("الله أكبر"), count: 33, en: "Allah is the Greatest."),
        Dhikr(id: 8, source: .text("لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء قدير"), count: 1,
              note: "تمام المئة", en: "None has the right to be worshipped but Allah alone, without partner. To Him belongs sovereignty and praise, and He is over all things omnipotent.", enNote: "Completing one hundred"),
        Dhikr(id: 9, source: .ayah(AyahRef(surah: 2, ayah: 255)), count: 1, note: "آية الكرسي", en: "Allah — there is no deity except Him, the Ever-Living, the Sustainer of existence. Neither drowsiness overtakes Him nor sleep... His Kursi extends over the heavens and the earth, and He is the Most High, the Most Great.", enNote: "Ayat al-Kursi"),
        Dhikr(id: 10, source: .surah(112), count: 1, fajrMaghribCount: 3, note: "سورة الإخلاص", en: "Say, He is Allah, [who is] One, Allah, the Eternal Refuge. He neither begets nor is born, nor is there to Him any equivalent.", enNote: "Surah Al-Ikhlas"),
        Dhikr(id: 11, source: .surah(113), count: 1, fajrMaghribCount: 3, note: "سورة الفلق", en: "Say, I seek refuge in the Lord of daybreak, from the evil of that which He created...", enNote: "Surah Al-Falaq"),
        Dhikr(id: 12, source: .surah(114), count: 1, fajrMaghribCount: 3, note: "سورة الناس", en: "Say, I seek refuge in the Lord of mankind, the Sovereign of mankind, the God of mankind...", enNote: "Surah An-Nas"),
        Dhikr(id: 13, source: .text("لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، يحيي ويميت، وهو على كل شيء قدير"), count: 10,
              fajrMaghribOnly: true, note: "بعد الفجر والمغرب", en: "None has the right to be worshipped but Allah alone, without partner. To Him belongs sovereignty and praise. He gives life and causes death, and He is over all things omnipotent.", enNote: "After Fajr and Maghrib"),
        Dhikr(id: 14, source: .text("اللهم إني أسألك علماً نافعاً، ورزقاً طيباً، وعملاً متقبلاً"), count: 1,
              fajrOnly: true, note: "بعد الفجر", en: "O Allah, I ask You for beneficial knowledge, good provision, and accepted deeds.", enNote: "After Fajr"),
        Dhikr(id: 15, source: .text("اللهم أعني على ذكرك وشكرك وحسن عبادتك"), count: 1, en: "O Allah, help me to remember You, to thank You, and to worship You well."),
    ]
}

enum Haptics {
    static var enabled: Bool {
        get { UserDefaults.standard.object(forKey: "haptics") as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: "haptics") }
    }

    static func tap() {
        guard enabled else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func done() {
        guard enabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}

// MARK: - صفحة الأذكار

struct AdhkarView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground().ignoresSafeArea()
                VStack(spacing: 0) {
                PageHeader(small: L("اذكر الله يذكرك","Remember Allah"), title: L("الأذكار","Adhkar"))
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 10) {
                        ForEach(AdhkarData.categories) { c in
                            NavigationLink {
                                destination(c)
                            } label: {
                                menuRow(icon: c.icon, title: c.title, sub: c.subtitle)
                            }
                            .buttonStyle(.plain)
                        }
                        NavigationLink {
                            TasbihView().navigationTitle(L("المسبحة","Tasbih")).navigationBarTitleDisplayMode(.inline)
                        } label: {
                            menuRow(icon: "circle.hexagongrid.fill", title: L("المسبحة","Tasbih"), sub: L("عدّاد التسبيح","Dhikr counter"))
                        }
                        .buttonStyle(.plain)
                        Color.clear.frame(height: 90)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 14)
                    .readableWidth()
                }
                .scrollContentBackground(.hidden)
                }
            }
        }
    }

    @ViewBuilder private func destination(_ c: DhikrCategory) -> some View {
        if c.id == "afterpray" {
            AfterPrayerAdhkar()
                .navigationTitle(c.title)
                .navigationBarTitleDisplayMode(.inline)
        } else {
            DhikrListView(category: c)
        }
    }

    private func menuRow(icon: String, title: String, sub: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Palette.green)
                .frame(width: 46, height: 46)
                .background(RoundedRectangle(cornerRadius: 13, style: .continuous).fill(Palette.green.opacity(0.08)))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.app(16, .heavy)).foregroundStyle(Palette.ink)
                Text(sub).font(.app(12, .medium)).foregroundStyle(Palette.sub)
            }
            Spacer()
            Image(systemName: "chevron.left")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Palette.sub)
        }
        .padding(14)
        .card(radius: 18)
    }
}

/// عرض عام لقائمة أذكار قسم (عدّاد لكل ذكر).
struct DhikrListView: View {
    let category: DhikrCategory
    @State private var remaining: [Int: Int] = [:]

    private var items: [Dhikr] { category.items }
    private func left(_ d: Dhikr) -> Int { remaining[d.id] ?? d.count }
    private var doneCount: Int { items.filter { left($0) == 0 }.count }

    var body: some View {
        ZStack {
            AppBackground().ignoresSafeArea()
            ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                HStack {
                    Text("\(L("خلصت ",""))\(Fmt.number(doneCount))\(L(" من "," of "))\(Fmt.number(items.count))\(L(""," done"))")
                        .font(.app(13, .heavy))
                        .foregroundStyle(Palette.sub)
                    Spacer()
                    Button { withAnimation { remaining = [:] } } label: {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Palette.green)
                            .frame(width: 34, height: 34)
                            .background(Circle().fill(Palette.card))
                            .overlay(Circle().stroke(Palette.line, lineWidth: 1))
                    }
                }
                .padding(.horizontal, 4)

                ForEach(items) { d in card(d) }

                if doneCount == items.count && !items.isEmpty {
                    VStack(spacing: 6) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 34))
                            .foregroundStyle(Palette.gold)
                        Text(L("تقبّل الله منك","May Allah accept it"))
                            .font(.amiri(26))
                            .foregroundStyle(Palette.green)
                    }
                    .padding(.vertical, 20)
                }
                Color.clear.frame(height: 90)
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .readableWidth()
            }
            .scrollContentBackground(.hidden)
        }
        .navigationTitle(category.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func card(_ d: Dhikr) -> some View {
        let total = d.count
        let l = left(d)
        let finished = l == 0
        return Button {
            guard l > 0 else { return }
            withAnimation(.easeOut(duration: 0.15)) { remaining[d.id] = l - 1 }
            if l - 1 == 0 { Haptics.done() } else { Haptics.tap() }
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                if let note = d.note {
                    Text(AppLang.english ? (d.enNote ?? note) : note)
                        .font(.app(11, .heavy))
                        .foregroundStyle(Palette.gold)
                }
                Text(d.text)
                    .font(d.isQuran ? .quran(20) : .amiri(21, bold: false))
                    .lineSpacing(d.isQuran ? 10 : 6)
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                if AppLang.english, let en = d.en {
                    Text(en)
                        .font(.app(14))
                        .foregroundStyle(Palette.sub)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                HStack {
                    if total > 1 {
                        GeometryReader { g in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Palette.green.opacity(0.07))
                                Capsule().fill(Palette.goldGradient)
                                    .frame(width: g.size.width * Double(total - l) / Double(total))
                            }
                        }
                        .frame(height: 5)
                    } else {
                        Spacer()
                    }
                    Spacer(minLength: 12)
                    HStack(spacing: 4) {
                        if finished {
                            Image(systemName: "checkmark")
                        } else {
                            Text(Fmt.number(l))
                        }
                        if total > 1 && !finished {
                            Text("\(L("من","of")) \(Fmt.number(total))").opacity(0.7)
                        }
                    }
                    .font(.app(13, .heavy))
                    .foregroundStyle(finished ? .white : Palette.green)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(finished ? Palette.green : Palette.green.opacity(0.07)))
                }
            }
            .padding(16)
            .card(radius: 20)
            .opacity(finished ? 0.5 : 1)
        }
        .buttonStyle(.plain)
    }
}

struct AfterPrayerAdhkar: View {
    @EnvironmentObject var model: AppModel
    @State private var fajrMaghrib: Bool = false
    @State private var remaining: [Int: Int] = [:]
    @State private var didInit = false

    private var items: [Dhikr] {
        Dhikr.afterPrayer.filter { d in
            if d.fajrOnly { return fajrMaghrib }
            if d.fajrMaghribOnly { return fajrMaghrib }
            return true
        }
    }

    @State private var isFajr = false

    private func left(_ d: Dhikr) -> Int { remaining[d.id] ?? d.times(fajrMaghrib: fajrMaghrib) }

    private var doneCount: Int { items.filter { left($0) == 0 }.count }

    var body: some View {
        ZStack {
            AppBackground().ignoresSafeArea()
            ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                HStack(spacing: 8) {
                    chip(L("الفجر والمغرب","Fajr & Maghrib"), on: fajrMaghrib) { set(fajrMaghrib: true) }
                    chip(L("الظهر والعصر والعشاء","Dhuhr, Asr & Isha"), on: !fajrMaghrib) { set(fajrMaghrib: false) }
                    Spacer()
                    Button {
                        withAnimation { remaining = [:] }
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Palette.green)
                            .frame(width: 34, height: 34)
                            .background(Circle().fill(Palette.card))
                            .overlay(Circle().stroke(Palette.line, lineWidth: 1))
                    }
                }

                HStack {
                    Text("\(L("خلصت ",""))\(Fmt.number(doneCount))\(L(" من "," of "))\(Fmt.number(items.count))\(L(""," done"))")
                        .font(.app(13, .heavy))
                        .foregroundStyle(Palette.sub)
                    Spacer()
                    Text(L("اضغط على الذكر عشان تعد","Tap a dhikr to count"))
                        .font(.app(12, .medium))
                        .foregroundStyle(Palette.sub)
                }
                .padding(.horizontal, 4)

                ForEach(items) { d in
                    card(d)
                }

                if doneCount == items.count {
                    VStack(spacing: 6) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 34))
                            .foregroundStyle(Palette.gold)
                        Text(L("تقبّل الله منك","May Allah accept it"))
                            .font(.amiri(26))
                            .foregroundStyle(Palette.green)
                    }
                    .padding(.vertical, 20)
                }

                Color.clear.frame(height: 90)
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .readableWidth()
            }
            .scrollContentBackground(.hidden)
        }
        .onAppear {
            guard !didInit else { return }
            didInit = true
            // حسب آخر صلاة أذّنت
            let last = PrayerSchedule.adhans(around: Date(), at: model.place.coords, settings: model.settings)
                .last { $0.1 <= Date() }?.0 ?? .dhuhr
            isFajr = last == .fajr
            fajrMaghrib = last == .fajr || last == .maghrib
        }
    }

    private func set(fajrMaghrib v: Bool) {
        withAnimation {
            fajrMaghrib = v
            remaining = [:]
        }
    }

    private func chip(_ t: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(t)
                .font(.app(12, .heavy))
                .foregroundStyle(on ? .white : Palette.green)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Capsule().fill(on ? Palette.green : Palette.card))
                .overlay(Capsule().stroke(on ? .clear : Palette.line, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func card(_ d: Dhikr) -> some View {
        let total = d.times(fajrMaghrib: fajrMaghrib)
        let l = left(d)
        let finished = l == 0
        return Button {
            guard l > 0 else { return }
            withAnimation(.easeOut(duration: 0.15)) { remaining[d.id] = l - 1 }
            if l - 1 == 0 { Haptics.done() } else { Haptics.tap() }
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                if let note = d.note {
                    Text(AppLang.english ? (d.enNote ?? note) : note)
                        .font(.app(11, .heavy))
                        .foregroundStyle(Palette.gold)
                }
                Text(d.text)
                    .font(d.isQuran ? .quran(20) : .amiri(21, bold: false))
                    .lineSpacing(d.isQuran ? 10 : 6)
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                if AppLang.english, let en = d.en {
                    Text(en)
                        .font(.app(14))
                        .foregroundStyle(Palette.sub)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                HStack {
                    if total > 1 {
                        GeometryReader { g in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Palette.green.opacity(0.07))
                                Capsule().fill(Palette.goldGradient)
                                    .frame(width: g.size.width * Double(total - l) / Double(total))
                            }
                        }
                        .frame(height: 5)
                    } else {
                        Spacer()
                    }
                    Spacer(minLength: 12)
                    HStack(spacing: 4) {
                        if finished {
                            Image(systemName: "checkmark")
                        } else {
                            Text(Fmt.number(l))
                        }
                        if total > 1 && !finished {
                            Text("\(L("من","of")) \(Fmt.number(total))").opacity(0.7)
                        }
                    }
                    .font(.app(13, .heavy))
                    .foregroundStyle(finished ? .white : Palette.green)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(finished ? Palette.green : Palette.green.opacity(0.07)))
                }
            }
            .padding(16)
            .card(radius: 20)
            .opacity(finished ? 0.5 : 1)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - المسبحة

final class TasbihStore: ObservableObject {
    static let shared = TasbihStore()

    static let phrases = [
        "سبحان الله", "الحمد لله", "الله أكبر", "لا إله إلا الله", "أستغفر الله",
        "سبحان الله وبحمده", "سبحان الله العظيم", "لا حول ولا قوة إلا بالله",
        "اللهم صلّ وسلّم على نبينا محمد",
    ]
    static let targets = [33, 99, 100, 1000, 0]   // ٠ = بدون حد

    /// الوضع: -1 = تسبيح بعد الصلاة (٣٣ × ٣)، غيره = رقم الذكر
    @Published var phrase: Int { didSet { save() } }
    @Published var target: Int { didSet { save() } }
    @Published var count: Int { didSet { save() } }
    @Published var rounds: Int { didSet { save() } }
    @Published var step: Int { didSet { save() } }      // في وضع بعد الصلاة: ٠ سبحان الله، ١ الحمد لله، ٢ الله أكبر، ٣ خلص
    @Published private(set) var today: Int = 0
    @Published private(set) var allTime: Int = 0
    private var todayKey: String

    init() {
        let d = UserDefaults.standard
        phrase = d.object(forKey: "tasbih.phrase") as? Int ?? -1
        target = d.object(forKey: "tasbih.target") as? Int ?? 33
        count = d.integer(forKey: "tasbih.count")
        rounds = d.integer(forKey: "tasbih.rounds")
        step = d.integer(forKey: "tasbih.step")
        allTime = d.integer(forKey: "tasbih.all")
        todayKey = Self.key(Date())
        today = d.string(forKey: "tasbih.todayKey") == todayKey ? d.integer(forKey: "tasbih.today") : 0
    }

    private static func key(_ d: Date) -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: d)
        return "\(c.year ?? 0)-\(c.month ?? 0)-\(c.day ?? 0)"
    }

    var isSequence: Bool { phrase < 0 }
    var sequenceDone: Bool { isSequence && step >= 4 }

    var currentText: String {
        if isSequence {
            return ["سبحان الله", "الحمد لله", "الله أكبر", "لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء قدير"][min(step, 3)]
        }
        return Self.phrases[min(max(0, phrase), Self.phrases.count - 1)]
    }

    var currentTarget: Int { isSequence ? (step >= 3 ? 1 : 33) : target }

    var progress: Double {
        let t = currentTarget
        guard t > 0 else { return 0 }
        return min(1, Double(count) / Double(t))
    }

    func tap() {
        let k = Self.key(Date())
        if k != todayKey { todayKey = k; today = 0 }
        today += 1
        allTime += 1

        if isSequence {
            if step >= 4 { return }
            count += 1
            if count >= currentTarget {
                Haptics.done()
                step += 1
                count = 0
            } else {
                Haptics.tap()
            }
            return
        }

        count += 1
        if target > 0 && count >= target {
            Haptics.done()
            rounds += 1
            count = 0
        } else {
            Haptics.tap()
        }
    }

    func reset() {
        count = 0
        rounds = 0
        step = 0
    }

    func select(_ p: Int) {
        phrase = p
        reset()
    }

    private func save() {
        let d = UserDefaults.standard
        d.set(phrase, forKey: "tasbih.phrase")
        d.set(target, forKey: "tasbih.target")
        d.set(count, forKey: "tasbih.count")
        d.set(rounds, forKey: "tasbih.rounds")
        d.set(step, forKey: "tasbih.step")
        d.set(today, forKey: "tasbih.today")
        d.set(todayKey, forKey: "tasbih.todayKey")
        d.set(allTime, forKey: "tasbih.all")
    }
}

struct TasbihView: View {
    @ObservedObject private var store = TasbihStore.shared
    @State private var confirmReset = false
    @State private var pulse = false

    var body: some View {
        ZStack {
            AppBackground().ignoresSafeArea()
            ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                phrasePicker
                    .padding(.top, 14)

                if !store.isSequence {
                    targetPicker
                }

                bead
                    .padding(.top, 6)

                HStack(spacing: 12) {
                    stat(L("اليوم","Today"), store.today)
                    stat(L("المجموع","Total"), store.allTime)
                    if !store.isSequence && store.target > 0 {
                        stat(L("الدورات","Rounds"), store.rounds)
                    }
                }
                .padding(.horizontal, 16)

                Button {
                    confirmReset = true
                } label: {
                    Label(L("صفّر","Reset"), systemImage: "arrow.counterclockwise")
                }
                .font(.app(13, .heavy))
                .foregroundStyle(Palette.green)
                .buttonStyle(.plain)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Capsule().fill(Palette.card))
                .overlay(Capsule().stroke(Palette.line, lineWidth: 1))

                Color.clear.frame(height: 90)
            }
            .readableWidth()
            }
            .scrollContentBackground(.hidden)
        }
        .confirmationDialog(L("تبي تصفر العداد؟","Reset the counter?"), isPresented: $confirmReset, titleVisibility: .visible) {
            Button(L("صفّر","Reset"), role: .destructive) { withAnimation { store.reset() } }
            Button(L("إلغاء","Cancel"), role: .cancel) {}
        }
    }

    private var phrasePicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                pill(L("بعد الصلاة ٣٣×٣","After prayer 33×3"), on: store.isSequence) { store.select(-1) }
                ForEach(TasbihStore.phrases.indices, id: \.self) { i in
                    pill(TasbihStore.phrases[i], on: store.phrase == i) { store.select(i) }
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private var targetPicker: some View {
        HStack(spacing: 8) {
            Text(L("العدد","Count"))
                .font(.app(12, .heavy))
                .foregroundStyle(Palette.sub)
            ForEach(TasbihStore.targets, id: \.self) { t in
                pill(t == 0 ? L("بدون حد","No limit") : Fmt.number(t), on: store.target == t) {
                    store.target = t
                    store.count = 0
                    store.rounds = 0
                }
            }
        }
        .padding(.horizontal, 16)
    }

    private func pill(_ t: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(t)
                .font(.app(12, .heavy))
                .foregroundStyle(on ? .white : Palette.green)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Capsule().fill(on ? Palette.green : Palette.card))
                .overlay(Capsule().stroke(on ? .clear : Palette.line, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private var bead: some View {
        Button {
            store.tap()
            withAnimation(.spring(response: 0.18, dampingFraction: 0.5)) { pulse = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) { pulse = false }
            }
        } label: {
            ZStack {
                // حبات المسبحة حول الدائرة
                ForEach(0..<33, id: \.self) { i in
                    let lit = Double(i) < store.progress * 33 - 0.0001
                    Circle()
                        .fill(lit ? AnyShapeStyle(Palette.goldGradient) : AnyShapeStyle(Palette.line))
                        .frame(width: 13, height: 13)
                        .offset(y: -142)
                        .rotationEffect(.degrees(Double(i) * 360 / 33))
                }

                Circle()
                    .fill(Palette.heroGradient)
                    .overlay(StarPattern(tile: 40, opacity: 0.16).clipShape(Circle()))
                    .overlay(Circle().stroke(Palette.gold.opacity(0.6), lineWidth: 2).padding(8))
                    .frame(width: 250, height: 250)
                    .shadow(color: Palette.green.opacity(0.35), radius: 24, y: 14)
                    .scaleEffect(pulse ? 0.96 : 1)

                VStack(spacing: 6) {
                    if store.sequenceDone {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 40))
                            .foregroundStyle(Palette.goldLight)
                        Text(L("تقبّل الله","Allah accept it"))
                            .font(.amiri(28))
                            .foregroundStyle(Palette.cream)
                    } else {
                        Text(store.currentText)
                            .font(.amiri(store.currentText.count > 20 ? 15 : 24))
                            .foregroundStyle(Palette.goldLight)
                            .multilineTextAlignment(.center)
                            .lineLimit(3)
                            .minimumScaleFactor(0.7)
                            .padding(.horizontal, 36)
                        Text(Fmt.number(store.count))
                            .font(.app(64, .heavy))
                            .foregroundStyle(Palette.cream)
                            .contentTransition(.numericText())
                        if store.currentTarget > 0 {
                            Text("\(L("من","of")) \(Fmt.number(store.currentTarget))")
                                .font(.app(13, .bold))
                                .foregroundStyle(Palette.mint)
                        }
                    }
                }
                .frame(width: 250)
            }
            .frame(width: 310, height: 310)
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .disabled(store.sequenceDone)
        .overlay(alignment: .bottom) {
            if store.sequenceDone {
                Button(L("من جديد","Restart")) { withAnimation { store.reset() } }
                    .font(.app(13, .heavy))
                    .foregroundStyle(Palette.green2)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Palette.goldLight))
                    .offset(y: -40)
            }
        }
        .environment(\.layoutDirection, .leftToRight)
    }

    private func stat(_ k: String, _ v: Int) -> some View {
        VStack(spacing: 2) {
            Text(k)
                .font(.app(11, .bold))
                .foregroundStyle(Palette.sub)
            Text(Fmt.number(v))
                .font(.app(18, .heavy))
                .foregroundStyle(Palette.green)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .card(radius: 16)
    }
}
