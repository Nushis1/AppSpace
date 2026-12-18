import Foundation

struct CatalogEntry: Identifiable, Hashable {
    let name: String
    let urlString: String
    let symbol: String
    let tintHex: String

    var id: String { urlString }

    var host: String { URL(string: urlString)?.host(percentEncoded: false) ?? urlString }

    static let all: [CatalogEntry] = [
        .init(name: "YouTube", urlString: "https://m.youtube.com", symbol: "play.rectangle.fill", tintHex: "#FF453A"),
        .init(name: "Reddit", urlString: "https://www.reddit.com", symbol: "bubble.left.and.bubble.right.fill", tintHex: "#FF9F0A"),
        .init(name: "GitHub", urlString: "https://github.com", symbol: "chevron.left.forwardslash.chevron.right", tintHex: "#636366"),
        .init(name: "Wikipedia", urlString: "https://en.wikipedia.org", symbol: "book.closed.fill", tintHex: "#0A84FF"),
        .init(name: "Notion", urlString: "https://www.notion.so", symbol: "doc.text.fill", tintHex: "#1C1C1E"),
        .init(name: "Spotify", urlString: "https://open.spotify.com", symbol: "music.note", tintHex: "#30D158"),
        .init(name: "Pinterest", urlString: "https://www.pinterest.com", symbol: "pin.fill", tintHex: "#FF375F"),
        .init(name: "Hacker News", urlString: "https://news.ycombinator.com", symbol: "newspaper.fill", tintHex: "#FF9F0A"),
    ]
}
