// صلاتي — © 0xF8D · Voidenns
//
// حساب مواقيت الصلاة بدون نت (طريقة أم القرى):
// الفجر ١٨٫٥ درجة، العشاء بعد المغرب بـ ٩٠ دقيقة (١٢٠ في رمضان)، العصر على المذهب الجمهور.
// مشترك بين التطبيق والويدجت.

import Foundation

/// لغة الواجهة الحالية (تُحدَّث عند تحميل/تغيير الإعدادات). القرآن والأذكار يبقون عربي دائماً.
enum AppLang {
    static var english = false
}

/// يختار النص حسب لغة الواجهة.
func L(_ ar: String, _ en: String) -> String { AppLang.english ? en : ar }

/// طريقة حساب المواقيت (زوايا الفجر والعشاء).
struct CalcMethod: Identifiable, Equatable {
    let id: Int
    let arName: String
    let enName: String
    let fajrAngle: Double
    let ishaAngle: Double?     // nil = العشاء بعد المغرب بدقائق ثابتة (أم القرى)
    var name: String { L(arName, enName) }

    static let all: [CalcMethod] = [
        CalcMethod(id: 0, arName: "أم القرى", enName: "Umm al-Qura", fajrAngle: 18.5, ishaAngle: nil),
        CalcMethod(id: 1, arName: "رابطة العالم الإسلامي", enName: "Muslim World League", fajrAngle: 18, ishaAngle: 17),
        CalcMethod(id: 2, arName: "الهيئة المصرية", enName: "Egyptian Authority", fajrAngle: 19.5, ishaAngle: 17.5),
        CalcMethod(id: 3, arName: "أمريكا الشمالية (ISNA)", enName: "North America (ISNA)", fajrAngle: 15, ishaAngle: 15),
    ]
    static func by(_ id: Int) -> CalcMethod { all.first { $0.id == id } ?? all[0] }
}

/// الطريقة الحالية (تُحدَّث من الإعدادات). أم القرى افتراضياً.
enum CalcConfig {
    static var method = CalcMethod.all[0]
}

enum Prayer: Int, CaseIterable, Codable, Identifiable {
    case fajr, sunrise, dhuhr, asr, maghrib, isha

    var id: Int { rawValue }

    var name: String {
        switch self {
        case .fajr: return L("الفجر", "Fajr")
        case .sunrise: return L("الشروق", "Sunrise")
        case .dhuhr: return L("الظهر", "Dhuhr")
        case .asr: return L("العصر", "Asr")
        case .maghrib: return L("المغرب", "Maghrib")
        case .isha: return L("العشاء", "Isha")
        }
    }

    /// يوم الجمعة الظهر يصير «الجمعة»
    func name(on date: Date) -> String {
        if self == .dhuhr, Calendar.current.component(.weekday, from: date) == 6 { return L("الجمعة", "Jumu'ah") }
        return name
    }

    var symbol: String {
        switch self {
        case .fajr: return "moon.haze.fill"
        case .sunrise: return "sunrise.fill"
        case .dhuhr: return "sun.max.fill"
        case .asr: return "sun.min.fill"
        case .maghrib: return "sunset.fill"
        case .isha: return "moon.stars.fill"
        }
    }

    /// الشروق مو صلاة (ما له أذان ولا إقامة)
    var isPrayer: Bool { self != .sunrise }

    static var prayers: [Prayer] { allCases.filter(\.isPrayer) }

    var defaultIqama: Int {
        switch self {
        case .fajr: return 25
        case .maghrib: return 10
        case .sunrise: return 0
        default: return 20
        }
    }
}

struct Coordinates: Codable, Equatable {
    var latitude: Double
    var longitude: Double

    static let mecca = Coordinates(latitude: 21.4225, longitude: 39.8262)
    static let riyadh = Coordinates(latitude: 24.7136, longitude: 46.6753)
}

/// مواقيت يوم واحد
struct DayTimes: Equatable {
    let day: Date           // بداية اليوم (محلي)
    let times: [Date]       // بترتيب Prayer.allCases

    func time(_ p: Prayer) -> Date { times[p.rawValue] }
}

enum PrayerCalculator {
    private static let d2r = Double.pi / 180

    private static func julian(_ y: Int, _ m: Int, _ d: Int) -> Double {
        var y = y, m = m
        if m <= 2 { y -= 1; m += 12 }
        let a = Double(y / 100)
        let b = 2 - a + floor(a / 4)
        return floor(365.25 * Double(y + 4716)) + floor(30.6001 * Double(m + 1)) + Double(d) + b - 1524.5
    }

