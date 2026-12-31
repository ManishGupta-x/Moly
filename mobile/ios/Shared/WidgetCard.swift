import AppIntents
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
    /// What the partner sent after that, like a hug.
    var gesture: Snapshot.Reaction?
    /// The answer that just went back.
    var hug: Hug?
    var canHug = false
    /// Nil while neither has entered their day.
    var together: Together?
    var art: URL?
}

extension WidgetStore {
    func card(at date: Date, look: WidgetLook) -> Card {
        guard !hidden, let snapshot else { return Card(date: date, hidden: hidden) }
        let ahead = snapshot.serverTime.timeIntervalSince(savedAt)
        // On this phone's clock, whatever the server's says.
        func here(_ shared: Date) -> Date { min(shared - ahead, savedAt) }
        let status = snapshot.partner.status.map {
            Snapshot.Status(kind: $0.kind, createdAt: here($0.createdAt), expiresAt: $0.expiresAt - ahead)
        }.flatMap { $0.expiresAt > date ? $0 : nil }
        let news = status?.createdAt ?? .distantPast
        let gesture = snapshot.reaction.map {
            Snapshot.Reaction(kind: $0.kind, createdAt: here($0.createdAt), expiresAt: min($0.expiresAt - ahead, here($0.createdAt) + Self.gestureLasts))
        }.flatMap { $0.expiresAt > date && $0.createdAt > news && Words.gestures[$0.kind] != nil ? $0 : nil }
        return Card(
            date: date, look: look, display: display, partner: snapshot.partner, status: status, gesture: gesture,
            hug: hug.flatMap { $0.end > date && $0.at > max(news, gesture?.createdAt ?? .distantPast) ? $0 : nil },
            canHug: snapshot.canHug == true,
            together: Together(since: snapshot.togetherSince, on: date), art: artDirectory
        )
    }

    /// Then the widget says again what the partner is up to. Moly itself keeps a gesture for longer.
    private static let gestureLasts: TimeInterval = 60 * 60

