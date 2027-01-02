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
    var sent: Sent?
    var canSend = false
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
            Snapshot.Status(kind: $0.kind, createdAt: here($0.createdAt), expiresAt: $0.expiresAt - ahead, title: $0.title, sign: $0.sign)
        }.flatMap { $0.expiresAt > date ? $0 : nil }
        let news = status?.createdAt ?? .distantPast
        let gesture = snapshot.reaction.flatMap { $0.id != nil && $0.id == putAway ? nil : $0 }.map {
            Snapshot.Reaction(kind: $0.kind, createdAt: here($0.createdAt), expiresAt: min($0.expiresAt - ahead, here($0.createdAt) + Self.gestureLasts))
        }.flatMap { $0.expiresAt > date && $0.createdAt > news && Words.gestures[$0.kind] != nil ? $0 : nil }
        return Card(
            date: date, look: look, display: display, partner: snapshot.partner, status: status, gesture: gesture,
            sent: sent.flatMap { $0.end > date && $0.at > max(news, gesture?.createdAt ?? .distantPast) ? $0 : nil },
            canSend: snapshot.canSend == true,
            together: Together(since: snapshot.togetherSince, on: date), art: artDirectory
        )
    }

    /// Then the widget says again what the partner is up to. Moly itself keeps a gesture for longer.
    private static let gestureLasts: TimeInterval = 60 * 60

    /// When a widget changes without any news: a moment, a gesture or a plan ends, the button can be used again, a new
    /// day together begins, or the app's colours follow their timetable.
    func changes(after date: Date) -> [Date] {
        var ends = [sent?.end]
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

    /// What the partner would say, and the drawing that belongs to the moment.
    let says: Text
    let picture: String
    /// What the partner chose instead of a drawing.
    let emoji: String?
    /// Nothing is shared, and nothing was sent.
    let quiet: Bool

    /// The app only borrows them to draw widgets in its tests.
    static let bundle = Bundle.main.builtInPlugInsURL.flatMap { Bundle(url: $0.appendingPathComponent("MolyWidget.appex")) } ?? .main

    /// Unknown kinds come from a newer app and are shown neutrally.
    static let kinds: [String: LocalizedStringKey] = [
        "AWAKE": "status_awake", "SLEEPING": "status_sleeping", "BUSY": "status_busy",
        "MISSING_YOU": "status_missing_you", "FREE_FOR_CALL": "status_free_for_call", "IN_MEETING": "status_in_meeting",
        "STUDYING": "status_studying", "FOCUSING": "status_focusing", "ON_MY_WAY": "status_on_my_way",
        "TAKING_BREAK": "status_taking_break", "NEED_HUG": "status_need_hug",
        "THINKING_OF_YOU": "status_thinking_of_you", "LOVE_YOU": "status_love_you", "EATING": "status_eating",
        "WORKING_OUT": "status_working_out", "WATCHING": "status_watching", "UNWELL": "status_unwell",
        "TRAVELLING": "status_travelling", "GAMING": "status_gaming",
    ]

    /// The partner plans around the end of these. Same as StatusKind.hasEnd in Dart.
    private static let withEnd: Set = ["BUSY", "IN_MEETING", "STUDYING", "FOCUSING", "FREE_FOR_CALL", "ON_MY_WAY", "TRAVELLING", "TAKING_BREAK", "EATING", "WORKING_OUT", "WATCHING", "GAMING", "OWN"]

    /// How Moly's files call them. Same as StatusKind.icon in Dart.
    static let pictures = [
        "AWAKE": "awake", "SLEEPING": "sleeping", "BUSY": "busy", "MISSING_YOU": "missing", "FREE_FOR_CALL": "call",
        "IN_MEETING": "meeting", "STUDYING": "studying", "FOCUSING": "focusing", "ON_MY_WAY": "onway",
        "TAKING_BREAK": "break", "NEED_HUG": "needhug", "THINKING_OF_YOU": "thinking", "LOVE_YOU": "love",
        "EATING": "eating", "WORKING_OUT": "gym", "WATCHING": "watching", "UNWELL": "unwell",
        "TRAVELLING": "travelling", "GAMING": "gaming",
    ]

    /// For moments without a pose of their own. Same as Pose.of in Dart.
    static let poses = [
        "THINKING_OF_YOU": "missing_you", "LOVE_YOU": "heart_hug", "WORKING_OUT": "on_my_way",
        "WATCHING": "phone", "UNWELL": "need_hug", "TRAVELLING": "on_my_way",
    ]

    /// What it is, or the kind that a moment of one's own borrows drawing and pose from. Nil when Moly doesn't know it.
    static func kind(_ status: Snapshot.Status) -> String? {
        guard status.kind == "OWN" else { return pictures[status.kind] == nil ? nil : status.kind }
        return pictures.first { $0.value == status.sign }?.key
    }

    /// The same for what the partner may send, and the pose that goes with it.
    static let gestures: [String: (picture: String, pose: String)] = [
        "HUG": ("moment_needhug", "heart_hug"), "HI": ("gesture_hi", "awake"), "KISS": ("widget_neutral", "heart_hug"),
        "MISS_YOU_TOO": ("widget_neutral", "heart_hug"), "FREE_NOW": ("moment_call", "awake"), "BUSY_NOW": ("moment_busy", "busy"),
    ]

    init(_ card: Card) {
        let gesture = card.gesture
        let status = gesture == nil ? card.status : nil
        let kind = status.flatMap(Self.kind)
        let known = gesture?.kind.lowercased() ?? status.map { _ in kind?.lowercased() ?? "unknown" } ?? "none"
        // In the partner's own words, whatever language this phone speaks.
        let own = status?.kind == "OWN" ? status?.title.map { Text(verbatim: $0) } : nil
        says = own ?? Text(LocalizedStringKey("say_" + known), bundle: Self.bundle)
        emoji = own == nil ? nil : status?.emoji
        picture = gesture.flatMap { Self.gestures[$0.kind]?.picture } ?? kind.flatMap { Self.pictures[$0] }.map { "moment_\($0)" } ?? (known == "none" ? "moment_none" : "widget_neutral")
        quiet = known == "none"
        let key: LocalizedStringKey = card.partner == nil ? "widget_open" : status.map { _ in kind.flatMap { Self.kinds[$0] } ?? "status_unknown" } ?? "status_none"
        name = card.look.showName ? card.partner?.nickname : nil
        what = gesture == nil ? own ?? Text(key, bundle: Self.bundle) : says
        until = status.flatMap { Self.withEnd.contains($0.kind) ? Text("until \(Self.clock($0.expiresAt, card.display.locale))", bundle: Self.bundle) : nil }
        shared = gesture?.createdAt ?? status?.createdAt
        switch (card.look.showDays ? card.together : nil).map({ ($0.years, $0.days) }) {
        case nil: (together, short) = (nil, nil)
        case (0, 0)?: (together, short) = (Text("together_today", bundle: Self.bundle), nil)
        case (0, let days)?: (together, short) = (Text("together_days \(days)", bundle: Self.bundle), Text("days \(days)", bundle: Self.bundle))
        case (let years, 0)?: (together, short) = (Text("together_years \(years)", bundle: Self.bundle), Text("years \(years)", bundle: Self.bundle))
        case (let years, let days)?:
            together = Text("together_years_days \(years) \(days)", bundle: Self.bundle)
            short = Text("years_days \(years) \(days)", bundle: Self.bundle)
        }
        let since = shared.map { Text("shared_at \(Self.clock($0, card.display.locale))", bundle: Self.bundle) }
        let parts = [name.map { Text(verbatim: $0) }, what, until, since, together].compactMap { $0 }
        spoken = parts.dropFirst().reduce(parts[0]) { $0 + Text(verbatim: ". ") + $1 }
    }

    /// `10:42` today, with the weekday otherwise, in this phone's time zone and clock style.
    private static func clock(_ date: Date, _ locale: Locale) -> String {
        Calendar.current.isDateInToday(date)
            ? date.formatted(Date.FormatStyle(date: .omitted, time: .shortened, locale: locale))
            : date.formatted(.dateTime.weekday(.abbreviated).hour().minute().locale(locale))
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
    @ViewBuilder static func steadyAgo(_ shared: Date, _ locale: Locale) -> some View {
        if #available(iOS 18, *) {
            Text((Date.now - 59 * 60).formatted(.relative(presentation: .numeric).locale(locale)))
                .hidden().overlay(alignment: .leading) { ago(shared).multilineTextAlignment(.leading).minimumScaleFactor(0.7) }
        } else {
            ago(shared)
        }
    }
}

