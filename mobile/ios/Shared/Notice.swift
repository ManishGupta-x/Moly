import UIKit
import UserNotifications

/// The words of a notification. The server and Apple only know that there is something: this phone finds out what, and
/// says so only if its owner wants that.
struct Notice: Equatable {
    /// The partner's nickname, or nil where the phone itself writes "Moly".
    var title: String?
    var body: String
    /// The partner, as they feel.
    var picture: URL?

    /// What is meant for the partner and not only about the day, and the pose that goes with it. Same as CLOSE and
    /// InteractionKind on the server, and as the widget's poses.
    static let moments = [
        "MISSING_YOU": "missing_you", "NEED_HUG": "need_hug", "THINKING_OF_YOU": "missing_you", "LOVE_YOU": "heart_hug",
        "FREE_FOR_CALL": "free_for_call", "UNWELL": "need_hug",
    ]
    static let gestures = [
        "HUG": "heart_hug", "KISS": "heart_hug", "MISS_YOU_TOO": "heart_hug", "HI": "awake", "FREE_NOW": "awake", "BUSY_NOW": "busy",
    ]

    /// Names nobody and nothing. It is what everybody gets who didn't ask for more, and whoever has no connection.
    static func plain(_ words: Bundle) -> Notice { Notice(body: words.localizedString(forKey: "notice_news", value: nil, table: nil)) }

    /// `fresh` says that the snapshot has just come from the server. An old one could tell of an old hug.
    init(_ store: WidgetStore, fresh: Bool, in bundle: Bundle = .main) {
        let words = Self.words(in: bundle, store.display.language)
        self = Self.plain(words)
        guard fresh, store.noticeDetail, !store.hidden, let snapshot = store.snapshot, let news = Self.newest(snapshot) else { return }
        title = snapshot.partner.nickname
        body = words.localizedString(forKey: "say_" + news.kind.lowercased(), value: nil, table: nil)
        let drawn = store.artDirectory.appendingPathComponent("\(snapshot.partner.lookKey)/\(news.pose).png")
        picture = FileManager.default.fileExists(atPath: drawn.path) ? drawn : nil
    }

    private init(body: String) { self.body = body }

    /// The last thing that was worth a notification and still holds. All times are the server's, and so is the clock.
    private static func newest(_ snapshot: Snapshot) -> (kind: String, pose: String, at: Date)? {
        let moment = snapshot.partner.status.flatMap { now in now.expiresAt > snapshot.serverTime ? moments[now.kind].map { (now.kind, $0, now.createdAt) } : nil }
        let gesture = snapshot.reaction.flatMap { now in now.expiresAt > snapshot.serverTime ? gestures[now.kind].map { (now.kind, $0, now.createdAt) } : nil }
        return [moment, gesture].compactMap { $0 }.max { $0.2 < $1.2 }
    }

    /// The page that shows what somebody was notified of: the partner with their moment, or Home with the hug.
    static func page(_ store: WidgetStore) -> String {
        store.snapshot.flatMap(newest).map { gestures[$0.kind] == nil } == true ? "/home/partner" : "/home"
    }

    func write(into content: UNMutableNotificationContent) {
        content.title = title ?? ""
        content.body = body
        content.attachments = picture.flatMap(Self.portrait).map { [$0] } ?? []
    }

    /// Head and shoulders on soft pink: next to the words there is only room for a small square. iOS takes the file away.
    private static func portrait(_ picture: URL) -> UNNotificationAttachment? {
        guard let partner = UIImage(contentsOfFile: picture.path) else { return nil }
        let format = UIGraphicsImageRendererFormat()
        (format.scale, format.opaque) = (1, true)
        let tile = UIGraphicsImageRenderer(size: CGSize(width: 240, height: 240), format: format).jpegData(withCompressionQuality: 0.9) { canvas in
            UIColor(displayP3Red: 1, green: 0.784, blue: 0.867, alpha: 1).setFill()
            canvas.fill(CGRect(x: 0, y: 0, width: 240, height: 240))
            partner.draw(in: CGRect(x: -52, y: 4, width: 344, height: 344))
        }
        let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".jpg")
        try? tile.write(to: file)
        return try? UNNotificationAttachment(identifier: "partner", url: file)
    }

    /// In the language that was chosen in Moly, or else in the phone's.
    private static func words(in bundle: Bundle, _ language: String?) -> Bundle {
        language.flatMap { bundle.path(forResource: $0 == "zh" ? "zh-Hans" : $0, ofType: "lproj") }.flatMap(Bundle.init(path:)) ?? bundle
    }
}
