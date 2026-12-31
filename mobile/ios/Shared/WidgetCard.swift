import SwiftUI
import WidgetKit

/// What one widget shows from a moment on.
struct Card: TimelineEntry {
    let date: Date
    var hidden = false
    var look = WidgetLook()
    var display = Display()
    var partner: Snapshot.Partner?
    /// With the times of this phone's clock. Nil when nothing is shared.
    var status: Snapshot.Status?
    /// Nil while neither has entered their day.
    var together: Together?
    var art: URL?
}

extension WidgetStore {
    func card(at date: Date, look: WidgetLook) -> Card {
        guard !hidden, let snapshot else { return Card(date: date, hidden: hidden) }
        let ahead = snapshot.serverTime.timeIntervalSince(savedAt)
        let status = snapshot.partner.status.map {
            Snapshot.Status(kind: $0.kind, createdAt: min($0.createdAt - ahead, savedAt), expiresAt: $0.expiresAt - ahead)
        }
        return Card(
            date: date, look: look, display: display, partner: snapshot.partner,
            status: status.flatMap { $0.expiresAt > date ? $0 : nil },
            together: Together(since: snapshot.togetherSince, on: date), art: artDirectory
        )
    }

    /// When a widget changes without any news: a moment or a plan ends, a new day together begins, or the app's colours
    /// follow their timetable.
    func changes(after date: Date) -> [Date] {
        let end = snapshot.flatMap { snapshot in
            snapshot.partner.status.map { $0.expiresAt - snapshot.serverTime.timeIntervalSince(savedAt) }
        }
        let midnight = snapshot?.togetherSince == nil ? nil : Calendar.current.dateInterval(of: .day, for: date)?.end
        return ([end, midnight].compactMap { $0 } + display.changes(after: date)).filter { $0 > date }.sorted()
    }
}

/// The words of a widget, in the widget's own languages.
struct Words {
    let name: String?
    let what: Text
    let until: Text?
    let shared: Date?
    let spoken: Text

    /// `268d together`, and `268d` where there is little room. The first day has no number yet.
    let together, short: Text?

    /// What the partner would say, a line below it, and the drawing that belongs to the moment.
    let says: Text
    let more: Text?
    let picture: String

    /// The app only borrows them to draw widgets in its tests.
    static let bundle = Bundle.main.builtInPlugInsURL.flatMap { Bundle(url: $0.appendingPathComponent("MolyWidget.appex")) } ?? .main

    /// Unknown kinds come from a newer app and are shown neutrally.
    static let kinds: [String: LocalizedStringKey] = [
        "AWAKE": "status_awake", "SLEEPING": "status_sleeping", "BUSY": "status_busy",
        "MISSING_YOU": "status_missing_you", "FREE_FOR_CALL": "status_free_for_call", "IN_MEETING": "status_in_meeting",
        "STUDYING": "status_studying", "FOCUSING": "status_focusing", "ON_MY_WAY": "status_on_my_way",
        "TAKING_BREAK": "status_taking_break", "NEED_HUG": "status_need_hug",
    ]

    /// The partner plans around the end of these. Same as StatusKind.hasEnd in Dart.
    private static let withEnd: Set = ["BUSY", "IN_MEETING", "STUDYING", "FOCUSING", "FREE_FOR_CALL", "ON_MY_WAY", "TAKING_BREAK"]

    /// How Moly's files call them. Same as StatusKind.icon in Dart.
    private static let pictures = [
        "AWAKE": "awake", "SLEEPING": "sleeping", "BUSY": "busy", "MISSING_YOU": "missing", "FREE_FOR_CALL": "call",
        "IN_MEETING": "meeting", "STUDYING": "studying", "FOCUSING": "focusing", "ON_MY_WAY": "onway",
        "TAKING_BREAK": "break", "NEED_HUG": "needhug",
    ]
    /// Those without an end have a line for the reader instead.
    private static let warm: Set = ["AWAKE", "SLEEPING", "MISSING_YOU", "NEED_HUG"]

