// صلاتي — © 0xF8D · Voidenns
//
// نص القرآن الكريم (الرسم العثماني) من مشروع تنزيل tanzil.net، داخل التطبيق كامل بدون نت.
// الصفحات حسب مصحف المدينة (٦٠٤ صفحة).

import Foundation

struct Surah: Identifiable, Hashable {
    let number: Int
    let name: String
    let ayahCount: Int
    let start: Int          // رقم أول آية في المصحف كامل (من صفر)
    let meccan: Bool

    var id: Int { number }
    var kind: String { meccan ? L("مكية", "Meccan") : L("مدنية", "Medinan") }

    /// الاسم المعروض حسب اللغة (إنقليزي = تحويل صوتي).
    var displayName: String {
        guard AppLang.english, number >= 1, number <= Surah.englishNames.count else { return name }
        return Surah.englishNames[number - 1]
    }

    static let englishNames: [String] = [
        "Al-Fatihah","Al-Baqarah","Aal-E-Imran","An-Nisa","Al-Ma'idah","Al-An'am","Al-A'raf","Al-Anfal",
        "At-Tawbah","Yunus","Hud","Yusuf","Ar-Ra'd","Ibrahim","Al-Hijr","An-Nahl","Al-Isra","Al-Kahf",
        "Maryam","Ta-Ha","Al-Anbiya","Al-Hajj","Al-Mu'minun","An-Nur","Al-Furqan","Ash-Shu'ara","An-Naml",
        "Al-Qasas","Al-Ankabut","Ar-Rum","Luqman","As-Sajdah","Al-Ahzab","Saba","Fatir","Ya-Sin","As-Saffat",
        "Sad","Az-Zumar","Ghafir","Fussilat","Ash-Shura","Az-Zukhruf","Ad-Dukhan","Al-Jathiyah","Al-Ahqaf",
        "Muhammad","Al-Fath","Al-Hujurat","Qaf","Adh-Dhariyat","At-Tur","An-Najm","Al-Qamar","Ar-Rahman",
        "Al-Waqi'ah","Al-Hadid","Al-Mujadila","Al-Hashr","Al-Mumtahanah","As-Saff","Al-Jumu'ah","Al-Munafiqun",
        "At-Taghabun","At-Talaq","At-Tahrim","Al-Mulk","Al-Qalam","Al-Haqqah","Al-Ma'arij","Nuh","Al-Jinn",
        "Al-Muzzammil","Al-Muddaththir","Al-Qiyamah","Al-Insan","Al-Mursalat","An-Naba","An-Nazi'at","Abasa",
        "At-Takwir","Al-Infitar","Al-Mutaffifin","Al-Inshiqaq","Al-Buruj","At-Tariq","Al-A'la","Al-Ghashiyah",
        "Al-Fajr","Al-Balad","Ash-Shams","Al-Layl","Ad-Duha","Ash-Sharh","At-Tin","Al-Alaq","Al-Qadr",
        "Al-Bayyinah","Az-Zalzalah","Al-Adiyat","Al-Qari'ah","At-Takathur","Al-Asr","Al-Humazah","Al-Fil",
        "Quraysh","Al-Ma'un","Al-Kawthar","Al-Kafirun","An-Nasr","Al-Masad","Al-Ikhlas","Al-Falaq","An-Nas",
    ]
}

struct AyahRef: Codable, Hashable, Comparable, Identifiable {
    let surah: Int
    let ayah: Int

    var id: String { "\(surah)|\(ayah)" }

    static func < (a: AyahRef, b: AyahRef) -> Bool {
        a.surah != b.surah ? a.surah < b.surah : a.ayah < b.ayah
    }
}

struct Ayah: Identifiable, Hashable {
    let ref: AyahRef
    let text: String
    var id: AyahRef { ref }
}

final class Quran {
    static let shared = Quran()

    static let basmala = "بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ"
    private static let basmalaKey = normalize(basmala)

    private(set) var surahs: [Surah] = []
    private(set) var juzStarts: [AyahRef] = []
    private(set) var pageStarts: [AyahRef] = []
    private var quarterStarts: [AyahRef] = []
    private var texts: [[String]] = []     // [سورة-1][آية-1]

    var pageCount: Int { pageStarts.count }

    private struct Meta: Decodable {
        let suras: [[Meta.Value]]
        let juzs: [[Int]]
        let pages: [[Int]]
        let quarters: [[Int]]

        enum Value: Decodable {
            case int(Int), str(String)
            init(from d: Decoder) throws {
                let c = try d.singleValueContainer()
                if let i = try? c.decode(Int.self) { self = .int(i) } else { self = .str(try c.decode(String.self)) }
            }
            var int: Int { if case .int(let i) = self { return i }; return 0 }
            var str: String { if case .str(let s) = self { return s }; return "" }
        }
    }