    /// الميل الشمسي ومعادلة الزمن (بالساعات)
    private static func sun(_ jd: Double) -> (decl: Double, eqt: Double) {
        let d = jd - 2451545.0
        let g = fmod(357.529 + 0.98560028 * d, 360)
        let q = fmod(280.459 + 0.98564736 * d, 360)
        let l = fmod(q + 1.915 * sin(g * d2r) + 0.020 * sin(2 * g * d2r), 360)
        let e = 23.439 - 0.00000036 * d
        var ra = atan2(cos(e * d2r) * sin(l * d2r), cos(l * d2r)) / d2r / 15
        ra = fmod(ra + 24, 24)
        var eqt = q / 15 - ra
        eqt = fmod(fmod(eqt + 12, 24) + 24, 24) - 12
        let decl = asin(sin(e * d2r) * sin(l * d2r)) / d2r
        return (decl, eqt)
    }

    static func isRamadan(_ date: Date) -> Bool {
        Calendar(identifier: .islamicUmmAlQura).component(.month, from: date) == 9
    }

    /// مواقيت اليوم اللي فيه `date` حسب المنطقة الزمنية للجهاز
    static func times(for date: Date, at c: Coordinates, timeZone: TimeZone = .current) -> DayTimes {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = timeZone
        let start = cal.startOfDay(for: date)
        let comps = cal.dateComponents([.year, .month, .day], from: start)
        let y = comps.year ?? 2026, m = comps.month ?? 1, d = comps.day ?? 1
        let jd = julian(y, m, d) - c.longitude / 360
        let lat = c.latitude

        func noon(_ t: Double) -> Double { 12 - sun(jd + t / 24).eqt }

        func angleTime(_ angle: Double, _ t: Double, before: Bool) -> Double {
            let decl = sun(jd + t / 24).decl
            let n = noon(t)
            let cosH = (-sin(angle * d2r) - sin(decl * d2r) * sin(lat * d2r)) / (cos(decl * d2r) * cos(lat * d2r))
            let h = acos(max(-1, min(1, cosH))) / d2r / 15
            return before ? n - h : n + h
        }

        func asrTime(_ t: Double) -> Double {
            let decl = sun(jd + t / 24).decl
            let a = -atan(1 / (1 + tan(abs(lat - decl) * d2r))) / d2r
            return angleTime(a, t, before: false)
        }

        let method = CalcConfig.method
        var fajr = 5.0, rise = 6.0, dhuhr = 12.0, asr = 13.0, maghrib = 18.0, ishaH = 19.0
        for _ in 0..<2 {
            fajr = angleTime(method.fajrAngle, fajr, before: true)
            rise = angleTime(0.833, rise, before: true)
            dhuhr = noon(dhuhr)
            asr = asrTime(asr)
            maghrib = angleTime(0.833, maghrib, before: false)
            if let ia = method.ishaAngle { ishaH = angleTime(ia, ishaH, before: false) }
        }

        // من توقيت الطول المحلي إلى UTC (ساعات من منتصف ليل UTC لنفس التاريخ)
        let shift = -c.longitude / 15
        var utcMidnight = DateComponents()
        utcMidnight.year = y; utcMidnight.month = m; utcMidnight.day = d
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(identifier: "UTC")!
        let base = utc.date(from: utcMidnight) ?? start

        func at(_ hours: Double) -> Date {
            // تقريب لأقرب دقيقة
            let mins = ((hours + shift) * 60).rounded()
            return base.addingTimeInterval(mins * 60)
        }

        let mag = at(maghrib)
        let isha = method.ishaAngle == nil
            ? mag.addingTimeInterval((isRamadan(start) ? 120 : 90) * 60)
            : at(ishaH)
        return DayTimes(day: start, times: [at(fajr), at(rise), at(dhuhr), at(asr), mag, isha])
    }

    /// اتجاه القبلة بالدرجات من الشمال الحقيقي
    static func qibla(from c: Coordinates) -> Double {
        let k = Coordinates.mecca
        let phi1 = c.latitude * d2r, phi2 = k.latitude * d2r
        let dl = (k.longitude - c.longitude) * d2r
        let y = sin(dl)
        let x = cos(phi1) * tan(phi2) - sin(phi1) * cos(dl)
        let b = atan2(y, x) / d2r
        return fmod(b + 360, 360)
    }

    /// المسافة لمكة بالكيلو
    static func distanceToMecca(from c: Coordinates) -> Double {
        let k = Coordinates.mecca
        let r = 6371.0
        let dphi = (k.latitude - c.latitude) * d2r
        let dl = (k.longitude - c.longitude) * d2r
        let a = sin(dphi / 2) * sin(dphi / 2) + cos(c.latitude * d2r) * cos(k.latitude * d2r) * sin(dl / 2) * sin(dl / 2)
        return 2 * r * atan2(sqrt(a), sqrt(1 - a))
    }
}

