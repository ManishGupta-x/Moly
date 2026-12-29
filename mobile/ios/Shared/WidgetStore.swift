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
    }

    let pairId: String
    let revision: Int
    let serverTime: Date
    let partner: Partner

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

    var snapshot: Snapshot? { defaults.data(forKey: "snapshot").flatMap { try? Snapshot.decoder.decode(Snapshot.self, from: $0) } }
    var savedAt: Date { Date(timeIntervalSince1970: defaults.double(forKey: "savedAt")) }

    /// Ignores answers for a forgotten pair and revisions older than the one shown.
    func save(_ json: Data, startedIn: Int) {
        guard startedIn == epoch, let new = try? Snapshot.decoder.decode(Snapshot.self, from: json) else { return }
        if let old = snapshot, old.pairId == new.pairId, old.revision > new.revision { return }
        defaults.set(json, forKey: "snapshot")
        defaults.set(Date().timeIntervalSince1970, forKey: "savedAt")
    }

    func clear(forgetToken: Bool) {
        defaults.set(epoch + 1, forKey: "epoch")
        defaults.removeObject(forKey: "snapshot")
        defaults.removeObject(forKey: "savedAt")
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

    private var token: String? {
        var query = tokenQuery
        query[kSecReturnData] = true
        var found: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &found) == errSecSuccess, let data = found as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    /// Best effort. Offline or refused, the widget keeps its last picture together with its time.
    func refresh() async {
        let startedIn = epoch // before the token, so nothing forgotten in between can come back
        guard let baseUrl = defaults.string(forKey: "baseUrl"), let token,
              let url = URL(string: baseUrl + "/v1/widget/snapshot") else { return }
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 10)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        guard let (data, response) = try? await URLSession(configuration: .ephemeral).data(for: request),
              let status = (response as? HTTPURLResponse)?.statusCode else { return }
        switch status {
        case 200: save(data, startedIn: startedIn)
        case 404 where epoch == startedIn: clear(forgetToken: false) // no longer paired
        case 401 where self.token == token: clear(forgetToken: true) // signed out
        default: break
        }
    }
}
