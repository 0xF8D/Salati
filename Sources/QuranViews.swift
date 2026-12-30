// صلاتي — © 0xF8D · Voidenns

import SwiftUI
import UIKit

// MARK: - الفهرس

struct QuranHomeView: View {
    @ObservedObject private var progress = QuranProgress.shared
    @State private var segment = 0
    @State private var query = ""
    @State private var searching = false
    @State private var openPage: PageTarget?

    private let quran = Quran.shared

    struct PageTarget: Identifiable {
        let page: Int
        var focus: AyahRef? = nil
        var id: Int { page }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                PageHeader(small: L("١١٤ سورة · بدون نت","114 Surahs · Offline"), title: L("القرآن الكريم","The Holy Quran"),
                           trailing: AnyView(searchButton))

                if searching {
                    searchField
                        .padding(.horizontal, 16)
                        .padding(.top, 12)
                } else {
                    continueCard
                        .padding(.horizontal, 16)
                        .padding(.top, 14)
                }

                if searching && !query.isEmpty {
                    searchResults
                        .padding(.horizontal, 16)
                        .padding(.top, 10)
                } else {
                    Segments(selection: $segment, items: [L("السور","Surahs"), L("الأجزاء","Juz"), L("المحفوظات","Saved")])
                        .padding(.horizontal, 16)
                        .padding(.top, 14)

                    LazyVStack(spacing: 0) {
                        switch segment {
                        case 0: surahList(quran.surahs)
                        case 1: juzList
                        default: bookmarkList
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }

                Color.clear.frame(height: 100)
            }
            .readableWidth()
        }
        .fullScreenCover(item: $openPage) { t in
            QuranReader(startPage: t.page, focus: t.focus)
        }
    }

