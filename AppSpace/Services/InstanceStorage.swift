import Foundation
import WebKit

enum InstanceStorage {
    @MainActor
    static func dataStore(for id: UUID) -> WKWebsiteDataStore {
        WKWebsiteDataStore(forIdentifier: id)
    }

    @MainActor
    static func reset(id: UUID) async {
        await dataStore(for: id).removeData(
            ofTypes: WKWebsiteDataStore.allWebsiteDataTypes(),
            modifiedSince: .distantPast
        )
    }

    @MainActor
    static func destroy(id: UUID) async {
        await reset(id: id)
        try? await WKWebsiteDataStore.remove(forIdentifier: id)
    }

    @MainActor
    static func removeOrphans(keeping known: Set<UUID>) async {
        for id in await WKWebsiteDataStore.allDataStoreIdentifiers where !known.contains(id) {
            await destroy(id: id)
        }
    }
}
