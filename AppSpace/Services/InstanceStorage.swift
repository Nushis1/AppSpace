import Foundation
import WebKit

/// Zarządzanie izolowanymi danymi instancji.
enum InstanceStorage {
    /// Osobny, trwały magazyn danych przypisany do UUID instancji.
    @MainActor
    static func dataStore(for id: UUID) -> WKWebsiteDataStore {
        WKWebsiteDataStore(forIdentifier: id)
    }

    /// Czyści wszystkie dane instancji (ciasteczka, localStorage, IndexedDB, cache...).
    /// Instancja po resecie startuje jak świeża.
    @MainActor
    static func reset(id: UUID) async {
        let store = dataStore(for: id)
        await store.removeData(
            ofTypes: WKWebsiteDataStore.allWebsiteDataTypes(),
            modifiedSince: .distantPast
        )
    }

    /// Czyści dane i usuwa sam magazyn z dysku. Usunięcie magazynu nie powiedzie się,
    /// dopóki korzysta z niego żywy WKWebView - wtedy dane i tak są już wyczyszczone,
    /// a osierocony magazyn sprząta `removeOrphans` przy następnym starcie.
    @MainActor
    static func destroy(id: UUID) async {
        await reset(id: id)
        try? await WKWebsiteDataStore.remove(forIdentifier: id)
    }

    /// Usuwa magazyny, które nie należą do żadnej istniejącej instancji.
    @MainActor
    static func removeOrphans(keeping known: Set<UUID>) async {
        for id in await WKWebsiteDataStore.allDataStoreIdentifiers where !known.contains(id) {
            await destroy(id: id)
        }
    }
}