    /// When a widget changes without any news: a moment, a gesture or a plan ends, the button offers the next hug, a new
    /// day together begins, or the app's colours follow their timetable.
    func changes(after date: Date) -> [Date] {
        var ends = [hug?.end]
        if let snapshot {
            let ahead = snapshot.serverTime.timeIntervalSince(savedAt)
            ends.append(snapshot.partner.status.map { $0.expiresAt - ahead })
            ends.append(snapshot.reaction.map { min($0.expiresAt - ahead, min($0.createdAt - ahead, savedAt) + Self.gestureLasts) })
            if snapshot.togetherSince != nil { ends.append(Calendar.current.dateInterval(of: .day, for: date)?.end) }
        }
        return (ends.compactMap { $0 } + display.changes(after: date)).filter { $0 > date }.sorted()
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

    /// `You & Juno`, while there is nothing to say yet.
    let pair: Text?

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
    /// The same for what the partner may send, and the pose that goes with it.
    static let gestures: [String: (picture: String, pose: String)] = [
        "HUG": ("moment_needhug", "heart_hug"), "KISS": ("widget_neutral", "heart_hug"),
        "MISS_YOU_TOO": ("widget_neutral", "heart_hug"), "FREE_NOW": ("moment_call", "awake"), "BUSY_NOW": ("moment_busy", "busy"),
    ]

    init(_ card: Card) {
        let gesture = card.gesture
        let status = gesture == nil ? card.status : nil
        let known = gesture?.kind.lowercased() ?? status.map { Self.pictures[$0.kind] == nil ? "unknown" : $0.kind.lowercased() } ?? "none"
        says = Text(LocalizedStringKey("say_" + known), bundle: Self.bundle)
        picture = gesture.flatMap { Self.gestures[$0.kind]?.picture } ?? status.flatMap { Self.pictures[$0.kind] }.map { "moment_\($0)" } ?? "widget_neutral"
        let key: LocalizedStringKey = card.partner == nil ? "widget_open" : status.map { Self.kinds[$0.kind] ?? "status_unknown" } ?? "status_none"
        name = card.look.showName ? card.partner?.nickname : nil
        what = gesture == nil ? Text(key, bundle: Self.bundle) : says
        pair = name.map { Text("you_and \($0)", bundle: Self.bundle) }
        until = status.flatMap { Self.withEnd.contains($0.kind) ? Text("until \(Self.clock($0.expiresAt))", bundle: Self.bundle) : nil }
        shared = gesture?.createdAt ?? status?.createdAt
        more = known == "none" ? Text("more_none", bundle: Self.bundle) : until
        switch card.together.map({ ($0.years, $0.days) }) {
        case nil: (together, short) = (nil, nil)
        case (0, 0)?: (together, short) = (Text("together_today", bundle: Self.bundle), nil)
        case (0, let days)?: (together, short) = (Text("together_days \(days)", bundle: Self.bundle), Text("days \(days)", bundle: Self.bundle))
        case (let years, 0)?: (together, short) = (Text("together_years \(years)", bundle: Self.bundle), Text("years \(years)", bundle: Self.bundle))
        case (let years, let days)?:
            together = Text("together_years_days \(years) \(days)", bundle: Self.bundle)
            short = Text("years_days \(years) \(days)", bundle: Self.bundle)
        }
        let since = shared.map { Text("shared_at \(Self.clock($0))", bundle: Self.bundle) }
        let parts = [name.map { Text(verbatim: $0) }, what, until, since, together].compactMap { $0 }
        spoken = parts.dropFirst().reduce(parts[0]) { $0 + Text(verbatim: ". ") + $1 }
    }

    /// `10:42` today, with the weekday otherwise, in this phone's time zone and clock style.
    private static func clock(_ date: Date) -> String {
        Calendar.current.isDateInToday(date)
            ? date.formatted(date: .omitted, time: .shortened)
            : date.formatted(.dateTime.weekday(.abbreviated).hour().minute())
    }

    /// `2 minutes ago`, or `2m ago` where there is little room. iOS itself keeps this right while nothing of Moly is
    /// running.
    static func ago(_ shared: Date, short: Bool = false) -> Text {
        guard #available(iOS 18, *) else { return Text(shared, style: .relative) + Text("ago", bundle: bundle) }
        if short {
            return Text(.durationOffset(to: shared), format: brief) + Text("ago", bundle: bundle)
        }
        return Text(TimeDataSource<Date>.currentDate, format: SystemFormatStyle.DateReference(
            to: shared, allowedFields: [.second, .minute, .hour, .day], maxFieldCount: 1, thresholdField: .day
        ))
    }

    @available(iOS 16, *) private static var brief: Duration.UnitsFormatStyle {
        .init(allowedUnits: [.days, .hours, .minutes, .seconds], width: .narrow, maximumUnitCount: 1, fractionalPart: .hide(rounded: .down))
    }

    /// The same, as wide as its words. By itself a text that iOS keeps right takes all the width there is. The longest
    /// one stands there unseen and keeps the place.
    @ViewBuilder static func steadyAgo(_ shared: Date, short: Bool = false, alignment: TextAlignment = .leading) -> some View {
        if #available(iOS 18, *) {
            let longest = short
                ? Text(Duration.seconds(59 * 60).formatted(brief)) + Text("ago", bundle: bundle)
                : Text((Date.now - 59 * 60).formatted(.relative(presentation: .numeric)))
            longest.hidden().padding(.trailing, short ? 4 : 0) // digits aren't equally wide
                .overlay(alignment: alignment == .center ? .center : .leading) {
                    ago(shared, short: short).multilineTextAlignment(alignment).minimumScaleFactor(0.7)
                }
        } else {
            ago(shared)
        }
    }
}

/// The button on the widget. It works without opening Moly.
@available(iOS 17, *)
struct HugIntent: AppIntent {
    static let title: LocalizedStringResource = "Send a hug"
    static let isDiscoverable = false

