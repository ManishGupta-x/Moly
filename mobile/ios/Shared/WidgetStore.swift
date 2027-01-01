import Foundation
import Security

/// What the partner shared, reduced to what a home screen may show. Written by the app and by the widget's own refresh.
struct Snapshot: Codable {
    struct Partner: Codable {
        let nickname: String
        let look: [String: String]
        let status: Status?

        /// Names the folder with this look's pictures. Same rule as Look.key in Dart.
        var lookKey: String {
            look.sorted { $0.key < $1.key }.map { $0.value.filter { $0.isLetter || $0.isNumber } }.joined(separator: "-")
        }
    }

    struct Status: Codable {
        let kind: String
        let createdAt: Date
        let expiresAt: Date
        /// Only with a moment that the partner named themself: its name, and the name of a drawing or an emoji.
        var title: String?
        var sign: String?

        /// Whether the partner chose an emoji. Otherwise the sign is the name of one of Moly's drawings.
        var emoji: String? { sign.flatMap { $0.isEmpty || $0.contains { ("a"..."z").contains($0) } ? nil : $0 } }
    }

    /// A small gesture from the partner, like a hug.
    struct Reaction: Codable {
        let kind: String
        let createdAt: Date
        let expiresAt: Date
        var id: String?
    }

    let pairId: String
    let revision: Int
    let serverTime: Date
    /// `2024-12-28`, the day the two count from. Nil while neither has entered one.
    let togetherSince: String?
    let partner: Partner
    let reaction: Reaction?
    /// Whether the button works right now. Only the server's own answer to the widget says so: not one that doesn't know
    /// buttons on widgets yet, and not while this person has paused sharing.
    let canSend: Bool?

    /// The server sends 6 or 9 decimals, which the built-in ISO 8601 strategy refuses.
    static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            let text = try decoder.singleValueContainer().decode(String.self)
            let whole = text.replacingOccurrences(of: #"\.\d+"#, with: "", options: .regularExpression)
            guard let date = ISO8601DateFormatter().date(from: whole) else {
                throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath, debugDescription: "not a date"))
            }
            return date
        }
        return decoder
    }()
}

/// How long the two have been together: full years, and the days since their last anniversary. Who began on a 29 February
/// has it on 1 March in the years between. Same as Together in Dart.
struct Together: Equatable {
    let years, days: Int

    init?(since: String?, on date: Date, zone: TimeZone = .current) {
        guard let from = since?.split(separator: "-").compactMap({ Int($0) }), from.count == 3 else { return nil }
        // Days are counted without a time zone, or one of them would be an hour short each spring.
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        let today = calendar.dateComponents([.year, .month, .day], from: date)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        func day(_ year: Int, _ month: Int, _ day: Int) -> Date { calendar.date(from: DateComponents(year: year, month: month, day: day))! }
        let now = day(today.year!, today.month!, today.day!)
        guard now > day(from[0], from[1], from[2]) else { // where the partner is it may already be tomorrow
            (years, days) = (0, 0)
            return
        }
        let passed = (today.month!, today.day!) >= (from[1], from[2])
        years = today.year! - from[0] - (passed ? 0 : 1)
        days = calendar.dateComponents([.day], from: day(from[0] + years, from[1], from[2]), to: now).day!
    }
}

/// The last gesture that was sent from a widget of this phone, or that didn't get through.
struct Sent: Codable, Equatable {
    let kind: String
    let at: Date
    let arrived: Bool

    /// How long the button says so before it offers the next one.
    var end: Date { at + (arrived ? 10 * 60 : 60) }
}

/// How a widget looks. Same fields as WidgetLook in Dart.
struct WidgetLook: Codable, Equatable {
    var design = "pink_heart"
    /// signature, app, moment, or the id of a palette.
    var color = "signature"
    var showName = true
    /// How long the two have been together, on a wide widget.
    var showDays = true
    var calm = false
}

extension WidgetLook {
    /// What an older version of Moly has saved lacks the newer choices. It is still what somebody chose.
    init(from decoder: Decoder) throws {
        let saved = try decoder.container(keyedBy: CodingKeys.self), usual = WidgetLook()
        self.init(
            design: try saved.decodeIfPresent(String.self, forKey: .design) ?? usual.design,
            color: try saved.decodeIfPresent(String.self, forKey: .color) ?? usual.color,
            showName: try saved.decodeIfPresent(Bool.self, forKey: .showName) ?? usual.showName,
            showDays: try saved.decodeIfPresent(Bool.self, forKey: .showDays) ?? usual.showDays,
            calm: try saved.decodeIfPresent(Bool.self, forKey: .calm) ?? usual.calm
        )
    }
}

