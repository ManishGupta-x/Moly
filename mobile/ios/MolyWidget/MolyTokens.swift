// GENERATED from theme.json by design-system/scripts/generate.mjs. Do not edit.
import SwiftUI

struct Palette {
    let level: Int
    let widget, onWidget: Color
}

/// Where things go on a widget, in pixels of a 1600 x 800 picture. `ink` is nil when the palette decides.
struct Design {
    let id: String
    let level: Int
    let fallback: String
    let figure: (centreX: CGFloat, feetY: CGFloat, size: CGFloat)
    let text: CGRect
    let smallX: CGFloat
    let ink: Color?
    let clip: CGFloat
    let resting: String
    let centered, flat, front: Bool
}

enum MolyTokens {
    static let palettes: [String: Palette] = [
        "blush": Palette(level: 0, widget: Color(.displayP3, red: 1.0000, green: 0.7294, blue: 0.8078), onWidget: Color(red: 0.3098, green: 0.0627, blue: 0.1765)),
        "lavender": Palette(level: 0, widget: Color(.displayP3, red: 0.9098, green: 0.7529, blue: 1.0000), onWidget: Color(red: 0.1765, green: 0.0863, blue: 0.2588)),
        "sage": Palette(level: 0, widget: Color(.displayP3, red: 0.6824, green: 0.9020, blue: 0.7294), onWidget: Color(red: 0.0157, green: 0.1843, blue: 0.1176)),
        "midnight": Palette(level: 0, widget: Color(.displayP3, red: 0.1216, green: 0.0902, blue: 0.1882), onWidget: Color(red: 0.9647, green: 0.8980, blue: 1.0000)),
        "picnic": Palette(level: 1, widget: Color(.displayP3, red: 1.0000, green: 0.7608, blue: 0.6196), onWidget: Color(red: 0.2824, green: 0.0784, blue: 0.0275)),
        "cafe": Palette(level: 1, widget: Color(.displayP3, red: 0.6745, green: 0.8549, blue: 0.9412), onWidget: Color(red: 0.0392, green: 0.1529, blue: 0.2157)),
        "rose": Palette(level: 1, widget: Color(.displayP3, red: 1.0000, green: 0.6824, blue: 0.8392), onWidget: Color(red: 0.2941, green: 0.0118, blue: 0.1451)),
        "starglow": Palette(level: 1, widget: Color(.displayP3, red: 0.0784, green: 0.1137, blue: 0.2392), onWidget: Color(red: 0.9490, green: 0.9255, blue: 0.8706)),
        "cherry": Palette(level: 2, widget: Color(.displayP3, red: 1.0000, green: 0.7490, blue: 0.8431), onWidget: Color(red: 0.2706, green: 0.0588, blue: 0.1569)),
        "ocean": Palette(level: 2, widget: Color(.displayP3, red: 0.5961, green: 0.8863, blue: 0.8863), onWidget: Color(red: 0.0000, green: 0.1686, blue: 0.1922)),
        "autumn": Palette(level: 2, widget: Color(.displayP3, red: 1.0000, green: 0.7725, blue: 0.5529), onWidget: Color(red: 0.2392, green: 0.0902, blue: 0.0235)),
        "winter": Palette(level: 2, widget: Color(.displayP3, red: 0.0706, green: 0.1412, blue: 0.2314), onWidget: Color(red: 0.8784, green: 0.9412, blue: 1.0000)),
    ]
    static let momentPalettes = ["AWAKE": "blush", "MISSING_YOU": "blush", "NEED_HUG": "blush", "SLEEPING": "midnight", "FOCUSING": "midnight", "BUSY": "lavender", "IN_MEETING": "lavender", "STUDYING": "lavender", "FREE_FOR_CALL": "sage", "ON_MY_WAY": "sage", "TRAVELLING": "sage", "TAKING_BREAK": "sage", "THINKING_OF_YOU": "blush", "LOVE_YOU": "blush", "EATING": "sage", "WORKING_OUT": "sage", "WATCHING": "lavender", "UNWELL": "lavender", "GAMING": "lavender", "OWN": "blush"]
    static let designs: [Design] = [
        Design(id: "pink_heart", level: 0, fallback: "pink_heart", figure: (1180, 745, 770), text: CGRect(x: 100, y: 80, width: 660, height: 640), smallX: 780, ink: Color(red: 0.2902, green: 0.1255, blue: 0.2118), clip: 800, resting: "heart_hug", centered: false, flat: false, front: false),
        Design(id: "moonlight", level: 0, fallback: "moonlight", figure: (465, 715, 716), text: CGRect(x: 900, y: 80, width: 600, height: 640), smallX: 70, ink: Color(red: 1.0000, green: 1.0000, blue: 1.0000), clip: 800, resting: "phone", centered: false, flat: false, front: true),
        Design(id: "bloom", level: 0, fallback: "bloom", figure: (800, 625, 500), text: CGRect(x: 250, y: 620, width: 1100, height: 170), smallX: 400, ink: Color(red: 0.2902, green: 0.1255, blue: 0.2118), clip: 560, resting: "neutral", centered: true, flat: false, front: true),
        Design(id: "postcard", level: 0, fallback: "postcard", figure: (420, 650, 580), text: CGRect(x: 800, y: 100, width: 690, height: 600), smallX: 60, ink: Color(red: 0.1608, green: 0.1451, blue: 0.0980), clip: 800, resting: "neutral", centered: false, flat: false, front: false),
        Design(id: "simple", level: 0, fallback: "simple", figure: (1210, 742, 730), text: CGRect(x: 90, y: 70, width: 780, height: 660), smallX: 800, ink: nil, clip: 800, resting: "neutral", centered: false, flat: true, front: false),
        Design(id: "window_seat", level: 1, fallback: "pink_heart", figure: (1180, 740, 740), text: CGRect(x: 150, y: 170, width: 610, height: 470), smallX: 780, ink: Color(red: 0.1608, green: 0.1451, blue: 0.0980), clip: 800, resting: "neutral", centered: false, flat: false, front: true),
        Design(id: "love_letter", level: 1, fallback: "postcard", figure: (1180, 740, 680), text: CGRect(x: 150, y: 150, width: 610, height: 500), smallX: 780, ink: Color(red: 0.1608, green: 0.1451, blue: 0.0980), clip: 800, resting: "neutral", centered: false, flat: false, front: true),
        Design(id: "storybook", level: 2, fallback: "postcard", figure: (450, 690, 600), text: CGRect(x: 870, y: 140, width: 570, height: 500), smallX: 60, ink: Color(red: 0.1608, green: 0.1451, blue: 0.0980), clip: 800, resting: "neutral", centered: false, flat: false, front: false),
        Design(id: "heart_locket", level: 2, fallback: "moonlight", figure: (450, 720, 680), text: CGRect(x: 850, y: 90, width: 640, height: 620), smallX: 60, ink: Color(red: 1.0000, green: 1.0000, blue: 1.0000), clip: 800, resting: "neutral", centered: false, flat: false, front: true),
        Design(id: "night_garden", level: 2, fallback: "moonlight", figure: (800, 620, 600), text: CGRect(x: 250, y: 620, width: 1100, height: 170), smallX: 400, ink: Color(red: 1.0000, green: 1.0000, blue: 1.0000), clip: 800, resting: "neutral", centered: true, flat: false, front: false),
    ]

    static let fontFamily = "Baloo 2"
}
