import CoreText
import Foundation
import SwiftUI
import Testing

@testable import Runner

/// The rules the widget depends on while the app isn't running.
@Suite(.serialized) struct WidgetStoreTests {
    private let store = WidgetStore()

    init() {
        store.clear(forgetToken: true)
        store.save(display: Data()) // or the timetable of another test comes first in the evening
    }

    private func snapshot(pair: String = "p1", revision: Int, kind: String = "AWAKE") -> Data {
        Data("""
        {"pairId":"\(pair)","revision":\(revision),"serverTime":"2026-12-29T14:00:00.123456789Z","partner":{"nickname":"Juno",
        "look":{"skin":"honey","base":"kit","outfitColor":"pink","hairColor":"ink"},"lookRevision":1,
        "status":{"kind":"\(kind)","createdAt":"2026-12-29T13:59:00Z","expiresAt":"2026-12-29T15:59:00.123456Z","version":1}}}
        """.utf8)
    }

    @Test func readsWhatTheServerSends() throws {
        store.save(snapshot(revision: 1), startedIn: store.epoch)
        let saved = try #require(store.snapshot)
        #expect(saved.partner.status?.kind == "AWAKE")
        #expect(saved.partner.lookKey == "kit-ink-pink-honey") // the folder name that Dart uses for the pictures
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

    /// Draws every design, for looking at. check.sh says where to.
    @available(iOS 17, *) @MainActor
    @Test func drawsEveryDesign() throws {
        CTFontManagerRegisterFontsForURL(try #require(Words.bundle.url(forResource: "Baloo2", withExtension: "ttf")) as CFURL, .process, nil)
        let people = Bundle.main.bundleURL.appendingPathComponent("Frameworks/App.framework/flutter_assets/assets/characters/bun")
        let folder = store.artDirectory.appendingPathComponent("kit-ink-pink-honey")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        for pose in ["neutral", "in_meeting", "missing_you", "sleeping", "need_hug", "heart_hug", "phone"] {
            let picture = try #require(UIImage(contentsOfFile: people.appendingPathComponent("\(pose).webp").path), "\(pose)")
            try picture.pngData()!.write(to: folder.appendingPathComponent("\(pose).png"))
        }
        let kinds = ["IN_MEETING", "MISSING_YOU", "SLEEPING", "NEED_HUG"]
        let cards: [Card] = MolyTokens.designs.enumerated().map { i, design in
            store.save(snapshot(revision: i, kind: kinds[i % kinds.count]), startedIn: store.epoch)
            var card = store.card(at: .now, look: WidgetLook(design: design.id, color: i % 3 == 2 ? "sage" : "signature"))
            card.display = Display(level: 2) // whatever another test left behind
            return card
        }
        let sheet = VStack(spacing: 10) {
            ForEach(cards.indices, id: \.self) { i in
                HStack(spacing: 10) {
                    CardView(card: cards[i], small: false).frame(width: 338, height: 158).clipShape(RoundedRectangle(cornerRadius: 22))
                    CardView(card: cards[i], small: true).frame(width: 158, height: 158).clipShape(RoundedRectangle(cornerRadius: 22))
                    CardView(card: cards[i], small: false, bare: true).frame(width: 338, height: 158)
                        .background(.gray, in: RoundedRectangle(cornerRadius: 22))
                }
            }
        }
        let renderer = ImageRenderer(content: sheet.padding(10).background(.white))
        renderer.scale = 2
        let png = try #require(renderer.uiImage?.pngData())
        if let place = ProcessInfo.processInfo.environment["MOLY_PICTURES"] {
            try png.write(to: URL(fileURLWithPath: place).appendingPathComponent("widgets.png"))
        }
    }
}