/// The app's colours on this phone, for widgets that follow them, and up to which plan things may be drawn.
struct Display: Decodable {
    struct Colors: Decodable {
        /// Of the day, from which these colours hold.
        var minute: Int?
        let light, dark, mode: String

        func palette(dark night: Bool) -> String { mode == "dark" || mode == "system" && night ? dark : light }
    }

    var light = "blush"
    var dark = "midnight"
    var mode = "light"
    var schedule: [Colors] = []
    var level = 0
    /// Milliseconds since 1970, null for a plan without an end.
    var until: Double?
    /// Chosen in Moly, like `hi`. Null follows the phone.
    var language: String?

    /// That language with this phone's region and clock.
    var locale: Locale {
        guard let language, #available(iOS 16, *) else { return .current }
        var parts = Locale.Components(locale: .current)
        parts.languageComponents = Locale.Language.Components(identifier: language == "zh" ? "zh-Hans" : language)
        return Locale(components: parts)
    }

    private var end: Date? { until.map { Date(timeIntervalSince1970: $0 / 1000) } }

    func level(at date: Date) -> Int { end.map { $0 <= date } == true ? 0 : level }

    /// The last entry before now. Early in the morning that is yesterday's last one.
    func colors(at date: Date, calendar: Calendar = .current) -> Colors {
        let now = calendar.dateComponents([.hour, .minute], from: date)
        let minute = now.hour! * 60 + now.minute!
        let timetable = schedule.sorted { ($0.minute ?? 0) < ($1.minute ?? 0) }
        return timetable.last { ($0.minute ?? 0) <= minute } ?? timetable.last ?? Colors(light: light, dark: dark, mode: mode)
    }

    /// When something changes by itself within a day.
    func changes(after date: Date, calendar: Calendar = .current) -> [Date] {
        let switches = schedule.compactMap { colors in
            let time = DateComponents(hour: (colors.minute ?? 0) / 60, minute: (colors.minute ?? 0) % 60)
            return calendar.nextDate(after: date, matching: time, matchingPolicy: .nextTime)
        }
        return switches + [end].compactMap { $0 }.filter { $0 > date }
    }
}

/// Shared by the Runner and MolyWidget targets through the App Group. Nothing here depends on Flutter.
struct WidgetStore {
    static let group = "group.app.moly.moly"