    private var searchButton: some View {
        Button {
            withAnimation { searching.toggle(); if !searching { query = "" } }
        } label: {
            Pill(icon: searching ? "xmark" : "magnifyingglass", text: searching ? L("إغلاق","Close") : L("بحث","Search"))
        }
        .buttonStyle(.plain)
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Palette.sub)
            TextField(L("اسم السورة أو كلمة من آية","Surah name or a word"), text: $query)
                .font(.app(15, .bold))
                .foregroundStyle(Palette.ink)
                .autocorrectionDisabled()
        }
        .padding(14)
        .card(radius: 16)
    }

    @ViewBuilder
    private var searchResults: some View {
        let s = quran.searchSurahs(query)
        let a = quran.searchAyahs(query)
        LazyVStack(alignment: .leading, spacing: 0) {
            if !s.isEmpty {
                SectionTitle(text: L("السور","Surahs")).padding(.bottom, 4)
                surahList(s)
            }
            if !a.isEmpty {
                SectionTitle(text: "\(L("الآيات","Ayahs")) (\(Fmt.number(a.count)))")
                    .padding(.top, 14)
                    .padding(.bottom, 6)
                ForEach(a) { ay in
                    Button {
                        openPage = PageTarget(page: quran.page(of: ay.ref), focus: ay.ref)
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(ay.text)
                                .font(.quran(19))
                                .foregroundStyle(Palette.ink)
                                .multilineTextAlignment(.leading)
                                .lineLimit(3)
                            Text("سورة \(quran.surah(ay.ref.surah)?.name ?? "") · الآية \(Fmt.number(ay.ref.ayah))")
                                .font(.app(12, .bold))
                                .foregroundStyle(Palette.gold)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .card(radius: 16)
                        .padding(.bottom, 8)
                    }
                    .buttonStyle(.plain)
                }
            }
            if s.isEmpty && a.isEmpty {
                Text(query.count < 3 ? L("اكتب ٣ حروف أو أكثر للبحث في الآيات","Type 3+ letters to search ayahs") : L("ما لقينا شي","Nothing found"))
                    .font(.app(14, .bold))
                    .foregroundStyle(Palette.sub)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 30)
            }
        }
    }

    private var continueCard: some View {
        let ref = progress.lastAyah
        let page = progress.lastPage
        let surah = ref.flatMap { quran.surah($0.surah) }
            ?? page.flatMap { quran.ayahs(onPage: $0).first }.flatMap { quran.surah($0.ref.surah) }
        return GreenPanel(radius: 24) {
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(page == nil ? L("ابدأ القراءة","Start reading") : L("كمّل من حيث وقفت","Continue where you left off"))
                        .font(.app(12, .bold))
                        .foregroundStyle(Palette.mint)
                    Text("\(L("سورة","Surah")) \(surah?.displayName ?? "Al-Fatihah")")
                        .font(.amiri(26))
                        .foregroundStyle(Palette.goldLight)
                    Text(page.map { p in
                        (ref.map { "\(L("الآية","Ayah")) \(Fmt.number($0.ayah)) · " } ?? "") + "\(L("الصفحة","Page")) \(Fmt.number(p))"
                    } ?? L("الصفحة ١","Page 1"))
                        .font(.app(12, .bold))
                        .foregroundStyle(Palette.mint)
                }
                Spacer()
                Button {
                    openPage = PageTarget(page: page ?? 1, focus: ref)
                } label: {
                    HStack(spacing: 6) {
                        Text(page == nil ? L("ابدأ","Start") : L("كمّل","Continue"))
                        Image(systemName: "arrow.left")
                    }
                    .font(.app(14, .heavy))
                    .foregroundStyle(Palette.green2)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 9)
                    .background(Capsule().fill(Palette.goldLight))
                }
                .buttonStyle(.plain)
            }
            .padding(18)
        }
    }

    private func surahList(_ list: [Surah]) -> some View {
        ForEach(list) { s in
            Button {
                openPage = PageTarget(page: quran.page(of: AyahRef(surah: s.number, ayah: 1)))
            } label: {
                HStack(spacing: 12) {
                    OctagonNumber(n: s.number)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(L("سورة","Surah")) \(s.displayName)")
                            .font(.app(15, .heavy))
                            .foregroundStyle(Palette.ink)
                        Text("\(s.kind) · \(Fmt.number(s.ayahCount)) \(L("آية","ayahs")) · \(L("ص","p.")) \(Fmt.number(quran.page(of: AyahRef(surah: s.number, ayah: 1))))")
                            .font(.app(11, .bold))
                            .foregroundStyle(Palette.sub)
                    }
                    Spacer()
                    Text(s.name)
                        .font(.amiri(22))
                        .foregroundStyle(Palette.green)
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 6)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
        }
    }

    private static let juzNames = ["الأول", "الثاني", "الثالث", "الرابع", "الخامس", "السادس", "السابع", "الثامن",
                                   "التاسع", "العاشر", "الحادي عشر", "الثاني عشر", "الثالث عشر", "الرابع عشر",
                                   "الخامس عشر", "السادس عشر", "السابع عشر", "الثامن عشر", "التاسع عشر", "العشرون",
                                   "الحادي والعشرون", "الثاني والعشرون", "الثالث والعشرون", "الرابع والعشرون",
                                   "الخامس والعشرون", "السادس والعشرون", "السابع والعشرون", "الثامن والعشرون",
                                   "التاسع والعشرون", "الثلاثون"]

    static func juzName(_ j: Int) -> String {
        AppLang.english ? "Juz \(Fmt.number(j))" : (j >= 1 && j <= 30 ? "الجزء \(juzNames[j - 1])" : "الجزء \(Fmt.number(j))")
    }

    private var juzList: some View {
        ForEach(1...30, id: \.self) { j in
            let start = quran.juzStarts[safe: j - 1] ?? AyahRef(surah: 1, ayah: 1)
            Button {
                openPage = PageTarget(page: quran.juzStartPage(j))
            } label: {
                HStack(spacing: 12) {
                    OctagonNumber(n: j)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(Self.juzName(j))
                            .font(.app(15, .heavy))
                            .foregroundStyle(Palette.ink)
                        Text("يبدأ من سورة \(quran.surah(start.surah)?.name ?? "") · الآية \(Fmt.number(start.ayah))")
                            .font(.app(11, .bold))
                            .foregroundStyle(Palette.sub)
                    }
                    Spacer()
                    Text("\(L("ص","p.")) \(Fmt.number(quran.juzStartPage(j)))")
                        .font(.app(13, .heavy))
                        .foregroundStyle(Palette.gold)
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 6)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
        }
    }

    @ViewBuilder
    private var bookmarkList: some View {
        if progress.bookmarks.isEmpty {
            VStack(spacing: 10) {
                Image(systemName: "bookmark")
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundStyle(Palette.gold)
                Text(L("ما عندك محفوظات","No saved ayahs yet"))
                    .font(.app(16, .heavy))
                    .foregroundStyle(Palette.ink)
                Text(L("وأنت تقرأ، اضغط على أي آية واحفظها عشان ترجع لها.","While reading, tap any ayah and save it to return to it."))
                    .font(.app(13, .medium))
                    .foregroundStyle(Palette.sub)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 40)
        } else {
            ForEach(progress.bookmarks) { b in
                Button {
                    openPage = PageTarget(page: quran.page(of: b.ref), focus: b.ref)
                } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Image(systemName: "bookmark.fill")
                                .foregroundStyle(Palette.gold)
                            Text("سورة \(quran.surah(b.ref.surah)?.name ?? "") · الآية \(Fmt.number(b.ref.ayah))")
                                .font(.app(14, .heavy))
                                .foregroundStyle(Palette.ink)
                            Spacer()
                            Text("\(L("ص","p.")) \(Fmt.number(quran.page(of: b.ref)))")
                                .font(.app(12, .bold))
                                .foregroundStyle(Palette.sub)
                        }
                        Text(quran.text(b.ref))
                            .font(.quran(18))
                            .foregroundStyle(Palette.ink.opacity(0.85))
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                    }
                    .padding(12)
                    .card(radius: 16)
                    .padding(.bottom, 8)
                }
                .buttonStyle(.plain)
                .contextMenu {
                    Button(role: .destructive) { progress.remove(b) } label: {
                        Label(L("احذف من المحفوظات","Remove bookmark"), systemImage: "trash")
                    }
                }
            }
        }
    }
}