    init(_ card: Card) {
        let status = card.status
        let known = status.map { Self.pictures[$0.kind] == nil ? "unknown" : $0.kind.lowercased() } ?? "none"
        says = Text(LocalizedStringKey("say_" + known), bundle: Self.bundle)
        picture = status.flatMap { Self.pictures[$0.kind] }.map { "moment_\($0)" } ?? "widget_neutral"
        let key: LocalizedStringKey = card.partner == nil ? "widget_open" : status.map { Self.kinds[$0.kind] ?? "status_unknown" } ?? "status_none"
        name = card.look.showName ? card.partner?.nickname : nil
        what = Text(key, bundle: Self.bundle)
        until = status.flatMap { Self.withEnd.contains($0.kind) ? Text("until \(Self.clock($0.expiresAt))", bundle: Self.bundle) : nil }
        shared = status?.createdAt
        more = until ?? (known == "none" || status.map { Self.warm.contains($0.kind) } == true
            ? Text(LocalizedStringKey("more_" + known), bundle: Self.bundle) : nil)
        switch card.together.map({ ($0.years, $0.days) }) {
        case nil: (together, short) = (nil, nil)
        case (0, 0)?: (together, short) = (Text("together_today", bundle: Self.bundle), nil)
        case (0, let days)?: (together, short) = (Text("together_days \(days)", bundle: Self.bundle), Text("days \(days)", bundle: Self.bundle))
        case (let years, 0)?: (together, short) = (Text("together_years \(years)", bundle: Self.bundle), Text("years \(years)", bundle: Self.bundle))
        case (let years, let days)?:
            together = Text("together_years_days \(years) \(days)", bundle: Self.bundle)
            short = Text("years_days \(years) \(days)", bundle: Self.bundle)
        }
        let since = status.map { Text("shared_at \(Self.clock($0.createdAt))", bundle: Self.bundle) }
        let parts = [name.map { Text(verbatim: $0) }, what, until, since, together].compactMap { $0 }
        spoken = parts.dropFirst().reduce(parts[0]) { $0 + Text(verbatim: ". ") + $1 }
    }

    /// `10:42` today, with the weekday otherwise, in this phone's time zone and clock style.
    private static func clock(_ date: Date) -> String {
        Calendar.current.isDateInToday(date)
            ? date.formatted(date: .omitted, time: .shortened)
            : date.formatted(.dateTime.weekday(.abbreviated).hour().minute())
    }

    /// iOS itself keeps this right while nothing of Moly is running.
    static func ago(_ shared: Date) -> Text {
        if #available(iOS 18, *) {
            return Text(TimeDataSource<Date>.currentDate, format: SystemFormatStyle.DateReference(
                to: shared, allowedFields: [.second, .minute, .hour, .day], maxFieldCount: 1, thresholdField: .day
            ))
        }
        return Text(shared, style: .relative) + Text("ago", bundle: bundle)
    }

    /// The same, as wide as its words. By itself a text that iOS keeps right takes all the width there is, which can be
    /// seen when something is drawn behind it. "59 minutes ago" is about as long as it gets, and stands there unseen.
    @ViewBuilder static func steadyAgo(_ shared: Date) -> some View {
        if #available(iOS 18, *) {
            Text((Date.now - 59 * 60).formatted(.relative(presentation: .numeric)))
                .hidden().overlay(alignment: .leading) { ago(shared).multilineTextAlignment(.leading).minimumScaleFactor(0.7) }
        } else {
            ago(shared)
        }
    }
}

/// A widget on the Home Screen. The same picture, places and words as WidgetPicture in Dart and WidgetCard in Kotlin.
@available(iOS 17, *)
struct CardView: View {
    let card: Card
    let small: Bool
    /// On a tinted or clear Home Screen iOS draws the background and turns words white. Only the character stays.
    var bare = false
    @Environment(\.colorScheme) private var scheme
    /// How much larger than usual this person reads.
    @ScaledMetric private var reading: CGFloat = 1

