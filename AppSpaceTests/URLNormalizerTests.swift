import Foundation
import Testing
@testable import AppSpace

struct URLNormalizerTests {
    @Test func addsHTTPSWhenSchemeIsMissing() {
        #expect(URLNormalizer.normalize("example.com")?.absoluteString == "https://example.com")
    }

    @Test func keepsExplicitHTTP() {
        #expect(URLNormalizer.normalize("http://a.pl/x")?.absoluteString == "http://a.pl/x")
    }

    @Test func trimsWhitespace() {
        #expect(URLNormalizer.normalize("  github.com \n")?.absoluteString == "https://github.com")
    }

    @Test(arguments: ["", "   ", "foo", "ftp://example.com", "javascript://example.com", "two words.com"])
    func rejectsInvalidInput(_ input: String) {
        #expect(URLNormalizer.normalize(input) == nil)
    }
}
