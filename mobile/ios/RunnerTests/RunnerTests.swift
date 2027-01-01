import CoreText
import Foundation
import SwiftUI
import Testing
import UserNotifications

@testable import Runner

/// The rules the widget depends on while the app isn't running.
@Suite(.serialized) struct WidgetStoreTests {
    private let store = WidgetStore()

    init() {
        store.clear(forgetToken: true)
        store.save(display: Data()) // or the timetable of another test comes first in the evening
    }

    private func snapshot(pair: String = "p1", revision: Int, kind: String? = "AWAKE", since: String? = nil, gesture: String? = nil, name: String = "Juno", own: (title: String, sign: String)? = nil) -> Data {
        let named = own.map { #""title":"\#($0.title)","sign":"\#($0.sign)","# } ?? #""title":null,"sign":null,"#
        let status = kind.map { #"{"kind":"\#($0)",\#(named)"createdAt":"2026-12-29T13:59:00Z","expiresAt":"2026-12-29T15:59:00.123456Z","version":1}"# }
        let reaction = gesture.map { #"{"id":"1","kind":"\#($0)","createdAt":"2026-12-29T13:59:30Z","expiresAt":"2026-12-29T17:59:30Z"}"# }
        return Data("""
        {"pairId":"\(pair)","canSend":true,"reaction":\(reaction ?? "null"),"revision":\(revision),"togetherSince":\(since.map { "\"\($0)\"" } ?? "null"),"serverTime":"2026-12-29T14:00:00.123456789Z","partner":{"nickname":"\(name)",
        "look":{"skin":"honey","base":"kit","outfitColor":"pink","hairColor":"ink"},"lookRevision":1,
        "status":\(status ?? "null")}}
        """.utf8)
    }

    @Test func readsWhatTheServerSends() throws {
        store.save(snapshot(revision: 1), startedIn: store.epoch)
        let saved = try #require(store.snapshot)
        #expect(saved.partner.status?.kind == "AWAKE")
        #expect(saved.partner.lookKey == "kit-ink-pink-honey") // the folder name that Dart uses for the pictures
    }

    @Test func aMomentOfOnesOwnKeepsItsNameAndBorrowsADrawing() throws {
        func shared(_ sign: String) throws -> (Snapshot.Status, Words) {
            store.save(snapshot(revision: 1, kind: "OWN", own: ("Cooking", sign)), startedIn: store.epoch)
            let card = store.card(at: .now, look: WidgetLook())
            return (try #require(card.status), Words(card))
        }
        for sign in ["🍳", "❤️", "🇮🇳", "👩‍❤️‍👨"] {
            let (status, words) = try shared(sign)
            #expect(status.title == "Cooking" && words.emoji == sign && Words.kind(status) == nil)
        }
        let (dinner, words) = try shared("eating")
        #expect(Words.kind(dinner) == "EATING" && words.emoji == nil && words.picture == "moment_eating" && !words.quiet)
        let (later, unknown) = try shared("newdrawing")
        #expect(Words.kind(later) == nil && unknown.emoji == nil && unknown.picture == "widget_neutral")
        #expect(unknown.what == Text(verbatim: "Cooking") && unknown.until != nil)
    }

    @Test func aHugThatWasPutAwayStaysAway() {
        defer { store.putAway = nil }
        let hug = Data(String(decoding: snapshot(revision: 1, kind: nil, gesture: "HUG"), as: UTF8.self)
            .replacingOccurrences(of: #""createdAt":"2026-12-29T13:59:30Z""#, with: #""createdAt":"2026-12-29T14:00:00Z""#).utf8)
        store.save(hug, startedIn: store.epoch)
        #expect(store.card(at: store.savedAt + 1, look: WidgetLook()).gesture?.kind == "HUG")
        store.putAway = "1"
        #expect(store.card(at: store.savedAt + 1, look: WidgetLook()).gesture == nil)
        store.save(hug, startedIn: store.epoch) // fetched again by the widget itself
        #expect(store.card(at: store.savedAt + 1, look: WidgetLook()).gesture == nil)
        store.putAway = "another one"
        #expect(store.card(at: store.savedAt + 1, look: WidgetLook()).gesture?.kind == "HUG")
    }

    private var widgetWords: Bundle { Words.bundle }

    @Test func aNotificationNamesNobodyUntilSomebodyWantsThat() {
        defer { (store.noticeDetail, store.hidden) = (false, false) }
        let plain = Notice.plain(widgetWords)
        #expect(plain.title == nil && plain.picture == nil && plain.body == "Something new for you 💗")
        store.save(snapshot(revision: 1, kind: "MISSING_YOU"), startedIn: store.epoch)
        #expect(Notice(store, fresh: true, in: widgetWords) == plain)
        store.noticeDetail = true
        let told = Notice(store, fresh: true, in: widgetWords)
        #expect(told.title == "Juno" && told.body == "I miss you")
        #expect(Notice(store, fresh: false, in: widgetWords) == plain, "nothing old without a connection")
        store.hidden = true
        #expect(Notice(store, fresh: true, in: widgetWords) == plain, "hidden on this phone means everywhere")
    }

    @Test func aNotificationTellsTheLastThingThatWasMeantForMe() {
        defer { store.noticeDetail = false }
        store.noticeDetail = true
        func told(_ kind: String?, _ gesture: String?, _ revision: Int) -> (String, String) {
            store.save(snapshot(revision: revision, kind: kind, gesture: gesture), startedIn: store.epoch)
            return (Notice(store, fresh: true, in: widgetWords).body, Notice.page(store))
        }
        #expect(told("LOVE_YOU", nil, 1) == ("I love you", "/home/partner"))
        #expect(told("LOVE_YOU", "HUG", 2) == ("A hug for you!", "/home"), "the hug came later")
        #expect(told("BUSY", "KISS", 3) == ("A kiss for you!", "/home"))
        #expect(told("BUSY", nil, 4) == ("Something new for you 💗", "/home"), "that is no news of this kind")
        #expect(told(nil, nil, 5) == ("Something new for you 💗", "/home"))
        #expect(told("NEWER_THAN_THIS_APP", "ALSO_NEW", 6) == ("Something new for you 💗", "/home"))
    }

    @Test func aNotificationHasWordsAndTheSamePoseAsTheWidget() {
        for (kind, pose) in Notice.moments {
            #expect(pose == Words.poses[kind] ?? kind.lowercased())
            #expect(widgetWords.localizedString(forKey: "say_" + kind.lowercased(), value: "?", table: nil) != "?")
        }
        #expect(Set(Notice.gestures.keys) == Set(Words.gestures.keys))
        for (kind, pose) in Notice.gestures {
            #expect(pose == Words.gestures[kind]?.pose)
            #expect(widgetWords.localizedString(forKey: "say_" + kind.lowercased(), value: "?", table: nil) != "?")
        }
    }

    @Test func aNotificationBringsThePartnerAlong() throws {
        defer { store.noticeDetail = false }
        store.noticeDetail = true
        store.save(snapshot(revision: 1, kind: "NEED_HUG"), startedIn: store.epoch)
        let folder = store.artDirectory.appendingPathComponent("kit-ink-pink-honey")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let png = UIGraphicsImageRenderer(size: CGSize(width: 64, height: 64)).pngData { $0.fill(CGRect(x: 0, y: 0, width: 64, height: 64)) }
        try png.write(to: folder.appendingPathComponent("need_hug.png"))
        let content = UNMutableNotificationContent()
        Notice(store, fresh: true, in: widgetWords).write(into: content)
        #expect(content.title == "Juno" && content.body == "I need a hug" && content.attachments.count == 1)
        #expect(FileManager.default.fileExists(atPath: folder.appendingPathComponent("need_hug.png").path), "the widget still needs its own")
        store.noticeDetail = false
        Notice(store, fresh: true, in: widgetWords).write(into: content)
        #expect(content.title.isEmpty && content.attachments.isEmpty)
    }

    @Test func anOlderRevisionNeverReplacesANewerOne() {
        store.save(snapshot(revision: 5), startedIn: store.epoch)
        store.save(snapshot(revision: 4, kind: "BUSY"), startedIn: store.epoch)
        #expect(store.snapshot?.partner.status?.kind == "AWAKE")
    }

    @Test func aForgottenPairStaysForgotten() {
        let startedIn = store.epoch
        store.save(snapshot(revision: 1), startedIn: startedIn)
        store.clear(forgetToken: true)
        store.save(snapshot(revision: 2), startedIn: startedIn) // a download that was still on its way
        #expect(store.snapshot == nil)
    }

    @Test func aRefusalWhileMolyRenewsTheKeyWipesNothing() async {
        store.saveAccess(baseUrl: "https://example.com", token: "old")
        store.save(snapshot(revision: 1), startedIn: store.epoch)
        async let refused: Void = store.refused("old", patience: 0.6)
        try? await Task.sleep(nanoseconds: 200_000_000)
        store.saveAccess(baseUrl: "https://example.com", token: "new")
        await refused
        #expect(store.snapshot != nil)
        #expect(store.token == "new")
    }

    @Test func aRefusalThatStaysForgetsThePartner() async {
        store.saveAccess(baseUrl: "https://example.com", token: "old")
        store.save(snapshot(revision: 1), startedIn: store.epoch)
        await store.refused("old", patience: 0.1)
        #expect(store.snapshot == nil)
        #expect(store.token == nil)
    }

    @Test func anEndedMomentLeavesByItself() throws {
        store.save(snapshot(revision: 1), startedIn: store.epoch)
        let end = try #require(store.changes(after: store.savedAt).first)
        #expect(abs(end.timeIntervalSince(store.savedAt) - 7140) < 1) // by this phone's clock, whatever the server's says
        #expect(store.card(at: end - 1, look: WidgetLook()).status?.kind == "AWAKE")
        #expect(store.card(at: end, look: WidgetLook()).status == nil)
    }

    @Test func aHugIsSaidForAnHourAndThenTheMomentAgain() throws {
        store.save(snapshot(revision: 1, gesture: "HUG"), startedIn: store.epoch)
        let sent = store.savedAt - 30
        func gesture(_ date: Date) -> String? { store.card(at: date, look: WidgetLook()).gesture?.kind }
        #expect(gesture(store.savedAt) == "HUG")
        let end = try #require(store.changes(after: store.savedAt).first)
        #expect(abs(end.timeIntervalSince(sent) - 3600) < 1)
        #expect(gesture(end - 1) == "HUG")
        #expect(gesture(end) == nil)
        #expect(store.card(at: end, look: WidgetLook()).status?.kind == "AWAKE")
        store.save(snapshot(revision: 2, gesture: "WAVE"), startedIn: store.epoch) // from a newer app
        #expect(gesture(store.savedAt) == nil)
    }

    @Test func theButtonOnlySaysWhatHappened() async throws {
        store.save(snapshot(revision: 1), startedIn: store.epoch)
        await store.send("HUG") // without a key there is nobody to ask
        #expect(store.sent == nil)
        store.saveAccess(baseUrl: "http://127.0.0.1:9", token: "key") // nobody listens there
        await store.send("HI")
        let failed = try #require(store.sent)
        #expect(!failed.arrived)
        #expect(failed.kind == "HI")
        #expect(store.card(at: failed.at, look: WidgetLook()).sent == failed)
        #expect(store.changes(after: failed.at).contains(failed.end))
        #expect(store.card(at: failed.end, look: WidgetLook()).sent == nil)
        store.clear(forgetToken: true)
        #expect(store.sent == nil)
    }

    @Test func countsYearsAndDaysLikeTheApp() throws {
        let utc = TimeZone(identifier: "UTC")!
        func time(_ since: String, _ today: String, _ zone: TimeZone? = nil) throws -> [Int] {
            let date = try #require(ISO8601DateFormatter().date(from: today + "T12:00:00Z"))
            let together = try #require(Together(since: since, on: date, zone: zone ?? utc))
            return [together.years, together.days]
        }
        // The same list as in looks_test.dart.
        #expect(try time("2026-12-30", "2026-12-30") == [0, 0])
        #expect(try time("2026-12-31", "2026-12-30") == [0, 0])
        #expect(try time("2026-04-06", "2026-12-30") == [0, 268])
        #expect(try time("2025-12-31", "2026-12-30") == [0, 364])
        #expect(try time("2025-12-30", "2026-12-30") == [1, 0])
        #expect(try time("2024-12-28", "2026-12-30") == [2, 2])
        #expect(try time("2024-02-29", "2025-02-28") == [0, 365])
        #expect(try time("2024-02-29", "2025-03-01") == [1, 0])
        #expect(try time("2024-02-29", "2028-02-29") == [4, 0])
        #expect(try time("2026-12-30", "2026-12-30", TimeZone(identifier: "Pacific/Kiritimati")) == [0, 1])
        #expect(Together(since: nil, on: .now) == nil)
        #expect(Together(since: "soon", on: .now) == nil)
    }

    @Test func aNewDayTogetherBeginsAtMidnight() throws {
        store.save(snapshot(revision: 1, since: "2024-12-28"), startedIn: store.epoch)
        let midnight = try #require(Calendar.current.dateInterval(of: .day, for: store.savedAt)?.end)
        #expect(store.changes(after: store.savedAt).contains(midnight))
        let before = try #require(store.card(at: midnight - 1, look: WidgetLook()).together)
        let after = try #require(store.card(at: midnight, look: WidgetLook()).together)
        #expect(before != after)
        store.save(snapshot(revision: 2), startedIn: store.epoch)
        #expect(!store.changes(after: store.savedAt).contains(midnight))
    }

    @Test func colorsFollowTheTimetableAndThePlan() throws {
        store.save(display: Data("""
        {"light":"blush","dark":"midnight","mode":"system","level":2,"until":4000000,
        "schedule":[{"minute":1320,"light":"sage","dark":"winter","mode":"dark"},{"minute":480,"light":"ocean","dark":"midnight","mode":"light"}]}
        """.utf8))
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let display = store.display
        func colors(_ hour: Double) -> String {
            display.colors(at: Date(timeIntervalSince1970: hour * 3600), calendar: calendar).palette(dark: false)
        }
        #expect([colors(7.9), colors(8), colors(21.9), colors(22)] == ["winter", "ocean", "ocean", "winter"])
        #expect(display.level(at: Date(timeIntervalSince1970: 3999)) == 2)
        #expect(display.level(at: Date(timeIntervalSince1970: 4000)) == 0)
        #expect(display.changes(after: Date(timeIntervalSince1970: 0), calendar: calendar).sorted() == [4000, 28800, 79200].map(Date.init(timeIntervalSince1970:)))
    }

    @Test func theDaysCanBeLeftOutAndAnOlderChoiceIsKept() throws {
        store.save(snapshot(revision: 1, since: "2024-12-28"), startedIn: store.epoch)
        #expect(Words(store.card(at: .now, look: WidgetLook())).short != nil)
        let without = Words(store.card(at: .now, look: WidgetLook(showDays: false)))
        #expect(without.short == nil && without.together == nil)
        // Saved by a version that didn't know this choice yet.
        let older = try JSONDecoder().decode(WidgetLook.self, from: Data(#"{"design":"moonlight","color":"sage","showName":false,"calm":false}"#.utf8))
        #expect(older == WidgetLook(design: "moonlight", color: "sage", showName: false))
        #expect(try JSONDecoder().decode(WidgetLook.self, from: JSONEncoder().encode(WidgetLook(showDays: false))) == WidgetLook(showDays: false))
    }

    @Test func everyMomentHasWordsAPictureAndAPose() throws {
        #expect(Words.kinds.count == 19)
        #expect(Set(Words.kinds.keys) == Set(Words.pictures.keys))
        // One that the partner named themself has a colour, but no words of Moly's.
        #expect(Set(Words.kinds.keys).union(["OWN"]) == Set(MolyTokens.momentPalettes.keys))
        let people = Bundle.main.bundleURL.appendingPathComponent("Frameworks/App.framework/flutter_assets/assets/characters/bun")
        for (kind, picture) in Words.pictures {
            #expect(UIImage(named: "moment_\(picture)", in: Words.bundle, with: nil) != nil, "\(kind)")
            for key in ["status_", "say_"].map({ $0 + kind.lowercased() }) {
                #expect(Words.bundle.localizedString(forKey: key, value: nil, table: nil) != key)
            }
            let pose = Words.poses[kind] ?? kind.lowercased()
            #expect(FileManager.default.fileExists(atPath: people.appendingPathComponent("\(pose).webp").path), "\(pose)")
        }
    }

    @Test func speaksTheLanguageThatWasChosenInMoly() throws {
        store.save(display: Data(#"{"light":"blush","dark":"midnight","mode":"system","schedule":[],"level":0,"until":null,"language":"zh"}"#.utf8))
        #expect(store.display.locale.identifier.hasPrefix("zh"))
        #expect(Display().locale == .current)
        let english = try #require(NSDictionary(contentsOf: Words.bundle.bundleURL.appendingPathComponent("en.lproj/Localizable.strings")) as? [String: String])
        for language in ["ar", "de", "es", "fr", "hi", "id", "it", "ja", "ko", "pt", "ru", "tr", "zh-Hans"] {
            let words = NSDictionary(contentsOf: Words.bundle.bundleURL.appendingPathComponent("\(language).lproj/Localizable.strings")) as? [String: String]
            #expect(words.map { Set($0.keys) } == Set(english.keys), "\(language)")
        }
    }

    /// Draws every design, for looking at. check.sh says where to.
    @available(iOS 17, *) @MainActor
    @Test func drawsEveryDesign() throws {
        CTFontManagerRegisterFontsForURL(try #require(Words.bundle.url(forResource: "Baloo2", withExtension: "ttf")) as CFURL, .process, nil)
        let people = Bundle.main.bundleURL.appendingPathComponent("Frameworks/App.framework/flutter_assets/assets/characters/bun")
        let folder = store.artDirectory.appendingPathComponent("kit-ink-pink-honey")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        for pose in ["neutral", "in_meeting", "missing_you", "sleeping", "need_hug", "heart_hug", "phone", "awake", "taking_break", "eating", "free_for_call", "busy", "on_my_way", "gaming"] {
            let picture = try #require(UIImage(contentsOfFile: people.appendingPathComponent("\(pose).webp").path), "\(pose)")
            try picture.pngData()!.write(to: folder.appendingPathComponent("\(pose).png"))
        }
        let kinds = ["IN_MEETING", "MISSING_YOU", "SLEEPING", "NEED_HUG"]
        let cards: [Card] = MolyTokens.designs.enumerated().map { i, design in
            store.save(snapshot(revision: i, kind: kinds[i % kinds.count], since: "2024-12-28"), startedIn: store.epoch)
            var card = store.card(at: .now, look: WidgetLook(design: design.id, color: i % 3 == 2 ? "sage" : "signature"))
            card.display = Display(level: 2) // whatever another test left behind
            return card
        }
        // Nothing shared yet, a hug from the partner, one that was sent, one that wasn't, and little to see.
        store.save(snapshot(revision: 50, kind: nil, since: "2024-12-28"), startedIn: store.epoch)
        var others = ["moonlight", "pink_heart", "postcard", "bloom", "heart_locket"].map { store.card(at: .now, look: WidgetLook(design: $0, showDays: $0 == "bloom")) }
        store.save(snapshot(revision: 51, since: "2024-12-28", gesture: "HUG"), startedIn: store.epoch)
        others += ["pink_heart", "night_garden", "moonlight"].map { store.card(at: .now, look: WidgetLook(design: $0)) }
        others[5].sent = Sent(kind: "HUG", at: .now, arrived: true)
        others[6].sent = Sent(kind: "HUG", at: .now, arrived: false)
        others[7].sent = Sent(kind: "HUG", at: .now, arrived: true)
        store.save(snapshot(revision: 52, since: "2024-12-28", gesture: "HI"), startedIn: store.epoch)
        others.append(store.card(at: .now, look: WidgetLook(design: "moonlight")))
        others.append(store.card(at: .now, look: WidgetLook(design: "simple", calm: true)))
        for i in others.indices { others[i].display = Display(level: 2) }
        for (i, language) in [3: "hi", 4: "ja", 5: "ar", 8: "de"] { others[i].display.language = language }
        // The same designs with the longest words there are, which become smaller and are never cut off.
        let long = ["FREE_FOR_CALL", "WATCHING", "UNWELL", "EATING", "LOVE_YOU", "WORKING_OUT", "THINKING_OF_YOU", "TRAVELLING", "GAMING", "OWN"]
        let full: [Card] = MolyTokens.designs.enumerated().map { i, design in
            store.save(snapshot(revision: 100 + i, kind: long[i % long.count], since: "2024-12-28", name: "Shashank", own: long[i % long.count] == "OWN" ? ("Mommy’s warm meal", "🥞") : nil), startedIn: store.epoch)
            var card = store.card(at: .now, look: WidgetLook(design: design.id))
            card.display = Display(level: 2)
            return card
        }
        func rows(_ cards: [Card]) -> some View {
            VStack(spacing: 10) {
                ForEach(cards.indices, id: \.self) { i in
                    HStack(spacing: 10) {
                        CardView(card: cards[i], small: false).frame(width: 338, height: 158).clipShape(RoundedRectangle(cornerRadius: 22))
                        CardView(card: cards[i], small: true).frame(width: 158, height: 158).clipShape(RoundedRectangle(cornerRadius: 22))
                        CardView(card: cards[i], small: false, bare: true).frame(width: 338, height: 158)
                            .background(.gray, in: RoundedRectangle(cornerRadius: 22))
                        CardView(card: cards[i], small: true, bare: true).frame(width: 158, height: 158)
                            .background(.gray, in: RoundedRectangle(cornerRadius: 22))
                    }
                }
            }
        }
        let sheet = HStack(alignment: .top, spacing: 10) { rows(cards); rows(full); rows(others) }
        let renderer = ImageRenderer(content: sheet.padding(10).background(.white))
        renderer.scale = 2
        let png = try #require(renderer.uiImage?.pngData())
        if let place = ProcessInfo.processInfo.environment["MOLY_PICTURES"] {
            try png.write(to: URL(fileURLWithPath: place).appendingPathComponent("widgets.png"))
        }
    }
}