    private let defaults = UserDefaults(suiteName: WidgetStore.group)!
    private let folder = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: WidgetStore.group)!

    var artDirectory: URL { folder.appendingPathComponent("widget-art", isDirectory: true) }

    /// Rises whenever the pair or account is forgotten. A download that started before may no longer write.
    var epoch: Int { defaults.integer(forKey: "epoch") }

    var hidden: Bool {
        get { defaults.bool(forKey: "hidden") }
        nonmutating set { defaults.set(newValue, forKey: "hidden") }
    }

    /// Whether this phone may show notifications. Off until somebody says yes.
    var notices: Bool {
        get { defaults.bool(forKey: "notices") }
        nonmutating set { defaults.set(newValue, forKey: "notices") }
    }

    /// Whether they say what it is, and who sent it.
    var noticeDetail: Bool {
        get { defaults.bool(forKey: "noticeDetail") }
        nonmutating set { defaults.set(newValue, forKey: "noticeDetail") }
    }

    /// The partner's gesture that was put away in Moly. The server still sends it until it runs out.
    var putAway: String? {
        get { defaults.string(forKey: "putAway") }
        nonmutating set { defaults.set(newValue, forKey: "putAway") }
    }

    /// Chosen in the app. Every widget has it until its owner picks something else under Edit Widget.
    var look: WidgetLook {
        get { defaults.data(forKey: "look").flatMap { try? JSONDecoder().decode(WidgetLook.self, from: $0) } ?? WidgetLook() }
        nonmutating set { defaults.set(try? JSONEncoder().encode(newValue), forKey: "look") }
    }

    var display: Display {
        defaults.data(forKey: "display").flatMap { try? JSONDecoder().decode(Display.self, from: $0) } ?? Display()
    }

    func save(display json: Data) { defaults.set(json, forKey: "display") }

    var snapshot: Snapshot? { defaults.data(forKey: "snapshot").flatMap { try? Snapshot.decoder.decode(Snapshot.self, from: $0) } }
    var savedAt: Date { Date(timeIntervalSince1970: defaults.double(forKey: "savedAt")) }

    /// Ignores answers for a forgotten pair and revisions older than the one shown.
    func save(_ json: Data, startedIn: Int) {
        guard startedIn == epoch, let new = try? Snapshot.decoder.decode(Snapshot.self, from: json) else { return }
        if let old = snapshot, old.pairId == new.pairId, old.revision > new.revision { return }
        defaults.set(json, forKey: "snapshot")
        defaults.set(Date().timeIntervalSince1970, forKey: "savedAt")
    }

    var sent: Sent? { defaults.data(forKey: "sent").flatMap { try? JSONDecoder().decode(Sent.self, from: $0) } }

    func save(_ sent: Sent, startedIn: Int) {
        if startedIn == epoch { defaults.set(try? JSONEncoder().encode(sent), forKey: "sent") }
    }

    func clear(forgetToken: Bool) {
        defaults.set(epoch + 1, forKey: "epoch")
        for key in ["snapshot", "savedAt", "sent"] { defaults.removeObject(forKey: key) }
        if forgetToken {
            defaults.removeObject(forKey: "baseUrl")
            SecItemDelete(tokenQuery as CFDictionary)
        }
        try? FileManager.default.removeItem(at: artDirectory)
    }

    // MARK: access

    private var tokenQuery: [CFString: Any] {
        [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: "moly-widget",
            kSecAttrAccount: "token",
            kSecAttrAccessGroup: WidgetStore.group,
        ]
    }

    func saveAccess(baseUrl: String, token: String) {
        defaults.set(baseUrl, forKey: "baseUrl")
        SecItemDelete(tokenQuery as CFDictionary)
        var item = tokenQuery
        item[kSecValueData] = Data(token.utf8)
        // Widgets also refresh while the phone is locked. The token stays on this device.
        item[kSecAttrAccessible] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        SecItemAdd(item as CFDictionary, nil)
    }

    var token: String? {
        var query = tokenQuery
        query[kSecReturnData] = true
        var found: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &found) == errSecSuccess, let data = found as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    /// The two things the widget's own key can do: read this snapshot, and send a hug or say hi. Nil without an answer.
    private func ask(_ method: String, _ path: String, token: String, key: String? = nil, body: [String: String]? = nil) async -> (Int, Data)? {
        guard let baseUrl = defaults.string(forKey: "baseUrl"), let url = URL(string: baseUrl + path) else { return nil }
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 10)
        request.httpMethod = method
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        if let key, let body {
            request.setValue(key, forHTTPHeaderField: "Idempotency-Key")
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try? JSONEncoder().encode(body)
        }
        guard let (data, response) = try? await URLSession(configuration: .ephemeral).data(for: request),
              let status = (response as? HTTPURLResponse)?.statusCode else { return nil }
        return (status, data)
    }

    /// Best effort. Offline or refused, the widget keeps its last picture together with its time. Whether there was an answer.
    @discardableResult func refresh() async -> Bool {
        let startedIn = epoch // before the token, so nothing forgotten in between can come back
        guard let token, let (status, data) = await ask("GET", "/v1/widget/snapshot", token: token) else { return false }
        switch status {
        case 200: save(data, startedIn: startedIn)
        case 404 where epoch == startedIn: clear(forgetToken: false) // no longer paired
        case 401: await refused(token)
        default: break
        }
        return status == 200
    }

    /// From the button on the widget. What the button says afterwards is what really happened. After a lost answer it asks
    /// once more with the same key, so that one tap never becomes two.
    func send(_ kind: String) async {
        let startedIn = epoch
        guard let token, let pair = snapshot?.pairId else { return }
        let key = UUID().uuidString
        func ask() async -> (Int, Data)? {
            await self.ask("POST", "/v1/widget/gesture", token: token, key: key, body: ["pairId": pair, "kind": kind])
        }
        var answer = await ask()
        if answer == nil { answer = await ask() }
        let arrived = answer?.0 == 200
        if arrived, let answer { save(answer.1, startedIn: startedIn) }
        save(Sent(kind: kind, at: .now, arrived: arrived), startedIn: startedIn)
    }

    /// Signed out, or Moly has just started: it renews this key each time, and the old one ends at once. So the new one
    /// gets time to arrive, or a widget that asks in that very moment would wipe itself.
    func refused(_ old: String, patience: TimeInterval = 5) async {
        if token == old { try? await Task.sleep(nanoseconds: UInt64(patience * 1_000_000_000)) }
        if token == old { clear(forgetToken: true) }
    }
}