    func perform() async -> some IntentResult {
        await WidgetStore().sendHug()
        return .result()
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
        let ink = bare ? Color.white : plain || small ? palette.onWidget : design.ink ?? palette.onWidget
        let place = Place(design, small: small, size)
        let words = Words(card)
        let k = min(max(size.width / (small ? 164 : 344), 0.85), 1.25)
        // Cutting off the sides moves the words towards the edge. They keep their distance.
        let area = card.look.calm ? design.text : design.roomy
        let left = small ? 10 : max(place.x(area.minX), 18)
        let right = small ? size.width - 10 : min(place.x(area.maxX), size.width - 14)
        let toTheRight = design.figure.centreX > design.text.midX
        let talks = !small && !card.look.calm
        let paper = palette.widget.opacity(bare ? 0 : 0.85)
        let ground = bare ? Color.white : palette.onWidget
        func corner(_ tag: some View, _ alignment: Alignment) -> some View {
            tag.foregroundStyle(ground).padding(.horizontal, 9).padding(.vertical, 4).background(paper, in: Capsule())
                .padding(10).frame(width: size.width, height: size.height, alignment: alignment)
        }
        return ZStack(alignment: .topLeading) {
            Image(uiImage: autoreleasepool { // one timeline draws several cards, and iOS gives a widget little memory
                place.paint(design, figure: figure(partner, design), tint: tint, plain: plain ? (bare ? Color.clear : palette.widget) : nil)
            })
                .keepingColors
                .accessibilityLabel(words.spoken)
            if design.flat, !bare, !card.look.calm { Hearts(color: ink.isLight ? .white : MolyTokens.heart).frame(width: size.width, height: size.height) }
            Group {
                if small {
                    if words.name != nil || words.short != nil { corner(title(words, 12.5 * k, ground), .topLeading) }
                    caption(words, k, palette).padding(10).frame(width: size.width, height: size.height, alignment: .bottom)
                } else if talks {
                    if let short = words.short { corner(days(short, 12.5 * k, ground), design.sign) }
                    if design.centered { corner(heading(words, 0.75 * k, ground), .topLeading) }
                }
            }
            .accessibilityHidden(true)
            if !small {
                Group {
                    switch (design.centered, talks) {
                    case (true, true): row(words, k, palette)
                    case (true, false): quiet(words, k)
                    case (false, true): talk(words, k, ink, palette, room: right - left, height: area.height * place.sy, tail: toTheRight ? .right : .left)
                    case (false, false): beside(words, k, ink)
                    }
                }
                .frame(width: right - left, height: area.height * place.sy, alignment: design.centered ? .center : .leading)
                .offset(x: left, y: area.minY * place.sy)
            }
        }
        .foregroundStyle(ink)
    }

    // MARK: words. Large text first drops the name, then the bubble and the button, and only then gets smaller.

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
    private func title(_ w: Words, _ size: CGFloat, _ ink: Color) -> some View {
        HStack(spacing: size * 0.2 + 1.5) {
            if let name = w.name { line(Text(verbatim: name), size, .bold, height: 1) }
            days(w.short, size, ink).layoutPriority(1)
        }
    }

    private func days(_ time: Text?, _ size: CGFloat, _ ink: Color) -> some View {
        HStack(spacing: size * 0.2 + 1.5) {
            heart(size, ink)
            if let time { line(time, size, .semibold, height: 1) }
        }
    }

    private func beside(_ w: Words, _ k: CGFloat, _ ink: Color) -> some View {
        func lines(name: Bool) -> some View {
            VStack(alignment: .leading, spacing: 4) {
                if name { title(w, 13 * k, ink) }
                w.what.font(baloo(19 * k, .bold)).lineLimit(2)
                w.until?.font(baloo(13 * k, .medium)).lineLimit(1)
                if let shared = w.shared {
                    Words.steadyAgo(shared).font(baloo(12 * k, .semibold)).lineLimit(1)
                        .padding(.horizontal, 9).padding(.vertical, 2).background(ink.opacity(0.14), in: Capsule())
                }
            }
            .accessibilityHidden(true)
        }
        return ViewThatFits(in: .vertical) {
            lines(name: true)
            lines(name: false).minimumScaleFactor(0.5)
        }
    }

    private func quiet(_ w: Words, _ k: CGFloat) -> some View {
        VStack(spacing: 0) {
            line(w.what, 14 * k, .bold)
            if let shared = w.shared { line(Words.steadyAgo(shared), 12 * k, .medium) }
        }
        .accessibilityHidden(true)
    }

    /// Who is talking, and when they said it.
    private func heading(_ w: Words, _ u: CGFloat, _ ink: Color) -> some View {
        HStack(spacing: 5 * u) {
            heart(17 * u, ink)
            line(Text(verbatim: w.name ?? "Moly"), 17 * u, .bold, height: 1)
            if let shared = w.shared {
                HStack(spacing: 4 * u) { Text(verbatim: "·"); Words.steadyAgo(shared, short: true) }
                    .font(baloo(13 * u, .medium)).lineLimit(1).fixedSize().frame(height: 13 * u * reading)
                    .foregroundStyle(soft(ink)).layoutPriority(1)
            }
        }
    }