struct Segments: View {
    @Binding var selection: Int
    let items: [String]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(items.indices, id: \.self) { i in
                Button {
                    withAnimation(.easeOut(duration: 0.2)) { selection = i }
                } label: {
                    Text(items[i])
                        .font(.app(13, .heavy))
                        .foregroundStyle(selection == i ? Palette.green : Palette.sub)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(
                            RoundedRectangle(cornerRadius: 11, style: .continuous)
                                .fill(selection == i ? Palette.card : .clear)
                                .shadow(color: .black.opacity(selection == i ? 0.06 : 0), radius: 4, y: 2)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Palette.green.opacity(0.05)))
    }
}

extension Array {
    subscript(safe i: Int) -> Element? { indices.contains(i) ? self[i] : nil }
}

// MARK: - القراءة (صفحات المصحف)

struct QuranReader: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var progress = QuranProgress.shared
    @State private var page: Int
    @State private var focus: AyahRef?
    @State private var selected: AyahRef?
    @State private var tafsirAyah: AyahRef?
    @State private var showSettings = false

    private let quran = Quran.shared

    init(startPage: Int, focus: AyahRef? = nil) {
        _page = State(initialValue: max(1, startPage))
        _focus = State(initialValue: focus)
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            TabView(selection: $page) {
                ForEach(1...max(1, quran.pageCount), id: \.self) { p in
                    QuranPageView(page: p, focus: focus, selected: selected, fontSize: progress.fontSize) { ref in
                        selected = ref
                    }
                    .tag(p)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
        }
        .background(dynColor(0xFBF7EC, 0x0F1713).ignoresSafeArea())
        .environment(\.layoutDirection, .rightToLeft)
        .onAppear { save() }
        .onChange(of: page) { _ in
            focus = nil
            save()
        }
        .confirmationDialog(selectedTitle, isPresented: Binding(get: { selected != nil }, set: { if !$0 { selected = nil } }),
                            titleVisibility: .visible) {
            if let r = selected {
                Button(progress.isBookmarked(r) ? L("شيلها من المحفوظات","Remove bookmark") : L("احفظ الآية","Save ayah")) {
                    progress.toggleBookmark(r)
                }
                Button(L("هنا وقفت","Mark my place")) {
                    progress.lastAyah = r
                    progress.lastPage = quran.page(of: r)
                }
                Button(L("انسخ الآية","Copy ayah")) {
                    UIPasteboard.general.string = "\(quran.text(r)) ﴿\(quran.surah(r.surah)?.name ?? ""): \(Fmt.number(r.ayah))﴾"
                }
                Button(L("تفسير الآية","Tafsir")) { tafsirAyah = r }
            }
            Button(L("إلغاء","Cancel"), role: .cancel) {}
        }
        .sheet(isPresented: $showSettings) {
            ReaderSettings()
                .presentationDetents([.height(220)])
        }
        .sheet(item: $tafsirAyah) { r in
            TafsirSheet(ref: r)
                .presentationDetents([.medium, .large])
        }
    }

    private var selectedTitle: String {
        guard let r = selected else { return "" }
        return "سورة \(quran.surah(r.surah)?.name ?? "") · الآية \(Fmt.number(r.ayah))"
    }

    private func save() {
        progress.lastPage = page
        if let first = quran.ayahs(onPage: page).first?.ref {
            if progress.lastAyah.map({ quran.page(of: $0) != page }) ?? true {
                progress.lastAyah = first
            }
        }
    }

    private var topBar: some View {
        let first = quran.ayahs(onPage: page).first?.ref ?? AyahRef(surah: 1, ayah: 1)
        return HStack {
            Button {
                dismiss()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.right")
                    Text(L("الفهرس","Index"))
                }
                .font(.app(14, .heavy))
                .foregroundStyle(Palette.green)
            }
            Spacer()
            VStack(spacing: 0) {
                Text("سورة \(quran.surah(first.surah)?.name ?? "")")
                    .font(.amiri(17))
                    .foregroundStyle(Palette.green)
                Text(QuranHomeView.juzName(quran.juz(of: first)))
                    .font(.app(11, .bold))
                    .foregroundStyle(Palette.sub)
            }
            Spacer()
            Button {
                showSettings = true
            } label: {
                Image(systemName: "textformat.size")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Palette.gold)
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(Palette.card))
                    .overlay(Circle().stroke(Palette.line, lineWidth: 1))
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 6)
        .padding(.bottom, 6)
    }
}