// MARK: - الحالة الحالية: وش الصلاة الجاية، وهل نحن بين الأذان والإقامة

struct PrayerMoment: Equatable {
    enum Phase: Equatable {
        case beforeAdhan     // ننتظر الأذان
        case iqama           // أذّن، ننتظر الإقامة
    }

    let prayer: Prayer
    let adhan: Date
    let iqama: Date
    let phase: Phase
    /// بداية الفترة (للشريط): آخر صلاة قبلها، أو الأذان لو في فترة الإقامة
    let periodStart: Date

    var target: Date { phase == .iqama ? iqama : adhan }

    func progress(at now: Date) -> Double {
        let total = target.timeIntervalSince(periodStart)
        guard total > 0 else { return 1 }
        return min(1, max(0, now.timeIntervalSince(periodStart) / total))
    }
}

enum PrayerSchedule {
    /// الأذانات (بدون الشروق) من أمس لبكرة، مرتبة
    static func adhans(around now: Date, at c: Coordinates, settings: PrayerSettings) -> [(Prayer, Date)] {
        let cal = Calendar.current
        var out: [(Prayer, Date)] = []
        for off in -1...1 {
            guard let d = cal.date(byAdding: .day, value: off, to: now) else { continue }
            let t = PrayerCalculator.times(for: d, at: c)
            for p in Prayer.prayers { out.append((p, settings.adjusted(t.time(p), for: p))) }
        }
        return out.sorted { $0.1 < $1.1 }
    }

    static func moment(at now: Date, coords c: Coordinates, settings: PrayerSettings) -> PrayerMoment {
        let list = adhans(around: now, at: c, settings: settings)
        // هل نحن بين أذان وإقامته؟
        if let last = list.last(where: { $0.1 <= now }) {
            let iq = last.1.addingTimeInterval(Double(settings.iqama(for: last.0)) * 60)
            if now < iq {
                return PrayerMoment(prayer: last.0, adhan: last.1, iqama: iq, phase: .iqama, periodStart: last.1)
            }
        }
        let idx = list.firstIndex(where: { $0.1 > now }) ?? (list.count - 1)
        let next = list[idx]
        let prev = idx > 0 ? list[idx - 1].1 : next.1.addingTimeInterval(-6 * 3600)
        let iq = next.1.addingTimeInterval(Double(settings.iqama(for: next.0)) * 60)
        return PrayerMoment(prayer: next.0, adhan: next.1, iqama: iq, phase: .beforeAdhan, periodStart: prev)
    }

    /// كل لحظات التغيير خلال المدة (للويدجت والتحديث)
    static func changePoints(from now: Date, hours: Double, coords: Coordinates, settings: PrayerSettings) -> [Date] {
        let end = now.addingTimeInterval(hours * 3600)
        var pts: [Date] = []
        for (p, a) in adhans(around: now, at: coords, settings: settings) + adhans(around: end, at: coords, settings: settings) {
            let iq = a.addingTimeInterval(Double(settings.iqama(for: p)) * 60)
            for d in [a.addingTimeInterval(-30 * 60), a, iq] where d > now && d < end { pts.append(d) }
        }
        let cal = Calendar.current
        if let mid = cal.date(byAdding: .day, value: 1, to: cal.startOfDay(for: now)), mid < end { pts.append(mid) }
        return Array(Set(pts)).sorted()
    }
}

// MARK: - الإعدادات المشتركة (App Group)

struct PrayerSettings: Codable, Equatable {
    var iqamaMinutes: [Int: Int] = [:]
    var adjustMinutes: [Int: Int] = [:]   // تعديل يدوي على الأذان (+/- دقايق)
    var adhanEnabled: [Int: Bool] = [:]
    var preReminderEnabled: Bool? = nil   // تنبيه قبل الأذان (افتراضي: مفعّل)
    var preReminderMinutes: Int? = nil    // كم دقيقة قبل الأذان (افتراضي: ٥)
    var appearance: Int? = nil            // المظهر: 0 نظام، 1 فاتح، 2 داكن
    var english: Bool? = nil              // لغة الواجهة إنقليزي
    var method: Int? = nil                // طريقة الحساب (CalcMethod.id)، افتراضي أم القرى