    private init() {
        load()
    }

    private func load() {
        if let url = Bundle.main.url(forResource: "quran-meta", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let m = try? JSONDecoder().decode(Meta.self, from: data) {
            surahs = m.suras.enumerated().map { i, v in
                Surah(number: i + 1, name: v[2].str, ayahCount: v[0].int, start: v[1].int, meccan: v[3].int == 1)
            }
            juzStarts = m.juzs.map { AyahRef(surah: $0[0], ayah: $0[1]) }
            pageStarts = m.pages.map { AyahRef(surah: $0[0], ayah: $0[1]) }
            quarterStarts = m.quarters.map { AyahRef(surah: $0[0], ayah: $0[1]) }
        }

        texts = surahs.map { Array(repeating: "", count: $0.ayahCount) }
        guard let url = Bundle.main.url(forResource: "quran-uthmani", withExtension: "txt"),
              let raw = try? String(contentsOf: url, encoding: .utf8) else { return }
        for line in raw.split(separator: "\n", omittingEmptySubsequences: true) {
            guard let first = line.first, first.isNumber else { continue }
            let parts = line.split(separator: "|", maxSplits: 2, omittingEmptySubsequences: false)
            guard parts.count == 3, let s = Int(parts[0]), let a = Int(parts[1]),
                  s >= 1, s <= texts.count, a >= 1, a <= texts[s - 1].count else { continue }
            texts[s - 1][a - 1] = String(parts[2]).trimmingCharacters(in: .whitespacesAndNewlines)
        }
    }

    func surah(_ n: Int) -> Surah? {
        n >= 1 && n <= surahs.count ? surahs[n - 1] : nil
    }

    /// نص الآية للعرض. البسملة في أول السور تنعرض فوق كعنوان، فنشيلها من الآية الأولى.
    func text(_ r: AyahRef) -> String {
        guard r.surah >= 1, r.surah <= texts.count, r.ayah >= 1, r.ayah <= texts[r.surah - 1].count else { return "" }
        let t = texts[r.surah - 1][r.ayah - 1]
        if r.ayah == 1, r.surah != 1, r.surah != 9 {
            let words = t.split(separator: " ", omittingEmptySubsequences: true)
            if words.count > 4, Self.normalize(words[0..<4].joined(separator: " ")) == Self.basmalaKey {
                return words[4...].joined(separator: " ")
            }
        }
        return t
    }

    func next(_ r: AyahRef) -> AyahRef? {
        guard let s = surah(r.surah) else { return nil }
        if r.ayah < s.ayahCount { return AyahRef(surah: r.surah, ayah: r.ayah + 1) }
        return r.surah < 114 ? AyahRef(surah: r.surah + 1, ayah: 1) : nil
    }

    /// رقم الصفحة (١...٦٠٤) اللي فيها الآية
    func page(of r: AyahRef) -> Int {
        var lo = 0, hi = pageStarts.count - 1
        while lo < hi {
            let mid = (lo + hi + 1) / 2
            if pageStarts[mid] <= r { lo = mid } else { hi = mid - 1 }
        }
        return lo + 1
    }

    func juz(of r: AyahRef) -> Int {
        (juzStarts.lastIndex(where: { $0 <= r }) ?? 0) + 1
    }

    func hizbQuarter(of r: AyahRef) -> Int {
        (quarterStarts.lastIndex(where: { $0 <= r }) ?? 0) + 1
    }

    func juzStartPage(_ j: Int) -> Int {
        guard j >= 1, j <= juzStarts.count else { return 1 }
        return page(of: juzStarts[j - 1])
    }

    /// آيات الصفحة
    func ayahs(onPage p: Int) -> [Ayah] {
        guard p >= 1, p <= pageStarts.count else { return [] }
        var r: AyahRef? = pageStarts[p - 1]
        let end: AyahRef? = p < pageStarts.count ? pageStarts[p] : nil
        var out: [Ayah] = []
        while let cur = r, end == nil || cur < end! {
            out.append(Ayah(ref: cur, text: text(cur)))
            r = next(cur)
        }
        return out
    }

    /// بحث بسيط في السور (بالاسم أو الرقم)
    func searchSurahs(_ q0: String) -> [Surah] {
        let trimmed = q0.trimmingCharacters(in: .whitespaces)
        let raw = trimmed.lowercased().replacingOccurrences(of: "-", with: "")
        let q = Self.normalize(trimmed)
        guard !q.isEmpty else { return surahs }
        if let n = Int(q) { return surahs.filter { $0.number == n } }
        return surahs.filter { s in
            if Self.normalize(s.name).contains(q) { return true }
            if s.number >= 1, s.number <= Surah.englishNames.count,
               Surah.englishNames[s.number - 1].lowercased().replacingOccurrences(of: "-", with: "").contains(raw) {
                return true
            }
            return false
        }
    }

    /// بحث في نص الآيات (بدون تشكيل)
    func searchAyahs(_ q: String, limit: Int = 60) -> [Ayah] {
        let q = Self.normalize(q.trimmingCharacters(in: .whitespaces))
        guard q.count >= 3 else { return [] }
        var out: [Ayah] = []
        for (si, list) in texts.enumerated() {
            for (idx, t) in list.enumerated() where Self.normalize(t).contains(q) {
                out.append(Ayah(ref: AyahRef(surah: si + 1, ayah: idx + 1), text: t))
                if out.count >= limit { return out }
            }
        }
        return out
    }

    /// يشيل التشكيل والعلامات ويوحد الألفات عشان البحث
    static func normalize(_ s: String) -> String {
        var out = String.UnicodeScalarView()
        for u in s.unicodeScalars {
            switch u.value {
            case 0x064B...0x065F, 0x0670, 0x06D6...0x06ED, 0x0640:
                continue
            case 0x0622, 0x0623, 0x0625, 0x0671:
                out.append("\u{0627}" as Unicode.Scalar)
            case 0x0649:
                out.append("\u{064A}" as Unicode.Scalar)
            case 0x0629:
                out.append("\u{0647}" as Unicode.Scalar)
            default:
                out.append(u)
            }
        }
        return String(out)
    }
}

// MARK: - آخر قراءة والمحفوظات

final class QuranProgress: ObservableObject {
    static let shared = QuranProgress()

