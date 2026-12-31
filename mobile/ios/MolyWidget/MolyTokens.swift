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
        "blush": Palette(level: 0, widget: Color(red: 1.0000, green: 0.7961, blue: 0.8431), onWidget: Color(red: 0.3294, green: 0.1373, blue: 0.2235)),
        "lavender": Palette(level: 0, widget: Color(red: 0.9098, green: 0.8118, blue: 1.0000), onWidget: Color(red: 0.2078, green: 0.1373, blue: 0.3098)),
        "sage": Palette(level: 0, widget: Color(red: 0.7647, green: 0.9098, blue: 0.7843), onWidget: Color(red: 0.1216, green: 0.2275, blue: 0.1686)),
        "midnight": Palette(level: 0, widget: Color(red: 0.1608, green: 0.1255, blue: 0.2392), onWidget: Color(red: 0.9569, green: 0.9255, blue: 1.0000)),
        "picnic": Palette(level: 1, widget: Color(red: 1.0000, green: 0.8118, blue: 0.6980), onWidget: Color(red: 0.3059, green: 0.1412, blue: 0.0706)),
        "cafe": Palette(level: 1, widget: Color(red: 0.7569, green: 0.8784, blue: 0.9451), onWidget: Color(red: 0.1137, green: 0.1961, blue: 0.2667)),
        "rose": Palette(level: 1, widget: Color(red: 1.0000, green: 0.7647, blue: 0.8627), onWidget: Color(red: 0.3098, green: 0.0941, blue: 0.1882)),
        "starglow": Palette(level: 1, widget: Color(red: 0.1137, green: 0.1569, blue: 0.2980), onWidget: Color(red: 0.9529, green: 0.9412, blue: 0.9020)),
        "cherry": Palette(level: 2, widget: Color(red: 1.0000, green: 0.8078, blue: 0.8706), onWidget: Color(red: 0.2941, green: 0.1216, blue: 0.2000)),
        "ocean": Palette(level: 2, widget: Color(red: 0.7059, green: 0.9020, blue: 0.9020), onWidget: Color(red: 0.0706, green: 0.2118, blue: 0.2431)),
        "autumn": Palette(level: 2, widget: Color(red: 1.0000, green: 0.8235, blue: 0.6471), onWidget: Color(red: 0.2667, green: 0.1412, blue: 0.0588)),
        "winter": Palette(level: 2, widget: Color(red: 0.1098, green: 0.1882, blue: 0.2902), onWidget: Color(red: 0.9176, green: 0.9490, blue: 1.0000)),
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
