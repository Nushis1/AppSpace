import SwiftData
import SwiftUI

@Model
final class AppInstance {
    @Attribute(.unique) var id: UUID
    var name: String
    var urlString: String
    var symbol: String
    var tintHex: String
    var createdAt: Date
    var lastOpenedAt: Date?
    var resetCount: Int
    var lastURLString: String?

    init(
        name: String,
        urlString: String,
        symbol: String = "globe",
        tintHex: String = "#5E5CE6"
    ) {
        id = UUID()
        self.name = name
        self.urlString = urlString
        self.symbol = symbol
        self.tintHex = tintHex
        createdAt = .now
        lastOpenedAt = nil
        resetCount = 0
        lastURLString = nil
    }

    var url: URL? { URL(string: urlString) }

    var host: String {
        guard let host = url?.host(percentEncoded: false) else { return urlString }
        return String(host.trimmingPrefix("www."))
    }

    var tint: Color { Color(hex: tintHex) }

    var startURL: URL? {
        if let lastURLString, let last = URL(string: lastURLString), Self.isWebURL(last) {
            return last
        }
        return url
    }

    static func isWebURL(_ url: URL) -> Bool {
        ["http", "https"].contains(url.scheme?.lowercased())
    }
}
