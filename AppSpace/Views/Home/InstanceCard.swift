import SwiftUI

struct InstanceCard: View {
    let instance: AppInstance

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Image(systemName: instance.symbol)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(instance.tint.gradient, in: .rect(cornerRadius: 12, style: .continuous))
                .accessibilityHidden(true)

            Spacer(minLength: 16)

            VStack(alignment: .leading, spacing: 2) {
                Text(instance.name)
                    .font(.headline)
                    .lineLimit(1)
                Text(instance.host)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                if let opened = instance.lastOpenedAt {
                    Text(opened, format: .relative(presentation: .named))
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                } else {
                    Text("New")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: 140, alignment: .leading)
        .padding(16)
        .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 28, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}
