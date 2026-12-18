import Foundation
import Testing
import WebKit
@testable import AppSpace

@MainActor
@Suite(.serialized)
struct InstanceStorageTests {
    private func makeCookie() throws -> HTTPCookie {
        try #require(HTTPCookie(properties: [
            .domain: "example.com", .path: "/", .name: "sid", .value: "1", .secure: "TRUE",
        ]))
    }

    @Test func dataStoresAreIsolatedAndResettable() async throws {
        let first = UUID()
        let second = UUID()
        let firstStore = InstanceStorage.dataStore(for: first)
        let secondStore = InstanceStorage.dataStore(for: second)

        await firstStore.httpCookieStore.setCookie(try makeCookie())
        let firstCookies = await firstStore.httpCookieStore.allCookies()
        let secondCookies = await secondStore.httpCookieStore.allCookies()
        #expect(firstCookies.count == 1)
        #expect(secondCookies.isEmpty)

        await InstanceStorage.reset(id: first)
        let cookiesAfterReset = await InstanceStorage.dataStore(for: first).httpCookieStore.allCookies()
        #expect(cookiesAfterReset.isEmpty)

        await InstanceStorage.destroy(id: first)
        await InstanceStorage.destroy(id: second)
    }

    @Test func removeOrphansKeepsKnownStores() async {
        let kept = UUID()
        let orphan = UUID()
        _ = InstanceStorage.dataStore(for: kept)
        _ = InstanceStorage.dataStore(for: orphan)

        await InstanceStorage.removeOrphans(keeping: [kept])

        let identifiers = await WKWebsiteDataStore.allDataStoreIdentifiers
        #expect(identifiers.contains(kept))
        #expect(!identifiers.contains(orphan))

        await InstanceStorage.destroy(id: kept)
    }
}
