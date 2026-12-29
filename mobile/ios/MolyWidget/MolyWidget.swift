import SwiftUI
import WidgetKit

@main
struct MolyWidgets: WidgetBundle {
    var body: some Widget { MolyWidget() }
}

/// The partner's postcard. It never claims to be live: there is always a time next to it.
struct MolyWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "MolyWidget", provider: Provider()) { CardView(card: $0) }
            .configurationDisplayName("Moly")
            .description("widget_description")
            .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular])
    }
}

struct Card: TimelineEntry {
    let date: Date
    var name = ""
    var what: LocalizedStringKey = "widget_open"
    var time: Text?
    var art: UIImage?
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> Card { Card(date: .now) }

    func getSnapshot(in context: Context, completion: @escaping (Card) -> Void) { completion(card(at: .now)) }

    /// iOS decides when this runs and how often (a daily budget), so no delivery time is promised anywhere.
    func getTimeline(in context: Context, completion: @escaping (Timeline<Card>) -> Void) {
        Task {
            let store = WidgetStore()
            await store.refresh()
            var entries = [card(at: .now)]
            // The ended moment leaves by itself, without another refresh or a connection.
            if let end = expiry(store), end > .now { entries.append(card(at: end)) }
            completion(Timeline(entries: entries, policy: .after(.now.addingTimeInterval(30 * 60))))
        }
    }

    /// The end of the current moment by this phone's clock.
    private func expiry(_ store: WidgetStore) -> Date? {
        guard let snapshot = store.snapshot, let status = snapshot.partner.status else { return nil }
        return status.expiresAt.addingTimeInterval(store.savedAt.timeIntervalSince(snapshot.serverTime))
    }

    private func card(at date: Date) -> Card {
        let store = WidgetStore()
        if store.hidden { return Card(date: date, what: "Moly") }
        guard let snapshot = store.snapshot else { return Card(date: date) }
        let partner = snapshot.partner
        let status = expiry(store).map { $0 > date } == true ? partner.status : nil
        // Unknown kinds come from a newer app and are shown neutrally.
        let known: [String: LocalizedStringKey] = [
            "AWAKE": "status_awake", "SLEEPING": "status_sleeping", "BUSY": "status_busy",
            "MISSING_YOU": "status_missing_you", "FREE_FOR_CALL": "status_free_for_call",
        ]
        let time: Text
        switch status?.kind {
        case nil: time = Text("updated_at \(clock(store.savedAt))")
        case "FREE_FOR_CALL": time = Text("free_until \(clock(status!.expiresAt))")
        default: time = Text("shared_at \(clock(status!.createdAt))")
        }
        let pose = status.flatMap { known[$0.kind] == nil ? nil : $0.kind.lowercased() } ?? "neutral"
        return Card(
            date: date,
            name: partner.nickname,
            what: status.map { known[$0.kind] ?? "status_unknown" } ?? "status_none",
            time: time,
            art: UIImage(contentsOfFile: store.artDirectory.appendingPathComponent("\(partner.lookKey)/\(pose).png").path)
        )
    }

    /// `10:42` today, with the weekday otherwise, in this phone's time zone and clock style.
    private func clock(_ date: Date) -> String {
        Calendar.current.isDateInToday(date)
            ? date.formatted(date: .omitted, time: .shortened)
            : date.formatted(.dateTime.weekday(.abbreviated).hour().minute())
    }
}

struct CardView: View {
    let card: Card
    @Environment(\.widgetFamily) private var family

    var body: some View {
        content
            .widgetURL(URL(string: "moly://app/home/partner"))
            .privacySensitive() // hidden on a locked screen when the owner has asked iOS for that
            .accessibilityElement(children: .combine)
            .modifier(Postcard())
    }

    @ViewBuilder private var content: some View {
        switch family {
        case .accessoryRectangular:
            VStack(alignment: .leading) { words }
        case .systemMedium:
            HStack {
                VStack(alignment: .leading, spacing: MolyTokens.spaceXs) { words }
                Spacer()
                picture
            }
        default:
            VStack(spacing: MolyTokens.spaceXs) {
                picture
                Text(card.what).font(baloo(MolyTokens.metadataSize)).bold().lineLimit(1).minimumScaleFactor(0.8)
                card.time?.font(baloo(MolyTokens.metadataSize)).lineLimit(1).minimumScaleFactor(0.7)
            }
        }
    }

    @ViewBuilder private var words: some View {
        if !card.name.isEmpty {
            Text("\(card.name) ♡").font(baloo(MolyTokens.signatureSize)).bold().foregroundColor(MolyTokens.primary).lineLimit(1)
        }
        Text(card.what).font(baloo(MolyTokens.bodySize)).bold().lineLimit(2)
        card.time?.font(baloo(MolyTokens.metadataSize)).lineLimit(1).minimumScaleFactor(0.7)
    }

    private var picture: some View {
        (card.art.map(Image.init(uiImage:)) ?? Image("widget_neutral")).resizable().scaledToFit().accessibilityHidden(true)
    }

    private func baloo(_ size: CGFloat) -> Font { .custom(MolyTokens.fontFamily, size: size) }
}

private struct Postcard: ViewModifier {
    func body(content: Content) -> some View {
        let words = content.foregroundColor(MolyTokens.onPostcard)
        if #available(iOS 17, *) {
            words.containerBackground(MolyTokens.postcard, for: .widget)
        } else {
            words.padding().frame(maxWidth: .infinity, maxHeight: .infinity).background(MolyTokens.postcard)
        }
    }
}