    struct Bookmark: Codable, Hashable, Identifiable {
        let ref: AyahRef
        let date: Date
        var id: AyahRef { ref }
    }

    @Published var lastPage: Int? {
        didSet { UserDefaults.standard.set(lastPage, forKey: "quran.lastPage") }
    }
    @Published var lastAyah: AyahRef? {
        didSet { save(lastAyah, "quran.lastAyah") }
    }
    @Published private(set) var bookmarks: [Bookmark] = [] {
        didSet { save(bookmarks, "quran.bookmarks") }
    }
    @Published var fontSize: Double {
        didSet { UserDefaults.standard.set(fontSize, forKey: "quran.fontSize") }
    }

    init() {
        let d = UserDefaults.standard
        let p = d.integer(forKey: "quran.lastPage")
        lastPage = p > 0 ? p : nil
        fontSize = d.double(forKey: "quran.fontSize") > 0 ? d.double(forKey: "quran.fontSize") : 25
        lastAyah = Self.load("quran.lastAyah")
        bookmarks = Self.load("quran.bookmarks") ?? []
    }

    func isBookmarked(_ r: AyahRef) -> Bool { bookmarks.contains { $0.ref == r } }

    func toggleBookmark(_ r: AyahRef) {
        if let i = bookmarks.firstIndex(where: { $0.ref == r }) {
            bookmarks.remove(at: i)
        } else {
            bookmarks.insert(Bookmark(ref: r, date: Date()), at: 0)
        }
    }

    func remove(_ b: Bookmark) {
        bookmarks.removeAll { $0.ref == b.ref }
    }

    private func save<T: Encodable>(_ v: T?, _ key: String) {
        if let v, let data = try? JSONEncoder().encode(v) {
            UserDefaults.standard.set(data, forKey: key)
        } else {
            UserDefaults.standard.removeObject(forKey: key)
        }
    }

    private static func load<T: Decodable>(_ key: String) -> T? {
        guard let d = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(T.self, from: d)
    }
}

// MARK: - التفسير الميسّر (داخل التطبيق، بدون نت)

final class Tafsir {
    static let shared = Tafsir()

    private var texts: [String: String] = [:]
    private var loaded = false

    private init() {}

    private func loadIfNeeded() {
        guard !loaded else { return }
        loaded = true
        guard let url = Bundle.main.url(forResource: "tafsir-muyassar", withExtension: "txt"),
              let raw = try? String(contentsOf: url, encoding: .utf8) else { return }
        for line in raw.split(separator: "\n", omittingEmptySubsequences: true) {
            guard let first = line.first, first.isNumber else { continue }
            let parts = line.split(separator: "|", maxSplits: 2, omittingEmptySubsequences: false)
            guard parts.count == 3, let s = Int(parts[0]), let a = Int(parts[1]) else { continue }
            texts["\(s)|\(a)"] = String(parts[2]).trimmingCharacters(in: .whitespacesAndNewlines)
        }
    }

    func text(_ r: AyahRef) -> String {
        loadIfNeeded()
        return texts["\(r.surah)|\(r.ayah)"] ?? ""
    }
}
