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
            status: status.flatMap { $0.expiresAt > date ? $0 : nil }, art: artDirectory
        )
    }

    /// When a widget changes without any news: a moment or a plan ends, or the app's colours follow their timetable.
    func changes(after date: Date) -> [Date] {
        let end = snapshot.flatMap { snapshot in
            snapshot.partner.status.map { $0.expiresAt - snapshot.serverTime.timeIntervalSince(savedAt) }
        }
        return ([end].compactMap { $0 } + display.changes(after: date)).filter { $0 > date }.sorted()
    }
}

/// The words of a widget, in the widget's own languages.
struct Words {
    let name: String?
    let what: Text
    let until: Text?
    let shared: Date?
    let spoken: Text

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

    init(_ card: Card) {
        let status = card.status
        let key: LocalizedStringKey = card.partner == nil ? "widget_open" : status.map { Self.kinds[$0.kind] ?? "status_unknown" } ?? "status_none"
        name = card.look.showName ? card.partner?.nickname : nil
        what = Text(key, bundle: Self.bundle)
        until = status.flatMap { Self.withEnd.contains($0.kind) ? Text("until \(Self.clock($0.expiresAt))", bundle: Self.bundle) : nil }
        shared = status?.createdAt
        let since = status.map { Text("shared_at \(Self.clock($0.createdAt))", bundle: Self.bundle) }
        let parts = [name.map { Text(verbatim: $0) }, what, until, since].compactMap { $0 }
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
                .hidden().overlay { ago(shared).multilineTextAlignment(.center).minimumScaleFactor(0.7) }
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
        let left = small ? 8 : max(place.x(design.text.minX), 20)
        let right = small ? size.width - 8 : min(place.x(design.text.maxX), size.width - 16)
        return ZStack(alignment: .topLeading) {
            Image(uiImage: autoreleasepool { // one timeline draws several cards, and iOS gives a widget little memory
                place.paint(design, figure: figure(partner, design), tint: tint, plain: plain ? (bare ? Color.clear : palette.widget) : nil)
            })
                .keepingColors
            if captioned {
                caption(words, k).padding(.horizontal, 10).padding(.vertical, 5).frame(maxWidth: .infinity)
                    .background(palette.widget.opacity(bare ? 0 : 0.93), in: RoundedRectangle(cornerRadius: 18))
                    .padding(8).frame(width: size.width, height: size.height, alignment: .bottom)
            } else {
                Group { if design.centered { centred(words, k) } else { beside(words, k, divider: design.divider && !plain, ink) } }
                    .frame(width: right - left, height: design.text.height * place.sy, alignment: design.centered ? .center : .leading)
                    .offset(x: left, y: design.text.minY * place.sy)
            }
        }
        .foregroundStyle(ink)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(words.spoken)
    }

    // MARK: words. Large text first drops the ornament, then the name, and only then gets smaller.

    private func beside(_ w: Words, _ k: CGFloat, divider: Bool, _ ink: Color) -> some View {
        func lines(name: Bool, divider: Bool) -> some View {
            VStack(alignment: .leading, spacing: 4) {
                if name { Text(verbatim: "\(w.name ?? "Moly") ♡").font(baloo(13 * k, .semibold)).lineLimit(1) }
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

    private func centred(_ w: Words, _ k: CGFloat) -> some View {
        VStack(spacing: 0) {
            ViewThatFits(in: .horizontal) {
                if let name = w.name, w.shared != nil, !small { Text(verbatim: "\(name) · ") + w.what }
                w.what
            }
            .font(baloo(14 * k, .bold)).lineLimit(1)
            if small { w.until?.font(baloo(11 * k, .medium)).lineLimit(1) }
            if let shared = w.shared { age(shared, until: small ? nil : w.until).font(baloo(12 * k, .medium)).lineLimit(1) }
        }
        .minimumScaleFactor(0.5).multilineTextAlignment(.center)
    }

    private func age(_ shared: Date, until: Text?) -> Text {
        guard let until else { return Words.ago(shared) }
        return Words.ago(shared) + Text(verbatim: " · ") + until
    }

    private func caption(_ w: Words, _ k: CGFloat) -> some View {
        VStack(spacing: 0) {
            w.what.font(baloo(13 * k, .bold))
            (w.until ?? w.name.map { Text(verbatim: $0) })?.font(baloo(11 * k, .medium))
            if let shared = w.shared { Words.ago(shared).font(baloo(11 * k, .medium)) }
        }
        .lineLimit(1).minimumScaleFactor(0.6).multilineTextAlignment(.center)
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
