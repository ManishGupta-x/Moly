import Foundation
import Testing

@testable import Runner

/// The rules the widget depends on while the app isn't running.
@Suite(.serialized) struct WidgetStoreTests {
    private let store = WidgetStore()

    init() { store.clear(forgetToken: true) }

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
}