    var body: some View {
        GeometryReader { box in
            if let partner = card.partner {
                scene(partner, box.size)
            } else {
                // Says nothing about anybody: no name, no time, no character, no chosen design.
                VStack(spacing: 6) {
                    Image("widget_neutral", bundle: Words.bundle).keepingColors.scaledToFit().frame(maxHeight: 84)
                    if !card.hidden { Words(card).what.font(baloo(13, .bold)) }
                }
                .padding()
                .frame(width: box.size.width, height: box.size.height)
                .foregroundStyle(MolyTokens.palettes["blush"]!.onWidget)
                .background(bare ? Color.clear : MolyTokens.palettes["blush"]!.widget)
            }
        }
    }

    private func scene(_ partner: Snapshot.Partner, _ size: CGSize) -> some View {
        let level = card.display.level(at: card.date)
        let design = self.design(level)
        let tint = self.tint(level)
        let plain = bare || card.look.calm || design.flat
        let palette = tint ?? MolyTokens.palettes[design.ink == Color(red: 1, green: 1, blue: 1) ? "midnight" : "blush"]!
        let captioned = small && !design.centered
        let ink = bare ? Color.white : plain || captioned ? palette.onWidget : design.ink ?? palette.onWidget
        let place = Place(design, small: small, size)
        let words = Words(card)
        let k = min(max(size.width / (small ? 164 : 344), 0.85), 1.25)
        // Cutting off the sides moves the words towards the edge. They keep their distance.
        let area = card.look.calm ? design.text : design.roomy
        let left = small ? 10 : max(place.x(area.minX), 18)
        let right = small ? size.width - 10 : min(place.x(area.maxX), size.width - 14)
        return ZStack(alignment: .topLeading) {
            Image(uiImage: autoreleasepool { // one timeline draws several cards, and iOS gives a widget little memory
                place.paint(design, figure: figure(partner, design), tint: tint, plain: plain ? (bare ? Color.clear : palette.widget) : nil)
            })
                .keepingColors
            if design.flat, !bare, !card.look.calm { Hearts(color: ink.isLight ? .white : MolyTokens.heart).frame(width: size.width, height: size.height) }
            if small && (captioned && words.name != nil || words.short != nil) || !small && design.centered && !card.look.calm && words.short != nil {
                tag(words, k, named: captioned, bare ? .white : palette.onWidget)
                    .foregroundStyle(bare ? Color.white : palette.onWidget)
                    .padding(.horizontal, 9).padding(.vertical, 4).background(palette.widget.opacity(bare ? 0 : 0.85), in: Capsule())
                    .padding(10).frame(width: size.width, height: size.height, alignment: .topLeading)
            }
            if captioned {
                caption(words, k, ink).padding(8 * k).frame(maxWidth: .infinity, alignment: .leading)
                    .background(palette.widget.opacity(bare ? 0 : 0.93), in: RoundedRectangle(cornerRadius: 18))
                    .padding(10).frame(width: size.width, height: size.height, alignment: .bottom)
            } else {
                Group {
                    if design.centered { centred(words, k) }
                    else if card.look.calm { beside(words, k, divider: false, ink) }
                    else { full(words, k, design, ink, room: right - left) }
                }
                .frame(width: right - left, height: area.height * place.sy, alignment: design.centered ? .center : .leading)
                .offset(x: left, y: area.minY * place.sy)
            }
        }
        .foregroundStyle(ink)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(words.spoken)
    }

    // MARK: words. Large text first drops the ornament, then the name, and only then gets smaller.

    /// One line, as high as its letters need. Baloo asks for far more room above and below them, and unevenly, so that
    /// gaps never look the same and nothing seems to stand in the middle.
    private func line(_ text: some View, _ size: CGFloat, _ weight: Font.Weight, height: CGFloat = 1.2) -> some View {
        text.font(baloo(size, weight)).lineLimit(1).minimumScaleFactor(0.6)
            .fixedSize(horizontal: false, vertical: true).frame(height: size * height * reading)
    }

    /// For the quieter lines.
    private func soft(_ ink: Color) -> Color { ink.opacity(0.85) }

