import AppIntents
import SwiftUI
import WidgetKit

@main
struct MolyWidgets: WidgetBundle {
    var body: some Widget { MolyWidget() }
}

/// The partner on the Home Screen. It never claims to be live: there is always an age next to a moment.
struct MolyWidget: Widget {
    var body: some WidgetConfiguration {
        if #available(iOS 26, *) { return card.pushHandler(NewsHandler.self) } else { return card }
    }

    private var card: some WidgetConfiguration {
        AppIntentConfiguration(kind: "MolyWidget", intent: LookIntent.self, provider: Provider()) { WidgetView(card: $0) }
            .configurationDisplayName("Moly")
            .description("widget_description")
            .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular])
            .contentMarginsDisabled()
    }
}

/// Lets the server tell the widget itself that there is news. iOS then asks for a new timeline, which fetches it.
/// Moly passes the address on when it is opened, because the widget's own key can only read.
@available(iOS 26, *)
struct NewsHandler: WidgetPushHandler {
    func pushTokenDidChange(_ pushInfo: WidgetPushInfo, widgets: [WidgetInfo]) {}
}

/// What "Edit Widget" offers. Every widget keeps its own answers.
struct LookIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource { "Look" }
    static var description: IntentDescription { "Choose a design and colors for this widget." }

    @Parameter(title: "Design", default: .chosen) var design: DesignChoice
    @Parameter(title: "Color", default: .signature) var color: ColorChoice
    @Parameter(title: "Show nickname", default: true) var showName: Bool
    @Parameter(title: "Show anniversary", default: true) var showDays: Bool
    @Parameter(title: "Less decoration", default: false) var calm: Bool

    static var parameterSummary: some ParameterSummary {
        When(\LookIntent.$design, .equalTo, DesignChoice.chosen) {
            Summary { \LookIntent.$design }
        } otherwise: {
            Summary {
                \LookIntent.$design
                \LookIntent.$color
                \LookIntent.$showName
                \LookIntent.$showDays
                \LookIntent.$calm
            }
        }
    }

    func look(_ store: WidgetStore) -> WidgetLook {
        design == .chosen ? store.look : WidgetLook(design: design.rawValue, color: color.rawValue, showName: showName, showDays: showDays, calm: calm)
    }
}

struct Provider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> Card { Card(date: .now) }

    func snapshot(for configuration: LookIntent, in context: Context) async -> Card {
        let store = WidgetStore()
        return store.card(at: .now, look: configuration.look(store))
    }

    /// iOS decides when this runs and how often (a daily budget), so no delivery time is promised anywhere.
    func timeline(for configuration: LookIntent, in context: Context) async -> Timeline<Card> {
        let store = WidgetStore()
        let hadPartner = store.snapshot != nil
        await store.refresh()
        // This widget has just learnt that the pair is over. The others would show the partner until their own turn.
        // It happens once: from now on there is nobody to forget.
        if hadPartner, store.snapshot == nil { WidgetCenter.shared.reloadAllTimelines() }
        let now = Date.now
        // An ended moment leaves by itself, without another refresh or a connection.
        let entries = ([now] + store.changes(after: now)).map { store.card(at: $0, look: configuration.look(store)) }
        return Timeline(entries: entries, policy: .after(now.addingTimeInterval(30 * 60)))
    }
}

struct WidgetView: View {
    let card: Card
    @Environment(\.widgetFamily) private var family
    @Environment(\.widgetRenderingMode) private var mode

    var body: some View {
        Group {
            if family == .accessoryRectangular {
                lockScreen
            } else {
                CardView(card: card, small: family == .systemSmall, bare: mode != .fullColor)
            }
        }
        .widgetURL(URL(string: "moly://app/home/partner"))
        .privacySensitive() // hidden on a locked screen when the owner has asked iOS for that
        .containerBackground(MolyTokens.palettes["blush"]!.widget, for: .widget)
    }

    private var lockScreen: some View {
        let words = Words(card)
        return VStack(alignment: .leading, spacing: 0) {
            if card.hidden {
                (Text(verbatim: "Moly ") + Text(Image(systemName: "heart.fill"))).font(.headline)
            } else {
                if let name = words.name {
                    (Text(verbatim: "\(name) ") + Text(Image(systemName: "heart.fill")) + (words.short.map { Text(verbatim: " ") + $0 } ?? Text(verbatim: "")))
                        .font(.headline)
                }
                words.what.font(words.name == nil ? .headline : .body)
                words.until?.font(.caption)
                if words.until == nil, let shared = words.shared { Words.ago(shared).font(.caption) }
            }
        }
        .lineLimit(1).minimumScaleFactor(0.7)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .environment(\.locale, card.display.locale)
    }
}