    func iqama(for p: Prayer) -> Int { iqamaMinutes[p.rawValue] ?? p.defaultIqama }
    func adjust(for p: Prayer) -> Int { adjustMinutes[p.rawValue] ?? 0 }
    func adhanOn(_ p: Prayer) -> Bool { adhanEnabled[p.rawValue] ?? true }
    var preReminderOn: Bool { preReminderEnabled ?? true }
    var preMinutes: Int { max(1, min(preReminderMinutes ?? 5, 30)) }

    func adjusted(_ d: Date, for p: Prayer) -> Date {
        d.addingTimeInterval(Double(adjust(for: p)) * 60)
    }
}

struct SavedPlace: Codable, Equatable {
    var name: String
    var coords: Coordinates
    var automatic: Bool

    static let fallback = SavedPlace(name: "الرياض", coords: .riyadh, automatic: true)
}

enum SharedStore {
    static let groupID = "group.com.f8d.salati"
    static let widgetKind = "SalatiTimes"

    static var defaults: UserDefaults {
        UserDefaults(suiteName: groupID) ?? .standard
    }

    private static func load<T: Decodable>(_ key: String) -> T? {
        let d = defaults.data(forKey: key) ?? UserDefaults.standard.data(forKey: key)
        guard let d else { return nil }
        return try? JSONDecoder().decode(T.self, from: d)
    }

    private static func save<T: Encodable>(_ v: T, _ key: String) {
        guard let d = try? JSONEncoder().encode(v) else { return }
        defaults.set(d, forKey: key)
        UserDefaults.standard.set(d, forKey: key)
    }

    static var place: SavedPlace? {
        get { load("place") }
        set { if let newValue { save(newValue, "place") } }
    }

    static var settings: PrayerSettings {
        get { load("settings") ?? PrayerSettings() }
        set { save(newValue, "settings") }
    }
}

// MARK: - تنسيق

enum Fmt {
    static let arabic = Locale(identifier: "ar")

    private static let timeF: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "h:mm"
        return f
    }()

    private static let hijriF: DateFormatter = {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .islamicUmmAlQura)
        f.locale = arabic
        f.dateFormat = "d MMMM y"
        return f
    }()

    private static let gregF: DateFormatter = {
        let f = DateFormatter()
        f.locale = arabic
        f.dateFormat = "EEEE d MMMM"
        return f
    }()

    /// أرقام عربية (٠١٢٣) مهما كانت إعدادات الجهاز
    static func indic(_ s: String) -> String {
        String(s.map { ch -> Character in
            if let v = ch.wholeNumberValue, ch.isASCII { return Character(Unicode.Scalar(UInt32(0x0660 + v))!) }
            return ch
        })
    }

    /// ٥:٠٧ (بدون ص/م)
    static func time(_ d: Date) -> String {
        AppLang.english ? timeF.string(from: d) : indic(timeF.string(from: d))
    }

    static func ampm(_ d: Date) -> String {
        let am = Calendar.current.component(.hour, from: d) < 12
        return AppLang.english ? (am ? "AM" : "PM") : (am ? "ص" : "م")
    }

    static func number(_ n: Int) -> String {
        AppLang.english ? String(n) : indic(String(n))
    }

    private static func dated(_ d: Date, calendar: Calendar.Identifier?, format: String) -> String {
        let f = DateFormatter()
        if let calendar { f.calendar = Calendar(identifier: calendar) }
        f.locale = Locale(identifier: "en")
        f.dateFormat = format
        return f.string(from: d)
    }

    static func hijri(_ d: Date) -> String {
        AppLang.english ? dated(d, calendar: .islamicUmmAlQura, format: "d MMMM yyyy") + " AH"
                        : indic(hijriF.string(from: d))
    }

    static func gregorian(_ d: Date) -> String {
        AppLang.english ? dated(d, calendar: nil, format: "EEEE d MMMM")
                        : indic(gregF.string(from: d))
    }

    /// «٢٨ د» أو «١ س ١٢ د»
    static func remaining(_ seconds: TimeInterval) -> String {
        let total = max(0, Int(ceil(seconds / 60)))
        let h = total / 60, m = total % 60
        let H = L("س", "h"), M = L("د", "min")
        if h == 0 { return "\(number(m)) \(M)" }
        if m == 0 { return "\(number(h)) \(H)" }
        return "\(number(h)) \(H) \(number(m)) \(M)"
    }

    /// 28:31 أو 1:05:09 (أرقام إنجليزية للعداد الكبير)
    static func clock(_ seconds: TimeInterval) -> String {
        let s = max(0, Int(seconds.rounded(.up)))
        let h = s / 3600, m = (s % 3600) / 60, sec = s % 60
        if h > 0 { return String(format: "%d:%02d:%02d", h, m, sec) }
        return String(format: "%02d:%02d", m, sec)
    }
}
