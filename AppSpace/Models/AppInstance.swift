import SwiftData
import SwiftUI

/// Jedna niezależna instancja aplikacji webowej.
/// Dane (ciasteczka, localStorage, IndexedDB, cache) żyją w osobnym
/// `WKWebsiteDataStore(forIdentifier: id)`, więc żadna instancja nie widzi danych innej.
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
    /// Ostatnio odwiedzony adres - instancja wznawia pracę tam, gdzie skończyła.
    var lastURLString: String?

    init(
        name: String,
        urlString: String,
        symbol: String = "globe",
        tintHex: String = "#5E5CE6"
    ) {
        self.id = UUID()
        self.name = name
        self.urlString = urlString
        self.symbol = symbol
        self.tintHex = tintHex
        self.createdAt = .now
        self.lastOpenedAt = nil
        self.resetCount = 0
        self.lastURLString = nil
    }

    var url: URL? { URL(string: urlString) }
    var host: String { url?.host(percentEncoded: false)?.replacingOccurrences(of: "www.", with: "") ?? urlString }
    var tint: Color { Color(hex: tintHex) }

    /// Adres, od którego startuje instancja: ostatni odwiedzony albo adres bazowy.
    var startURL: URL? {
        if let last = lastURLString.flatMap(URL.init(string:)),
           ["http", "https"].contains(last.scheme?.lowercased()) {
            return last
        }
        return url
    }
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        self.init(
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255
        )
    }
}
