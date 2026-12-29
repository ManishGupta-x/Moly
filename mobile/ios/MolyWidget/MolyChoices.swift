// GENERATED from theme.json by design-system/scripts/generate.mjs. Do not edit.
import AppIntents

enum DesignChoice: String, AppEnum {
    case chosen, pink_heart, moonlight, bloom, postcard, simple, window_seat, love_letter, storybook, heart_locket, night_garden

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Design"
    static let caseDisplayRepresentations: [DesignChoice: DisplayRepresentation] = [
        .chosen: "As chosen in Moly",
        .pink_heart: "Pink Heart",
        .moonlight: "Moonlight",
        .bloom: "Bloom",
        .postcard: "Postcard",
        .simple: "Simple",
        .window_seat: DisplayRepresentation(title: "Window Seat", subtitle: "Smitten"),
        .love_letter: DisplayRepresentation(title: "Love Letter", subtitle: "Smitten"),
        .storybook: DisplayRepresentation(title: "Storybook", subtitle: "Devoted"),
        .heart_locket: DisplayRepresentation(title: "Heart Locket", subtitle: "Devoted"),
        .night_garden: DisplayRepresentation(title: "Night Garden", subtitle: "Devoted"),
    ]
}

enum ColorChoice: String, AppEnum {
    case signature, app, moment, blush, lavender, sage, midnight, picnic, cafe, rose, starglow, cherry, ocean, autumn, winter

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Color"
    static let caseDisplayRepresentations: [ColorChoice: DisplayRepresentation] = [
        .signature: "Original",
        .app: "Match my app",
        .moment: "Match moment",
        .blush: "Blush",
        .lavender: "Lavender",
        .sage: "Sage",
        .midnight: "Midnight",
        .picnic: DisplayRepresentation(title: "Peach Picnic", subtitle: "Smitten"),
        .cafe: DisplayRepresentation(title: "Rainy Café", subtitle: "Smitten"),
        .rose: DisplayRepresentation(title: "Rose Garden", subtitle: "Smitten"),
        .starglow: DisplayRepresentation(title: "Starglow", subtitle: "Smitten"),
        .cherry: DisplayRepresentation(title: "Cherry Blossom", subtitle: "Devoted"),
        .ocean: DisplayRepresentation(title: "Ocean Breeze", subtitle: "Devoted"),
        .autumn: DisplayRepresentation(title: "Autumn Letters", subtitle: "Devoted"),
        .winter: DisplayRepresentation(title: "Winter Glow", subtitle: "Devoted"),
    ]
}