    /// The heart from the name Moly. Baloo has none, and the one a phone borrows for it is thin and too large.
    private func heart(_ size: CGFloat, _ ink: Color) -> some View {
        Image(systemName: "heart.fill").resizable().scaledToFit().rotationEffect(.degrees(10))
            .foregroundStyle(bare ? ink : ink.isLight ? MolyTokens.paleHeart : MolyTokens.heart)
            .frame(width: size * 0.74 * reading, height: size * 0.74 * reading)
    }

    /// Whose widget this is, and how long it has been. A long name makes room for the rest.
    private func title(_ w: Words, _ size: CGFloat, _ ink: Color, time: CGFloat? = nil) -> some View {
        HStack(spacing: size * 0.2 + 1.5) {
            line(Text(verbatim: w.name ?? "Moly"), size, .bold, height: 1)
            heart(size, ink)
            if let short = w.short { line(short, time ?? size, .semibold, height: 1).layoutPriority(1) }
        }
    }

    /// In the corner, where a widget has no other place for it.
    @ViewBuilder private func tag(_ w: Words, _ k: CGFloat, named: Bool, _ ink: Color) -> some View {
        if named, w.name != nil {
            title(w, 12.5 * k, ink)
        } else {
            HStack(spacing: 5 * k) {
                heart(12.5 * k, ink)
                if let time = w.short { line(time, 12.5 * k, .semibold, height: 1) }
            }
        }
    }

    private func beside(_ w: Words, _ k: CGFloat, divider: Bool, _ ink: Color) -> some View {
        func lines(name: Bool, divider: Bool) -> some View {
            VStack(alignment: .leading, spacing: 4) {
                if name { title(w, 13 * k, ink) }
                if divider { ink.opacity(0.35).frame(height: 1) }
                w.what.font(baloo(19 * k, .bold)).lineLimit(2)
                w.until?.font(baloo(13 * k, .medium)).lineLimit(1)
                if let shared = w.shared {
                    Words.steadyAgo(shared).font(baloo(12 * k, .semibold)).lineLimit(1)
                        .padding(.horizontal, 9).padding(.vertical, 2).background(ink.opacity(0.14), in: Capsule())
                }
            }
        }
        return ViewThatFits(in: .vertical) {
            lines(name: true, divider: divider)
            lines(name: true, divider: false)
            lines(name: false, divider: false).minimumScaleFactor(0.5)
        }
    }