struct ReaderSettings: View {
    @ObservedObject private var progress = QuranProgress.shared

    var body: some View {
        VStack(spacing: 16) {
            Text(L("حجم الخط","Font size"))
                .font(.app(16, .heavy))
                .foregroundStyle(Palette.ink)
            HStack(spacing: 14) {
                Text("أ").font(.amiri(16)).foregroundStyle(Palette.sub)
                Slider(value: $progress.fontSize, in: 18...38, step: 1)
                    .tint(Palette.gold)
                Text("أ").font(.amiri(28)).foregroundStyle(Palette.green)
            }
            Text("بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ")
                .font(.quran(progress.fontSize))
                .foregroundStyle(Palette.ink)
        }
        .padding(24)
        .environment(\.layoutDirection, .rightToLeft)
    }
}

struct QuranPageView: View {
    let page: Int
    let focus: AyahRef?
    var selected: AyahRef? = nil
    let fontSize: Double
    let onSelect: (AyahRef) -> Void

    private let quran = Quran.shared

    /// مقاطع الصفحة: كل سورة تبدأ في الصفحة لها عنوان
    private struct Block: Identifiable {
        let id: Int
        let surah: Int
        let startsSurah: Bool
        let ayahs: [Ayah]
    }

    private var blocks: [Block] {
        var out: [Block] = []
        var cur: [Ayah] = []
        var curSurah = 0
        var starts = false
        for a in quran.ayahs(onPage: page) {
            if a.ref.surah != curSurah {
                if !cur.isEmpty { out.append(Block(id: out.count, surah: curSurah, startsSurah: starts, ayahs: cur)) }
                cur = []
                curSurah = a.ref.surah
                starts = a.ref.ayah == 1
            }
            cur.append(a)
        }
        if !cur.isEmpty { out.append(Block(id: out.count, surah: curSurah, startsSurah: starts, ayahs: cur)) }
        return out
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    ForEach(blocks) { b in
                        if b.startsSurah {
                            SurahBanner(name: quran.surah(b.surah)?.displayName ?? "")
                            if b.surah != 1 && b.surah != 9 {
                                Text(Quran.basmala)
                                    .font(.quran(fontSize))
                                    .foregroundStyle(Palette.ink)
                            }
                        }
                        AyahFlow(ayahs: b.ayahs, fontSize: fontSize, focus: focus, selected: selected, onSelect: onSelect)
                    }
                    Spacer(minLength: 8)
                    Text(Fmt.number(page))
                        .font(.app(13, .heavy))
                        .foregroundStyle(Palette.gold)
                        .id("end")
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 20)
                .frame(maxWidth: .infinity, minHeight: 0)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Palette.paper)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Palette.gold, lineWidth: 2)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .stroke(Palette.gold.opacity(0.5), lineWidth: 1)
                        .padding(5)
                )
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .readableWidth(640)
        }
    }
}