/// The button on the widget. It works without opening Moly.
@available(iOS 17, *)
struct GestureIntent: AppIntent {
    static let title: LocalizedStringResource = "Send a hug"
    static let isDiscoverable = false

    @Parameter(title: "Gesture") var kind: String

    init() {}
    init(_ kind: String) { self.kind = kind }

    func perform() async -> some IntentResult {
        await WidgetStore().send(kind)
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
        whole
            .environment(\.locale, card.display.locale)
            // It is a picture with its own places. In no language it is the other way round.
            .environment(\.layoutDirection, .leftToRight)
    }

    private var whole: some View {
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
        let area = card.look.calm ? design.text : small ? design.text.insetBy(dx: 0, dy: -10) : design.roomy
        let left = small ? 10 : max(place.x(area.minX), 14)
        let right = small ? size.width - 10 : min(place.x(area.maxX), size.width - 14)
        let toTheRight = design.figure.centreX > design.text.midX
        let talks = !small && !card.look.calm
        let paper = palette.widget.opacity(bare ? 0 : 0.85)
        let ground = bare ? Color.white : palette.onWidget
        // What a small widget says lies on the partner. Where it is see-through, they end above it.
        let note = Self.note(words, reading) * k
        let ends = captioned && bare ? size.height - Self.edge - note : size.height
        func corner(_ tag: some View, _ alignment: Alignment) -> some View {
            tag.foregroundStyle(ground).padding(.horizontal, 9).padding(.vertical, 4.5).background(paper, in: Capsule())
                .padding(10).frame(width: size.width, height: size.height, alignment: alignment)
        }
        return ZStack(alignment: .topLeading) {
            Image(uiImage: autoreleasepool { // one timeline draws several cards, and iOS gives a widget little memory
                place.paint(design, figure: figure(partner, design), small: small, tint: tint, plain: plain ? (bare ? Color.clear : palette.widget) : nil, above: ends)
            })
                .keepingColors
                .accessibilityLabel(words.spoken)
            if design.flat, !bare, !card.look.calm { Hearts(color: ink.isLight ? .white : MolyTokens.heart, small: small).frame(width: size.width, height: size.height) }
            Group {
                if captioned {
                    let cloud = Cloud(base: tint == nil && !plain ? design.dusk ?? palette.widget : palette.widget, ink: ink, bare: bare)
                    // Large text first drops the name.
                    if words.name != nil, reading < 1.5 {
                        who(words, 12.5 * k, ink).padding(.horizontal, 9 * k).frame(height: 21 * k).background { cloud.fill(Capsule()) }
                            .padding(Self.edge).frame(width: size.width, height: size.height, alignment: .topLeading)
                    }
                    caption(words, k, ink).frame(height: note)
                        .background { cloud.fill(RoundedRectangle(cornerRadius: 15 * k, style: .continuous)) }
                        .padding(Self.edge).frame(width: size.width, height: size.height, alignment: .bottom)
                } else if talks {
                    if let short = words.short, let place = design.sign { corner(days(short, 13 * k, ground, paper: palette.widget), place) }
                    if design.centered { corner(who(words, 14 * k, ground), .topLeading) }
                }
            }
            .accessibilityHidden(true)
            if !captioned {
                Group {
                    switch (design.centered, talks) {
                    case (true, true): row(words, k, Panel(ground, fill: paper, bare: bare))
                    case (true, false): sideBySide(words, k, ink).accessibilityHidden(true)
                    case (false, true): talk(words, k, ink, Panel(ink, onPaper: design.onPaper, bare: bare), design.sign == nil ? .roomy : .usual, room: right - left, height: area.height * place.sy, tail: toTheRight ? .right : .left)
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
    private func line(_ text: some View, _ size: CGFloat, _ weight: Font.Weight, height: CGFloat = 1.2, least: CGFloat = 0.6) -> some View {
        text.font(baloo(size, weight)).lineLimit(1).minimumScaleFactor(least)
            .fixedSize(horizontal: false, vertical: true).frame(height: size * height * reading)
    }

    /// The large line in a bubble. A name that somebody chose themself can be longer than what Moly says.
    private func says(_ w: Words, _ size: CGFloat) -> some View { line(w.says, size, .bold, height: 1.15, least: 0.5) }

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
            line(Text(verbatim: w.name ?? "Moly"), size, .bold, height: 1)
            heart(size, ink)
            if let short = w.short { line(short, size, .semibold, height: 1).layoutPriority(1) }
        }
    }

    private func who(_ w: Words, _ size: CGFloat, _ ink: Color) -> some View {
        HStack(spacing: size * 0.2 + 1.5) {
            line(Text(verbatim: w.name ?? "Moly"), size, .bold, height: 1)
            heart(size, ink)
        }
    }

    private func days(_ time: Text, _ size: CGFloat, _ ink: Color, paper: Color) -> some View {
        HStack(spacing: size * 0.34) {
            CalendarSign(size: size * reading, color: bare ? .white : ink.isLight ? MolyTokens.paleHeart : MolyTokens.heart, paper: bare ? .gray : paper)
            line(time, size, .bold, height: 1)
        }
    }

    private func beside(_ w: Words, _ k: CGFloat, _ ink: Color) -> some View {
        func lines(name: Bool) -> some View {
            VStack(alignment: .leading, spacing: 4) {
                if name { title(w, 13 * k, ink) }
                w.what.font(baloo(19 * k, .bold)).lineLimit(2)
                w.until?.font(baloo(13 * k, .medium)).lineLimit(1)
                if let shared = w.shared {
                    Words.steadyAgo(shared, card.display.locale).font(baloo(12 * k, .semibold)).lineLimit(1)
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

    /// Like a chat: whose widget it is, what they say in a bubble that points at them, and a hug to send back, or a "hi"
    /// where nobody has said anything yet. The bubble and the button are equally wide, whatever is said.
    private func talk(_ w: Words, _ k: CGFloat, _ ink: Color, _ panel: Panel, _ m: Measure, room: CGFloat, height: CGFloat, tail: Bubble.Tail) -> some View {
        let u = min(1.16 * k, height / m.height)
        // On a narrow paper the drawing makes room for the words.
        let narrow = min(1, room / (152 * u))
        // Where the days have a corner of their own and there is most room, a heart in the scene begins before the bubble ends.
        let widest = m == .usual && room > 155 * k ? 146 * k : nil
        let first = HStack(spacing: 6 * u) {
            if m == .roomy { // a long name and its heart become smaller together
                ViewThatFits(in: .horizontal) {
                    ForEach([m.name, 19, 16.5, 14], id: \.self) { size in who(w, size * u, ink) }
                }
            } else {
                who(w, m.name * u, ink).frame(maxWidth: widest, alignment: .leading)
            }
            if m == .roomy, let short = w.short {
                Spacer(minLength: 0)
                days(short, 12.5 * u, panel.ink, paper: MolyTokens.dusk)
                    .padding(.horizontal, 8 * u).frame(height: 21 * u).background(panel.fill, in: Capsule())
                    .layoutPriority(1)
            }
        }
        .padding(.leading, m.inset * u).padding(.trailing, m.inset * 0.3 * u)
        .accessibilityHidden(true)
        return ViewThatFits(in: .vertical) {
            VStack(alignment: .leading, spacing: m.gap * u) {
                first.padding(.bottom, 1 * u)
                says(w, u, narrow, panel, m, tail)
                button(w, panel, m, height: m.button * u)
            }
            // Large text first drops the name. How old a moment is always stays.
            VStack(spacing: m.gap * u) { says(w, u, narrow, panel, m, tail); button(w, panel, m, height: m.button * u) }
            says(w, u, narrow, panel, m, tail)
            beside(w, k, ink)
        }
        .frame(width: room, alignment: .leading)
    }

    @ViewBuilder private func drawing(_ w: Words, _ side: CGFloat, _ ink: Color) -> some View {
        if let emoji = w.emoji {
            Text(verbatim: emoji).font(.system(size: side * 0.8)).lineLimit(1).minimumScaleFactor(0.5).frame(width: side, height: side)
        } else {
            Image(w.picture, bundle: Words.bundle).keepingColors.scaledToFit().frame(width: side, height: side).overlay {
                if w.quiet { // the letter is asleep
                    Text(verbatim: "z").font(baloo(side * 0.32, .bold)).foregroundStyle(ink).rotationEffect(.degrees(-6))
                        .offset(x: side * 0.42, y: side * -0.44)
                }
            }
        }
    }

    private func says(_ w: Words, _ u: CGFloat, _ narrow: CGFloat, _ panel: Panel, _ m: Measure, _ tail: Bubble.Tail) -> some View {
        let quiet = 11.5 * u * max(0.9, narrow)
        return HStack(spacing: (w.quiet ? 10 : 8) * u * narrow) {
            drawing(w, (w.quiet ? 35 : 38) * u * narrow, panel.ink)
            VStack(alignment: .leading, spacing: 0) {
                says(w, (w.quiet ? 15.5 : 16.5) * u * max(0.9, narrow))
                if let until = w.until { line(until, quiet, .medium, height: 1.15).foregroundStyle(soft(panel.ink)) }
                if let shared = w.shared { line(Words.ago(shared), quiet, .medium, height: 1.15).foregroundStyle(soft(panel.ink)) }
            }
        }
        .padding(.horizontal, 10 * u * narrow).padding(.vertical, (w.quiet ? 4 : 6) * u)
        .frame(maxWidth: .infinity, minHeight: (w.quiet ? m.bubble : 52) * u, alignment: .leading)
        .bubble(panel, w.quiet ? nil : tail, radius: m.round * u)
        .accessibilityHidden(true)
    }

    /// The same next to each other, where the partner sits in the middle.
    private func row(_ w: Words, _ k: CGFloat, _ panel: Panel) -> some View {
        HStack(spacing: 8 * k) {
            HStack(spacing: (w.quiet ? 8 : 6) * k) {
                drawing(w, 26 * k, panel.ink)
                VStack(alignment: .leading, spacing: 0) {
                    says(w, 13.5 * k)
                    if let shared = w.shared { line(age(shared, until: w.until), 10 * k, .medium, height: 1.15).foregroundStyle(soft(panel.ink)) }
                }
            }
            .padding(.horizontal, 9 * k)
            .frame(width: 160 * k, height: 38 * k, alignment: .leading)
            .bubble(panel, w.quiet ? nil : .up(0.86), radius: 15 * k)
            .accessibilityHidden(true)
            button(w, panel, .usual, height: 38 * k, words: 26 * k).frame(width: 112 * k)
        }
    }

    /// Sends a hug, or says hi, right from here where the server takes it. Elsewhere a tap opens Moly, which can send
    /// something too. [words] is the height that the words and the drawing are made for.
    @ViewBuilder private func button(_ w: Words, _ panel: Panel, _ m: Measure, height: CGFloat, words: CGFloat? = nil) -> some View {
        let kind = card.sent?.kind ?? (w.quiet ? "HI" : "HUG")
        let sent = card.sent?.arrived == true, h = words ?? height
        let key: LocalizedStringKey = card.sent?.arrived == false ? "send_failed"
            : kind == "HI" ? (sent ? "hi_sent" : "send_hi") : sent ? "hug_sent" : "send_hug"
        let shape = RoundedRectangle(cornerRadius: min(m.corner / m.button * height, height / 2), style: .continuous)
        let label = HStack(spacing: h * (kind == "HI" ? 0.28 : 0.23)) {
            Image(kind == "HI" ? "gesture_hi" : "moment_needhug", bundle: Words.bundle).keepingColors.scaledToFit()
                .frame(height: h * 0.88)
            line(Text(key, bundle: Words.bundle), h * 0.53, .bold)
        }
        .padding(.horizontal, h * 0.34)
        .frame(maxWidth: .infinity, minHeight: height)
        .foregroundStyle(panel.link)
        .background(panel.tap.opacity(sent ? panel.used : 1), in: shape)
        .overlay { shape.strokeBorder(panel.rim.opacity(sent ? 0 : 1), lineWidth: 1) }
        .contentShape(shape)
        if sent {
            label.accessibilityElement(children: .ignore).accessibilityLabel(Text(key, bundle: Words.bundle))
        } else if card.canSend {
            Button(intent: GestureIntent(kind)) { label }.buttonStyle(.plain)
        } else {
            label.accessibilityHidden(true)
        }
    }

    private func sideBySide(_ w: Words, _ k: CGFloat, _ ink: Color) -> some View {
        HStack(spacing: 6 * k) {
            if !card.look.calm { drawing(w, (small ? 22 : 30) * k, ink) }
            VStack(alignment: card.look.calm ? .center : .leading, spacing: 0) {
                ViewThatFits(in: .horizontal) {
                    if let name = w.name, w.shared != nil, !small { line(Text(verbatim: "\(name) · ") + w.says, 14 * k, .bold) }
                    line(w.says, (small ? 13 : 14) * k, .bold)
                }
                if small {
                    if let second = second(w) { line(second, 10.5 * k, .medium, height: 1.1).foregroundStyle(soft(ink)) }
                } else if let shared = w.shared {
                    line(age(shared, until: w.until), 12 * k, .medium)
                }
            }
        }
        .fixedSize(horizontal: !small, vertical: false).minimumScaleFactor(0.5)
    }

    private func age(_ shared: Date, until: Text?) -> Text {
        guard let until else { return Words.ago(shared) }
        return Words.ago(shared) + Text(verbatim: " · ") + until
    }

    /// Where there is only room for one more line: until when, or else how long ago.
    private func second(_ w: Words) -> Text? { w.until ?? w.shared.map(Words.ago) }

    /// From the edge of a small widget to the name and to what it says.
    private static let edge: CGFloat = 9

    /// How high it is, in the units of [caption].
    private static func note(_ w: Words, _ reading: CGFloat) -> CGFloat { max(38, (w.quiet ? 16 : 30) * reading + 10) }

    /// What a small widget says, at the feet of the partner.
    private func caption(_ w: Words, _ k: CGFloat, _ ink: Color) -> some View {
        HStack(spacing: 8 * k) {
            if !card.look.calm { drawing(w, 30 * k, ink) }
            VStack(alignment: .leading, spacing: 0) {
                says(w, (w.quiet ? 13.5 : 14.5) * k)
                if let second = second(w) { line(second, 11 * k, .medium, height: 1.15).foregroundStyle(soft(ink)) }
            }
        }
        .padding(.horizontal, 9 * k).frame(maxWidth: .infinity, alignment: .leading)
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
        case _?: pose = card.status.flatMap(Words.kind).map { Words.poses[$0] ?? $0.lowercased() } ?? "neutral"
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
    static let heart = Color(.displayP3, red: 1, green: 0, blue: 0.329)
    static let paleHeart = Color(.displayP3, red: 1, green: 0.490, blue: 0.749)
    /// Words that can be tapped, and on a dark scene the button itself with its words.
    static let rose = Color(red: 0.761, green: 0, blue: 0.188)
    static let candy = Color(.displayP3, red: 1, green: 0.624, blue: 0.827)
    static let plum = Color(red: 0.263, green: 0.114, blue: 0.243)
    /// About what shines through a panel in the moonlight.
    static let dusk = Color(.displayP3, red: 0.357, green: 0.176, blue: 0.486)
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

    /// The corner for how long the two have been together, where it covers neither a face nor any words. Nil where it
    /// stands next to the name.
    var sign: Alignment? {
        switch id {
        case "pink_heart", "simple", "window_seat": return .bottomTrailing
        case "love_letter", "bloom", "night_garden": return .topTrailing
        case "moonlight": return nil
        default: return .topLeading
        }
    }

    /// On a small widget the head stays clear of the name above it. Where a frame is painted around the partner, they
    /// stay in it.
    var smaller: (centreX: CGFloat, feetY: CGFloat, size: CGFloat) {
        ["pink_heart", "moonlight", "simple", "window_seat"].contains(id) ? (figure.centreX, 740, 660) : figure
    }

    /// Zooms in on the right corner below, where a painted heart would otherwise be cut in half at the other side.
    var zoom: CGFloat { id == "pink_heart" ? 1.13 : 1 }

    /// About what shines through a panel on a dark scene.
    var dusk: Color? {
        switch id {
        case "moonlight": return MolyTokens.dusk
        case "heart_locket": return Color(.displayP3, red: 0.420, green: 0, blue: 0.161)
        default: return nil
        }
    }

    /// Where a full widget puts its words: as far from the edge of the scene, or of the paper, on every side. In the
    /// moonlight they begin next to the cat, and where the partner sits in the middle they are below.
    var roomy: CGRect {
        switch id {
        case "pink_heart", "simple": return CGRect(x: 70, y: 86, width: 800, height: 676)
        case "moonlight": return CGRect(x: 791, y: 92, width: 755, height: 610)
        case "postcard": return CGRect(x: 778, y: 113, width: 700, height: 595)
        case "window_seat": return CGRect(x: 149, y: 152, width: 607, height: 512)
        case "love_letter": return CGRect(x: 150, y: 134, width: 612, height: 536)
        case "storybook": return CGRect(x: 862, y: 108, width: 648, height: 594)
        case "heart_locket": return CGRect(x: 900, y: 100, width: 634, height: 600)
        default: return CGRect(x: 100, y: 580, width: 1400, height: 190)
        }
    }
}

/// How large the parts of the chat are, before they are made to fit.
private struct Measure: Equatable {
    let name, inset, gap, bubble, round, button, corner, height: CGFloat

    static let usual = Measure(name: 21, inset: 0, gap: 5, bubble: 52, round: 17, button: 26, corner: 13, height: 117)
    /// After the owner's picture of Moonlight: the days next to the name, and a large button.
    static let roomy = Measure(name: 22, inset: 8, gap: 7.5, bubble: 43, round: 13.5, button: 33, corner: 14.5, height: 129)
}

/// What the bubble and the button are made of. The scene shines through a little. On a dark one the button is pink.
private struct Panel {
    let ink, link, fill, line, tap, rim: Color
    /// How much of the button is left once it was used.
    let used: Double

    init(_ ink: Color, fill: Color? = nil, onPaper: Bool = false, bare: Bool) {
        let dark = !bare && ink.isLight, solid = onPaper || fill != nil
        self.ink = ink
        self.fill = bare ? .white.opacity(0.18) : fill ?? .white.opacity(dark ? 0.17 : onPaper ? 0.62 : 0.5)
        line = bare ? .white.opacity(0.22) : dark ? .clear : MolyTokens.heart.opacity(0.24)
        tap = dark ? MolyTokens.candy : bare ? .white.opacity(0.3) : self.fill
        link = bare ? .white : dark ? MolyTokens.plum : MolyTokens.rose
        rim = bare ? .white.opacity(0.4) : dark ? .clear : solid ? MolyTokens.heart.opacity(0.4) : .white.opacity(0.9)
        used = dark ? 0.72 : 0.5
    }
}

/// Behind the words of a small widget, which stand on the partner. It looks like the panel of a wide one, but nothing
/// shines through.
@available(iOS 17, *)
private struct Cloud {
    let base, ink: Color
    let bare: Bool

    func fill(_ shape: some Shape) -> some View {
        shape.fill(bare ? .clear : base)
            .overlay { shape.fill(.white.opacity(bare ? 0.18 : ink.isLight ? 0.04 : 0.5)) }
    }
}

@available(iOS 17, *)
private extension View {
    func bubble(_ panel: Panel, _ tail: Bubble.Tail?, radius: CGFloat) -> some View {
        let shape = Bubble(tail: tail, radius: radius)
        return foregroundStyle(panel.ink).background { shape.fill(panel.fill).overlay { shape.stroke(panel.line, lineWidth: 1) } }
    }
}

/// A speech bubble. Its small tail stands out of it and points at who is talking.
@available(iOS 17, *)
struct Bubble: Shape {
    enum Tail { case left, right, up(CGFloat) }

    let tail: Tail?
    let radius: CGFloat

    func path(in box: CGRect) -> Path {
        let body = Path(roundedRect: box, cornerRadius: min(radius, box.height / 2), style: .continuous)
        guard let tail else { return body }
        // Drawn upwards from a point on the edge, and turned to its side.
        var point = Path()
        point.move(to: CGPoint(x: -9, y: 2))
        point.addLine(to: CGPoint(x: -9, y: 0))
        point.addQuadCurve(to: CGPoint(x: 0, y: -10), control: CGPoint(x: -1.5, y: -1.5))
        point.addQuadCurve(to: CGPoint(x: 9, y: 0), control: CGPoint(x: 1.5, y: -1.5))
        point.addLine(to: CGPoint(x: 9, y: 2))
        point.closeSubpath()
        let y = box.minY + box.height * 0.42
        let turn = switch tail {
        case .up(let at): CGAffineTransform(translationX: box.minX + box.width * at, y: box.minY)
        case .right: CGAffineTransform(translationX: box.maxX, y: y).rotated(by: .pi / 2)
        case .left: CGAffineTransform(translationX: box.minX, y: y).rotated(by: -.pi / 2)
        }
        return body.union(point.applying(turn))
    }
}

/// A small calendar. The phone's own one has lines that are too thin at this size.
private struct CalendarSign: View {
    let size: CGFloat
    let color, paper: Color

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.2).fill(color).frame(width: size, height: size * 0.88).offset(y: size * 0.06)
            HStack(spacing: size * 0.32) {
                ForEach(0 ..< 2, id: \.self) { _ in Capsule().fill(color).frame(width: size * 0.13, height: size * 0.24) }
            }
            .offset(y: -size * 0.42)
            Rectangle().fill(paper).frame(width: size, height: size * 0.08).offset(y: -size * 0.13)
            VStack(spacing: size * 0.1) {
                ForEach(0 ..< 2, id: \.self) { _ in
                    HStack(spacing: size * 0.11) { ForEach(0 ..< 3, id: \.self) { _ in Circle().fill(paper).frame(width: size * 0.14) } }
                }
            }
            .offset(y: size * 0.21)
        }
        .frame(width: size, height: size)
    }
}

/// A few quiet hearts, so that a plain background isn't empty.
private struct Hearts: View {
    let color: Color
    let small: Bool

    /// From the left, from the top, how large, and turned how far.
    private static let wide = [(0.52, 0.17, 0.075, -14.0), (0.60, 0.42, 0.045, 12), (0.95, 0.14, 0.06, 16), (0.575, 0.76, 0.05, -8), (0.955, 0.84, 0.04, -16)]
    private static let square = [(0.88, 0.15, 0.07, 14.0), (0.09, 0.44, 0.05, -14), (0.94, 0.47, 0.04, 12)]

    var body: some View {
        GeometryReader { box in
            ForEach(small ? Self.square : Self.wide, id: \.0) { x, y, side, turn in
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
    func paint(_ design: Design, figure: UIImage?, small: Bool, tint: Palette?, plain: Color?, above end: CGFloat) -> UIImage {
        let spot = small ? design.smaller : design.figure
        return .vivid(size, scale: min(3, 1100 / size.width)) { context in // sharp enough, and small enough for WidgetKit
            let zoom = small ? design.zoom : 1, right = (1600 - left) * sx
            let scene = CGRect(x: right - 1600 * sx * zoom, y: size.height * (1 - zoom), width: 1600 * sx * zoom, height: size.height * zoom)
            if let plain {
                UIColor(plain).setFill()
                context.fill(CGRect(origin: .zero, size: size))
            } else {
                layer("\(design.id)_back", tint)?.draw(in: scene)
            }
            if let figure {
                let side = spot.size * min(sx, sy)
                // The feet are at 960 of 1024 in every character picture.
                let place = CGRect(x: x(spot.centreX) - side / 2, y: spot.feetY * sy - side * 960 / 1024, width: side, height: side)
                context.saveGState()
                context.clip(to: CGRect(x: 0, y: 0, width: size.width, height: min(plain == nil ? design.clip * sy : end, end)))
                figure.draw(in: place)
                context.restoreGState()
            }
            if plain == nil, design.front { layer("\(design.id)_front", tint)?.draw(in: scene) }
        }
    }

    /// Keeps how light every spot is, and how see-through, and gives it the hue of the palette.
    /// Most widget colours are so pale that a painting would turn grey. This has the same hue and is a little livelier, and
    /// the strong ones are a little calmer. How light it is doesn't matter to the blend. Flutter and Android use the same
    /// numbers.
    private static func lively(_ color: Color) -> UIColor {
        var (r, g, b, a) = (CGFloat(0), CGFloat(0), CGFloat(0), CGFloat(0))
        UIColor(color).getRed(&r, green: &g, blue: &b, alpha: &a)
        let light = 0.3 * r + 0.59 * g + 0.11 * b
        let lively = 0.8 + 0.1 / max(0.05, max(r, g, b) - min(r, g, b))
        func stronger(_ channel: CGFloat) -> CGFloat { 0.5 + (channel - light) * lively }
        return UIColor(red: stronger(r), green: stronger(g), blue: stronger(b), alpha: 1)
    }

    private func layer(_ name: String, _ tint: Palette?) -> UIImage? {
        guard let image = UIImage(named: "widget_\(name)", in: Words.bundle, with: nil) else { return nil }
        guard let tint else { return image }
        return .vivid(image.size, scale: image.scale) { context in
            let all = CGRect(origin: .zero, size: image.size)
            image.draw(in: all)
            Self.lively(tint.widget).setFill()
            context.setBlendMode(.color)
            context.fill(all)
            context.setBlendMode(.normal)
            image.draw(in: all, blendMode: .destinationIn, alpha: 1)
        }
    }
}

private extension UIImage {
    /// Draws in the full range of the iPhone's screen (Display P3). The usual renderer would cut off the strongest pinks, or
    /// take twice the memory, of which WidgetKit has little.
    static func vivid(_ size: CGSize, scale: CGFloat, draw: (CGContext) -> Void) -> UIImage {
        let wide = Int((size.width * scale).rounded()), high = Int((size.height * scale).rounded())
        guard let range = CGColorSpace(name: CGColorSpace.displayP3),
              let context = CGContext(data: nil, width: wide, height: high, bitsPerComponent: 8, bytesPerRow: 0, space: range,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)
        else { return UIImage() }
        context.translateBy(x: 0, y: CGFloat(high))
        context.scaleBy(x: scale, y: -scale)
        UIGraphicsPushContext(context)
        draw(context)
        UIGraphicsPopContext()
        return context.makeImage().map { UIImage(cgImage: $0, scale: scale, orientation: .up) } ?? UIImage()
    }
}

@available(iOS 17, *)
private extension Image {
    /// Otherwise a tinted Home Screen turns the whole picture into one light shape.
    @ViewBuilder var keepingColors: some View {
        if #available(iOS 18, *) { resizable().widgetAccentedRenderingMode(.fullColor) } else { resizable() }
    }
}
