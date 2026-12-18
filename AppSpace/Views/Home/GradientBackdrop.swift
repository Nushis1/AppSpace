import SwiftUI

struct GradientBackdrop: View {
    var body: some View {
        MeshGradient(
            width: 3,
            height: 3,
            points: [
                [0, 0], [0.5, 0], [1, 0],
                [0, 0.5], [0.5, 0.5], [1, 0.5],
                [0, 1], [0.5, 1], [1, 1],
            ],
            colors: [
                .indigo.opacity(0.25), .blue.opacity(0.12), .teal.opacity(0.2),
                .purple.opacity(0.12), .clear, .mint.opacity(0.12),
                .pink.opacity(0.18), .clear, .cyan.opacity(0.2),
            ]
        )
        .ignoresSafeArea()
    }
}