    /// Whose widget it is, and below it one box with what they say and since when, all words in one column. Everything on it
    /// is true: there is no dot for being online.
    private func full(_ w: Words, _ k: CGFloat, _ design: Design, _ ink: Color, room: CGFloat) -> some View {
        let light = ink.isLight
        let panel = light ? Color.white.opacity(0.14) : design.onPaper ? ink.opacity(0.07) : Color.white.opacity(0.5)
        let wide = room > 155 * k
        let side = (wide ? 46 : 34) * k, gap = (wide ? 9 : 7) * k, edge = (wide ? 10 : 8) * k
        let (loud, quiet) = wide ? (17 * k, 12.5 * k) : (15 * k, 11.5 * k)
        var drawing: some View {
            Image(w.picture, bundle: Words.bundle).keepingColors.scaledToFit()
        }
        // Where there is most room, a heart in the scene begins before the box ends.
        let heading = title(w, (wide ? 22 : 19) * k, ink, time: (wide ? 14 : 13) * k)
            .frame(maxWidth: wide ? Self.beforeTheHeart * k : nil, alignment: .leading)
        var box: some View {
            HStack(spacing: gap) {
                drawing.frame(width: side, height: side)
                VStack(alignment: .leading, spacing: 2 * k) {
                    line(w.says, loud, .bold)
                    if let second = w.until ?? (w.shared == nil ? w.more : nil) { line(second, quiet, .medium).foregroundStyle(soft(ink)) }
                    if let shared = w.shared { line(Words.ago(shared), quiet, .medium).foregroundStyle(soft(ink)) }
                }
            }
            .padding(edge).frame(maxWidth: .infinity, alignment: .leading)
            .background(panel, in: RoundedRectangle(cornerRadius: (wide ? 18 : 14) * k))
        }
        /// A list next to a line, like in a diary.
        var list: some View {
            let accent = light ? MolyTokens.paleHeart : MolyTokens.heart
            func row(_ name: String, _ text: some View) -> some View {
                HStack(spacing: gap) {
                    Image(systemName: name).font(.system(size: 12 * k, weight: .bold)).foregroundStyle(accent).frame(width: 28 * k)
                    line(text, 13 * k, .medium)
                }
            }
            return HStack(spacing: gap) {
                Capsule().fill(ink.opacity(0.4)).frame(width: 1.5)
                VStack(alignment: .leading, spacing: 6 * k) {
                    HStack(spacing: gap) { drawing.frame(width: 28 * k, height: 28 * k); line(w.says, 17 * k, .bold) }
                    if let until = w.until { row("hourglass", until) }
                    if let shared = w.shared { row("clock", Words.ago(shared)) } else if let more = w.more { row("heart.fill", more) }
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        return ViewThatFits(in: .vertical) {
            ForEach([12, 5], id: \.self) { gap in // with an end, the lines hardly fit on some of the papers
                VStack(alignment: .leading, spacing: gap * k) {
                    heading
                    if design.divider { list } else { box }
                }
            }
            // Large text first drops the name. How old a moment is always stays.
            box
            beside(w, k, divider: false, ink)
        }
    }

    private static let beforeTheHeart: CGFloat = 138

    @ViewBuilder private func centred(_ w: Words, _ k: CGFloat) -> some View {
        if small, let until = w.until, let shared = w.shared {
            // Three lines would run into the edge. The age and the end share one.
            VStack(spacing: 1 * k) {
                HStack(spacing: 5 * k) {
                    if !card.look.calm { Image(w.picture, bundle: Words.bundle).keepingColors.scaledToFit().frame(width: 17 * k, height: 17 * k) }
                    line(w.says, 13 * k, .bold)
                }
                line(age(shared, until: until), 10 * k, .medium, height: 1.1).multilineTextAlignment(.center)
            }
        } else {
            sideBySide(w, k)
        }
    }

    private func sideBySide(_ w: Words, _ k: CGFloat) -> some View {
        HStack(spacing: 6 * k) {
            if !card.look.calm { Image(w.picture, bundle: Words.bundle).keepingColors.scaledToFit().frame(width: (small ? 22 : 30) * k) }
            VStack(alignment: card.look.calm ? .center : .leading, spacing: 0) {
                ViewThatFits(in: .horizontal) {
                    if let name = w.name, w.shared != nil, !small { line(Text(verbatim: "\(name) · ") + w.says, 14 * k, .bold) }
                    line(w.says, (small ? 13 : 14) * k, .bold)
                }
                if let shared = w.shared { line(age(shared, until: w.until), (small ? 10 : 12) * k, .medium, height: small ? 1.1 : 1.2) }
            }
        }
        .fixedSize(horizontal: !small, vertical: false).minimumScaleFactor(0.5)
    }

    private func age(_ shared: Date, until: Text?) -> Text {
        guard let until else { return Words.ago(shared) }
        return Words.ago(shared) + Text(verbatim: " · ") + until
    }

    private func caption(_ w: Words, _ k: CGFloat, _ ink: Color) -> some View {
        HStack(spacing: 8 * k) {
            if !card.look.calm { Image(w.picture, bundle: Words.bundle).keepingColors.scaledToFit().frame(width: 32 * k, height: 32 * k) }
            VStack(alignment: .leading, spacing: 1 * k) {
                line(w.says, 14 * k, .bold)
                if let second = w.until ?? (w.shared == nil ? w.more : nil) { line(second, 11 * k, .medium).foregroundStyle(soft(ink)) }
                if let shared = w.shared { line(Words.ago(shared), 11 * k, .medium).foregroundStyle(soft(ink)) }
            }
        }
    }

    private func baloo(_ size: CGFloat, _ weight: Font.Weight) -> Font { .custom(MolyTokens.fontFamily, size: size).weight(weight) }

    // MARK: the chosen look

    /// When a plan ends the widget stays, with the closest free look.
    private func design(_ level: Int) -> Design {
        func find(_ id: String) -> Design? { MolyTokens.designs.first { $0.id == id } }
        let chosen = find(card.look.design) ?? MolyTokens.designs[0]
        return chosen.level > level ? find(chosen.fallback) ?? MolyTokens.designs[0] : chosen
    }

    /// Recolours the painting. Nil keeps the colours it was painted in.
    private func tint(_ level: Int) -> Palette? {
        func open(_ id: String?) -> Palette? { id.flatMap { MolyTokens.palettes[$0] }.flatMap { $0.level <= level ? $0 : nil } }
        switch card.look.color {
        case "signature": return nil
        case "app": return open(card.display.colors(at: card.date).palette(dark: scheme == .dark)) ?? MolyTokens.palettes["blush"]
        case "moment": return open(card.status.flatMap { MolyTokens.momentPalettes[$0.kind] }) ?? MolyTokens.palettes["blush"]
        case let id: return open(id)
        }
    }

    private func figure(_ partner: Snapshot.Partner, _ design: Design) -> UIImage? {
        let pose: String
        switch card.status?.kind {
        case nil: pose = design.resting
        case "MISSING_YOU" where design.resting == "heart_hug": pose = design.resting
        case let kind?: pose = Words.kinds[kind] == nil ? "neutral" : kind.lowercased()
        }
        guard let art = card.art else { return nil }
        // Until the app has drawn a changed look, the previous one is still the right person.
        let before = (try? FileManager.default.contentsOfDirectory(atPath: art.path))?.first { !$0.hasPrefix(".") }
        for folder in [partner.lookKey, before].compactMap({ $0 }) {
            for name in [pose, "neutral"] {
                if let image = UIImage(contentsOfFile: art.appendingPathComponent("\(folder)/\(name).png").path) { return image }
            }
        }
        return nil
    }
}

private extension MolyTokens {
    static let heart = Color(red: 0.85, green: 0.35, blue: 0.49)
    static let paleHeart = Color(red: 1, green: 0.72, blue: 0.82)
}

private extension Color {
    var isLight: Bool {
        var (r, g, b, a) = (CGFloat(0), CGFloat(0), CGFloat(0), CGFloat(0))
        UIColor(self).getRed(&r, green: &g, blue: &b, alpha: &a)
        return 0.3 * r + 0.59 * g + 0.11 * b > 0.6
    }
}

private extension Design {
    /// The nearly black ink is only used where the words stand on painted paper.
    var onPaper: Bool { ink == Color(red: 0.1608, green: 0.1451, blue: 0.0980) }

    /// Where a full widget puts its words: as far from the edge of the scene, or of the paper, on every side. On the
    /// postcard they are as high as the stamp, and in the moonlight they end above the cat.
    var roomy: CGRect {
        switch id {
        case "pink_heart", "simple": return CGRect(x: 100, y: 84, width: 780, height: 632)
        case "moonlight": return CGRect(x: 900, y: 84, width: 600, height: 520)
        case "postcard": return CGRect(x: 778, y: 113, width: 669, height: 595)
        case "window_seat": return CGRect(x: 149, y: 172, width: 607, height: 474)
        case "love_letter": return CGRect(x: 150, y: 150, width: 612, height: 500)
        case "storybook": return CGRect(x: 862, y: 130, width: 606, height: 540)
        case "heart_locket": return CGRect(x: 900, y: 100, width: 600, height: 600)
        default: return text.insetBy(dx: 0, dy: -10)
        }
    }
}

/// A few quiet hearts, so that a plain background isn't empty.
private struct Hearts: View {
    let color: Color

    var body: some View {
        GeometryReader { box in
            ForEach([(0.52, 0.17, 0.075, -14.0), (0.60, 0.42, 0.045, 12), (0.95, 0.14, 0.06, 16), (0.47, 0.86, 0.05, -8), (0.955, 0.84, 0.04, -16)], id: \.0) { x, y, side, turn in
                Image(systemName: "heart.fill").font(.system(size: side * box.size.height * 1.6)).foregroundStyle(color.opacity(0.28))
                    .rotationEffect(.degrees(turn)).position(x: x * box.size.width, y: y * box.size.height)
            }
        }
    }
}

/// Where the 1600 x 800 painting ends up on a widget. A little may be cut off at the sides, never the character.
private struct Place {
    let size: CGSize
    let left, sx, sy: CGFloat

    init(_ design: Design, small: Bool, _ size: CGSize) {
        let part = min(max(800 * size.width / size.height, small ? 640 : 1480), small ? 1000 : 1600)
        left = small ? min(max(design.smallX + 400 - part / 2, 0), 1600 - part) : (1600 - part) / 2
        sx = size.width / part
        sy = size.height / 800
        self.size = size
    }

    func x(_ painted: CGFloat) -> CGFloat { (painted - left) * sx }

    /// The scene, the character, and what stands in front of the character. Never any words.
    func paint(_ design: Design, figure: UIImage?, tint: Palette?, plain: Color?) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = min(3, 1100 / size.width) // sharp enough, and small enough for WidgetKit
        format.preferredRange = .standard
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            let scene = CGRect(x: -left * sx, y: 0, width: 1600 * sx, height: size.height)
            if let plain {
                UIColor(plain).setFill()
                context.fill(CGRect(origin: .zero, size: size))
            } else {
                layer("\(design.id)_back", tint)?.draw(in: scene)
            }
            if let figure {
                let side = design.figure.size * min(sx, sy)
                // The feet are at 960 of 1024 in every character picture.
                let place = CGRect(x: x(design.figure.centreX) - side / 2, y: design.figure.feetY * sy - side * 960 / 1024, width: side, height: side)
                context.cgContext.saveGState()
                if plain == nil { context.clip(to: CGRect(x: 0, y: 0, width: size.width, height: design.clip * sy)) }
                figure.draw(in: place)
                context.cgContext.restoreGState()
            }
            if plain == nil, design.front { layer("\(design.id)_front", tint)?.draw(in: scene) }
        }
    }

    /// Keeps how light every spot is, and how see-through, and gives it the hue of the palette.
    /// Most widget colours are so pale that a painting would turn grey. This has the same hue and is a little
    /// livelier. How light it is doesn't matter to the blend. Flutter and Android use the same numbers.
    private static func lively(_ color: Color) -> UIColor {
        var (r, g, b, a) = (CGFloat(0), CGFloat(0), CGFloat(0), CGFloat(0))
        UIColor(color).getRed(&r, green: &g, blue: &b, alpha: &a)
        let light = 0.3 * r + 0.59 * g + 0.11 * b
        let lively = 1 + 0.1 / max(0.05, max(r, g, b) - min(r, g, b))
        func stronger(_ channel: CGFloat) -> CGFloat { 0.5 + (channel - light) * lively }
        return UIColor(red: stronger(r), green: stronger(g), blue: stronger(b), alpha: 1)
    }

    private func layer(_ name: String, _ tint: Palette?) -> UIImage? {
        guard let image = UIImage(named: "widget_\(name)", in: Words.bundle, with: nil) else { return nil }
        guard let tint else { return image }
        let format = UIGraphicsImageRendererFormat()
        format.scale = image.scale
        format.preferredRange = .standard
        return UIGraphicsImageRenderer(size: image.size, format: format).image { context in
            let all = CGRect(origin: .zero, size: image.size)
            image.draw(in: all)
            Self.lively(tint.widget).setFill()
            context.fill(all, blendMode: .color)
            image.draw(in: all, blendMode: .destinationIn, alpha: 1)
        }
    }
}

@available(iOS 17, *)
private extension Image {
    /// Otherwise a tinted Home Screen turns the whole picture into one light shape.
    @ViewBuilder var keepingColors: some View {
        if #available(iOS 18, *) { resizable().widgetAccentedRenderingMode(.fullColor) } else { resizable() }
    }
}