    /// Like a chat: who, what they say in a bubble that points at them, and a hug to send back. All three start at the same
    /// edge, and the bubble and the button are equally wide, whatever is said.
    private func talk(_ w: Words, _ k: CGFloat, _ ink: Color, _ palette: Palette, room: CGFloat, height: CGFloat, tail: Bubble.Tail) -> some View {
        let u = min(1.12 * k, height / 111)
        let width = min(room, 150 * u)
        return ViewThatFits(in: .vertical) {
            if w.shared != nil {
                VStack(alignment: .leading, spacing: 8 * u) {
                    heading(w, u, ink).padding(.leading, 5 * u).accessibilityHidden(true)
                    says(w, u, palette, tail).frame(width: width)
                    button(u, palette).frame(width: width)
                }
            } else {
                VStack(alignment: .leading, spacing: 12 * u) {
                    nothing(w, u, ink)
                    button(u, palette).frame(width: width)
                }
            }
            // Large text first drops the name. How old a moment is always stays.
            VStack(alignment: .leading, spacing: 8 * u) {
                if w.shared != nil { says(w, u, palette, tail, aged: true).frame(width: width) }
                button(u, palette).frame(width: width)
            }
            beside(w, k, ink)
        }
    }

    /// The same next to each other, where the partner sits in the middle.
    private func row(_ w: Words, _ k: CGFloat, _ palette: Palette) -> some View {
        HStack(spacing: 10 * k) {
            says(w, 0.88 * k, palette, w.shared == nil ? nil : .up(0.84)).frame(width: 128 * k)
            button(k, palette).frame(width: 128 * k)
        }
    }

    private func nothing(_ w: Words, _ u: CGFloat, _ ink: Color) -> some View {
        VStack(alignment: .leading, spacing: 3 * u) {
            line(w.pair ?? Text(verbatim: "Moly"), 21 * u, .bold, height: 1.1)
            line(w.says, 13.5 * u, .medium).foregroundStyle(soft(ink))
        }
        .accessibilityHidden(true)
    }

    private func says(_ w: Words, _ u: CGFloat, _ palette: Palette, _ tail: Bubble.Tail?, aged: Bool = false) -> some View {
        let second = w.until != nil || aged
        return VStack(spacing: 0) {
            line(w.says, (second ? 16 : 18.5) * u, .bold, height: 1.1)
            if let until = w.until { line(until, 11.5 * u, .medium, height: 1.1).opacity(0.85) }
            if aged, let shared = w.shared { line(Words.steadyAgo(shared, alignment: .center), 11.5 * u, .medium, height: 1.1).opacity(0.85) }
        }
        .padding(.horizontal, 11 * u).padding(.vertical, 4 * u)
        .frame(maxWidth: .infinity, minHeight: 41 * u)
        .foregroundStyle(spoken(palette))
        .background(bubble(palette, tail, radius: 18 * u))
        .accessibilityHidden(true)
    }

    /// Almost white with dark words, on every scene.
    private func bubble(_ palette: Palette, _ tail: Bubble.Tail?, radius: CGFloat) -> some View {
        Bubble(tail: tail, radius: radius).fill(bare ? .white.opacity(0.2) : .white.opacity(0.96))
            .shadow(color: .black.opacity(bare ? 0 : 0.1), radius: 3, y: 1.5)
    }

    private func spoken(_ palette: Palette) -> Color {
        bare ? .white : palette.onWidget.isLight ? MolyTokens.palettes["blush"]!.onWidget : palette.onWidget
    }

    /// Sends a hug right from here where the server takes it. Elsewhere a tap opens Moly, which can send one too.
    @ViewBuilder private func button(_ u: CGFloat, _ palette: Palette) -> some View {
        let sent = card.hug?.sent == true
        let key: LocalizedStringKey = sent ? "hug_sent" : card.hug == nil ? "send_hug" : "hug_failed"
        let label = HStack(spacing: 5 * u) {
            Image("moment_needhug", bundle: Words.bundle).keepingColors.scaledToFit().frame(width: 29 * u, height: 29 * u)
            line(Text(key, bundle: Words.bundle), 15 * u, .bold)
        }
        .padding(.leading, 7 * u).padding(.trailing, 11 * u)
        .frame(maxWidth: .infinity, minHeight: 36 * u)
        .foregroundStyle(sent && !bare ? MolyTokens.roseBottom : .white)
        .background {
            if bare { Capsule().fill(.white.opacity(0.3)) }
            else if sent { Capsule().fill(.white.opacity(0.72)) }
            else {
                Capsule().fill(LinearGradient(colors: [MolyTokens.roseTop, MolyTokens.roseBottom], startPoint: .top, endPoint: .bottom))
                    .shadow(color: MolyTokens.roseBottom.opacity(0.25), radius: 3, y: 1.5)
            }
        }
        .contentShape(Capsule())
        if sent {
            label.accessibilityElement(children: .ignore).accessibilityLabel(Text(key, bundle: Words.bundle))
        } else if card.canHug {
            Button(intent: HugIntent()) { label }.buttonStyle(.plain)
        } else {
            label.accessibilityHidden(true)
        }
    }

