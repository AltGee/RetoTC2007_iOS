//
//  FeedStatus.swift
//  fer
//
//  Message shown above a list while it loads, when it fails or when it is empty.
//  When the list has items it shows nothing.
//

import SwiftUI

struct FeedStatus: View {
    let state: LoadState
    let isEmpty: Bool

    // What the "Reintentar" button does. nil = no button.
    var retry: (() async -> Void)? = nil

    var body: some View {
        switch state {
        case .loading:
            ProgressView("Cargando…")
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
