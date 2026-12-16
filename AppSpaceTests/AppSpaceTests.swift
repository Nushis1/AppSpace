import WebKit
import XCTest
@testable import AppSpace

final class URLNormalizerTests: XCTestCase {
    func testAddsHTTPSWhenSchemeMissing() {
        XCTAssertEqual(URLNormalizer.normalize("example.com")?.absoluteString, "https://example.com")
    }

    func testKeepsExplicitHTTP() {
        XCTAssertEqual(URLNormalizer.normalize("http://a.pl/x")?.absoluteString, "http://a.pl/x")
    }

    func testTrimsWhitespace() {
        XCTAssertEqual(URLNormalizer.normalize("  github.com \n")?.absoluteString, "https://github.com")
    }

    func testRejectsInvalidInput() {
        XCTAssertNil(URLNormalizer.normalize(""))
        XCTAssertNil(URLNormalizer.normalize("   "))
        XCTAssertNil(URLNormalizer.normalize("foo"))
        XCTAssertNil(URLNormalizer.normalize("ftp://example.com"))
        XCTAssertNil(URLNormalizer.normalize("javascript://example.com"))
        XCTAssertNil(URLNormalizer.normalize("two words.com"))
    }
}

@MainActor
final class InstanceStorageTests: XCTestCase {
    private func cookie() -> HTTPCookie {
        HTTPCookie(properties: [
            .domain: "example.com", .path: "/", .name: "sid", .value: "1", .secure: "TRUE",
        ])!
    }

    func testDataStoresAreIsolatedAndResettable() async {
        let a = UUID(), b = UUID()
        let storeA = InstanceStorage.dataStore(for: a)
        let storeB = InstanceStorage.dataStore(for: b)

        await storeA.httpCookieStore.setCookie(cookie())
        let inA = await storeA.httpCookieStore.allCookies()
        let inB = await storeB.httpCookieStore.allCookies()
        XCTAssertEqual(inA.count, 1)
        XCTAssertTrue(inB.isEmpty, "Instancja B nie może widzieć ciasteczek instancji A")

        await InstanceStorage.reset(id: a)
        let afterReset = await InstanceStorage.dataStore(for: a).httpCookieStore.allCookies()
        XCTAssertTrue(afterReset.isEmpty)

        await InstanceStorage.destroy(id: a)
        await InstanceStorage.destroy(id: b)
    }

    func testRemoveOrphansKeepsKnownStores() async {
        let keep = UUID(), orphan = UUID()
        _ = InstanceStorage.dataStore(for: keep)
        _ = InstanceStorage.dataStore(for: orphan)

        await InstanceStorage.removeOrphans(keeping: [keep])

        let ids = await WKWebsiteDataStore.allDataStoreIdentifiers
        XCTAssertTrue(ids.contains(keep))
        XCTAssertFalse(ids.contains(orphan))

        await InstanceStorage.destroy(id: keep)
    }
}

final class AppInstanceTests: XCTestCase {
    func testStartURLPrefersLastVisitedWebURL() {
        let instance = AppInstance(name: "Test", urlString: "https://example.com")
        XCTAssertEqual(instance.startURL?.absoluteString, "https://example.com")

        instance.lastURLString = "https://example.com/inbox"
        XCTAssertEqual(instance.startURL?.absoluteString, "https://example.com/inbox")

        instance.lastURLString = "tel:123"
        XCTAssertEqual(instance.startURL?.absoluteString, "https://example.com")
    }

    func testHostStripsWWW() {
        XCTAssertEqual(AppInstance(name: "x", urlString: "https://www.reddit.com").host, "reddit.com")
    }
}
