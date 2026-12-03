//
//  FeedStatus.swift
//  fer
//
//  Message shown above a list while it loads, when it fails or when it is empty.
//  When the list has items it shows nothing.
//

import SwiftUI

struct FeedStatus<Skeleton: View>: View {
    let state: LoadState
    let isEmpty: Bool

    // What the "Reintentar" button does. nil = no button.
    var retry: (() async -> Void)? = nil

    // Empty cards shown while the list loads for the first time (see SkeletonViews.swift).
    @ViewBuilder var skeleton: () -> Skeleton

    var body: some View {
        switch state {
        case .loading where isEmpty:
            // Nothing to show yet: gray cards with the shape of the real ones.
            skeleton()
                .skeletonPulse()

        case .loading:
            // Reloading a list that already has items: keep them and show a small spinner.
            ProgressView()
                .frame(maxWidth: .infinity)

        case .failed:
            VStack(spacing: 12) {
                Text("No se pudo cargar la información.")
                    .foregroundStyle(Color.ferOnSurfaceVariant)

                if let retry {
                    Button("Reintentar") {
                        Task { await retry() }
                    }
                    .buttonStyle(.bordered)
                    .tint(Color.ferPrimary)
                }
            }
            .frame(maxWidth: .infinity)

        case .loaded where isEmpty:
            Text("No hay resultados.")
                .foregroundStyle(Color.ferOnSurfaceVariant)
                .frame(maxWidth: .infinity)

        case .loaded:
            EmptyView()
        }
    }
}
