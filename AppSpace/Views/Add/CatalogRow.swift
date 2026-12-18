import SwiftUI

struct CatalogRow: View {
    let entry: CatalogEntry
    let isRecentlyAdded: Bool
    let onAdd: () -> Void

    var body: some View {
        Button(action: onAdd) {
            HStack(spacing: 14) {
                Image(systemName: entry.symbol)
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(Color(hex: entry.tintHex).gradient, in: .rect(cornerRadius: 10, style: .continuous))
                    .accessibilityHidden(true)
                VStack(alignment: .leading) {
                    Text(entry.name)
                        .foregroundStyle(.primary)
                    Text(entry.host)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: isRecentlyAdded ? "checkmark.circle.fill" : "plus.circle.fill")
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(isRecentlyAdded ? Color.green : Color.accentColor)
                    .contentTransition(.symbolEffect(.replace))
                    .accessibilityHidden(true)
            }
        }
        .accessibilityLabel("Add \(entry.name)")
    }
}