struct SurahBanner: View {
    let name: String

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(LinearGradient(colors: [Palette.green, Color(hex: 0x155E4B), Palette.green],
                                     startPoint: .leading, endPoint: .trailing))
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Palette.gold, lineWidth: 1)
            StarPattern(tile: 30, opacity: 0.18)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            HStack {
                Image(systemName: "sparkle")
                Spacer()
                Text("سورة \(name)")
                    .font(.amiri(24))
                Spacer()
                Image(systemName: "sparkle")
            }
            .font(.system(size: 13))
            .foregroundStyle(Palette.goldLight)
            .padding(.horizontal, 16)
        }
        .frame(height: 54)
    }
}

/// الآيات متصلة مثل المصحف (نص واحد بدون فجوات)، ورقم كل آية بزخرفة ذهبية.
/// كل آية «رابط» داخلي: الضغط عليها يحدّدها مباشرة (بدون اختيار) ويبرزها بالأخضر.
struct AyahFlow: View {
    let ayahs: [Ayah]
    let fontSize: Double
    let focus: AyahRef?
    var selected: AyahRef? = nil
    let onSelect: (AyahRef) -> Void

    var body: some View {
        Text(attributed)
            .font(.quran(fontSize))
            .lineSpacing(fontSize * 0.55)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .tint(Palette.ink)
            .environment(\.openURL, OpenURLAction { url in
                guard url.scheme == "ayah",
                      let s = Int(url.host ?? ""),
                      let a = Int(url.lastPathComponent) else { return .systemAction }
                onSelect(AyahRef(surah: s, ayah: a))
                return .handled
            })
    }

    private var attributed: AttributedString {
        var out = AttributedString("")
        for a in ayahs {
            let hl = a.ref == selected || a.ref == focus
            let link = URL(string: "ayah://\(a.ref.surah)/\(a.ref.ayah)")

            var body = AttributedString(a.text)
            body.foregroundColor = hl ? Palette.green : Palette.ink
            body.link = link
            body.underlineStyle = nil

            var num = AttributedString(" \u{06DD}\(Fmt.number(a.ref.ayah)) ")
            num.foregroundColor = Palette.gold
            num.link = link
            num.underlineStyle = nil

            out += body
            out += num
        }
        return out
    }
}

/// صفحة تفسير الآية (التفسير الميسّر).
struct TafsirSheet: View {
    let ref: AyahRef
    @Environment(\.dismiss) private var dismiss
    private let quran = Quran.shared

    var body: some View {
        let tText = Tafsir.shared.text(ref)
        NavigationStack {
            ScrollView {
                VStack(alignment: .trailing, spacing: 16) {
                    Text(quran.text(ref) + " ﴿\(Fmt.number(ref.ayah))﴾")
                        .font(.quran(24))
                        .foregroundStyle(Palette.green)
                        .lineSpacing(10)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                    Rectangle().fill(Palette.line).frame(height: 1)
                    Text(tText.isEmpty ? L("لا يتوفّر تفسير لهذه الآية.","No tafsir available for this ayah.") : tText)
                        .font(.app(16))
                        .foregroundStyle(Palette.ink)
                        .lineSpacing(7)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                    Text(L("التفسير الميسّر","Tafsir al-Muyassar"))
                        .font(.app(12, .bold))
                        .foregroundStyle(Palette.sub)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .padding(.top, 4)
                }
                .padding(22)
            }
            .background(dynColor(0xFBF7EC, 0x0F1713).ignoresSafeArea())
            .navigationTitle("\(L("تفسير","Tafsir")) · \(quran.surah(ref.surah)?.displayName ?? "")")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(L("تم","Done")) { dismiss() }.foregroundStyle(Palette.green)
                }
            }
            .environment(\.layoutDirection, .rightToLeft)
        }
    }
}