    /// The bubble of a small widget, below who says it.
    private func caption(_ w: Words, _ k: CGFloat, _ palette: Palette) -> some View {
        HStack(spacing: 7 * k) {
            if !card.look.calm { Image(w.picture, bundle: Words.bundle).keepingColors.scaledToFit().frame(width: 30 * k, height: 30 * k) }
            VStack(alignment: .leading, spacing: 0) {
                line(w.says, 14 * k, .bold)
                if let second = w.more { line(second, 11 * k, .medium).opacity(0.85) }
                if let shared = w.shared { line(Words.ago(shared), 11 * k, .medium).opacity(0.85) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 9 * k).padding(.vertical, 6 * k)
        .foregroundStyle(spoken(palette))
        .background(bubble(palette, card.look.calm || w.shared == nil ? nil : .up(0.5), radius: 17 * k))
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
        case _ where card.gesture != nil: pose = Words.gestures[card.gesture!.kind]?.pose ?? design.resting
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
    /// The buttons in the app, see app_theme.dart.
    static let roseTop = Color(red: 0.9059, green: 0.3804, blue: 0.5137)
    static let roseBottom = Color(red: 0.8353, green: 0.2980, blue: 0.4510)
}

private extension Color {
    var isLight: Bool {
        var (r, g, b, a) = (CGFloat(0), CGFloat(0), CGFloat(0), CGFloat(0))
        UIColor(self).getRed(&r, green: &g, blue: &b, alpha: &a)
        return 0.3 * r + 0.59 * g + 0.11 * b > 0.6
    }
}

private extension Design {
    /// The corner for how long the two have been together, where it covers neither a face nor any words.
    var sign: Alignment {
        switch id {
        case "pink_heart", "simple", "window_seat": return .bottomTrailing
        case "love_letter", "bloom", "night_garden": return .topTrailing
        default: return .topLeading
        }
    }

    /// Where a full widget puts its words: as far from the edge of the scene, or of the paper, on every side. In the
    /// moonlight they end above the cat, and where the partner sits in the middle they are below.
    var roomy: CGRect {
        switch id {
        case "pink_heart", "simple": return CGRect(x: 100, y: 84, width: 780, height: 632)
        case "moonlight": return CGRect(x: 900, y: 84, width: 600, height: 520)
        case "postcard": return CGRect(x: 778, y: 113, width: 669, height: 595)
        case "window_seat": return CGRect(x: 149, y: 172, width: 607, height: 474)
        case "love_letter": return CGRect(x: 150, y: 150, width: 612, height: 500)
        case "storybook": return CGRect(x: 862, y: 130, width: 606, height: 540)
        case "heart_locket": return CGRect(x: 900, y: 100, width: 600, height: 600)
        default: return CGRect(x: 100, y: 580, width: 1400, height: 190)
        }
    }
}

/// A speech bubble. Its tail stands out of it and points at who is talking.
@available(iOS 17, *)
struct Bubble: Shape {
    enum Tail { case left, right, up(CGFloat) }

    let tail: Tail?
    let radius: CGFloat

    func path(in box: CGRect) -> Path {
        let body = Path(roundedRect: box, cornerRadius: min(radius, box.height / 2), style: .continuous)
        guard let tail else { return body }
        let h = box.height
        var point = Path()
        if case .up(let at) = tail {
            let x = box.minX + box.width * at, y = box.minY
            point.move(to: CGPoint(x: x - 9, y: y + 4))
            point.addQuadCurve(to: CGPoint(x: x + 2, y: y - 9), control: CGPoint(x: x - 1, y: y - 1))
            point.addQuadCurve(to: CGPoint(x: x + 7, y: y + 4), control: CGPoint(x: x + 3, y: y - 1))
            point.closeSubpath()
        } else {
            let x = box.maxX, y = box.minY
            point.move(to: CGPoint(x: x - 0.12 * h, y: y + 0.36 * h))
            point.addQuadCurve(to: CGPoint(x: x + 0.28 * h, y: y + 0.80 * h), control: CGPoint(x: x + 0.02 * h, y: y + 0.76 * h))
            point.addQuadCurve(to: CGPoint(x: x - 0.30 * h, y: y + 0.86 * h), control: CGPoint(x: x, y: y + 0.90 * h))
            point.closeSubpath()
            if case .left = tail { point = point.applying(CGAffineTransform(a: -1, b: 0, c: 0, d: 1, tx: box.minX + box.maxX, ty: 0)) }
        }
        return body.union(point)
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
