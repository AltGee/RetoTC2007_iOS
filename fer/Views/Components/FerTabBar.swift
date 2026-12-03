import SwiftUI

struct FerTabBar: View {
    @Binding var seleccion: AppTab
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    // .compact when there is little height (iPhone in landscape).
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Color.ferOutlineVariant)
                .frame(height: 1)

            HStack(spacing: 0) {
                ForEach(AppTab.allCases) { tab in
                    FerTabItem(tab: tab, seleccionado: tab == seleccion) {
                        withAnimation(reduceMotion ? nil : .spring(response: 0.35, dampingFraction: 0.75)) {
                            seleccion = tab
                        }
                    }
                }
            }
            // Shorter bar in iPhone landscape so the content has more room.
            .frame(height: verticalSizeClass == .compact ? 58 : 76)
            .padding(.horizontal, 12)
        }

        .background(Color.ferSurface.ignoresSafeArea(edges: .bottom))
    }
}

private struct FerTabItem: View {
    let tab: AppTab
    let seleccionado: Bool
    let accion: () -> Void

    var body: some View {
        Button(action: accion) {
            VStack(spacing: 4) {
                ZStack {
                    Capsule()
                        .fill(Color.ferPrimaryContainer)
                        .frame(width: seleccionado ? 64 : 28, height: 36)
                        .opacity(seleccionado ? 1 : 0)

                    Image(systemName: seleccionado ? tab.iconoActivo : tab.icono)
                        .font(.system(size: 22))
                        .foregroundStyle(seleccionado ? Color.ferOnPrimaryContainer : Color.ferOnSurfaceVariant)
                }
                .frame(width: 68, height: 36)

                Text(tab.titulo)
                    // System font like the rest of the app; .caption is 12 points and grows with text size.
                    .font(.caption.weight(seleccionado ? .bold : .regular))
                    .foregroundStyle(seleccionado ? Color.ferPrimary : Color.ferOnSurfaceVariant)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle()) 
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(tab.titulo)
        .accessibilityAddTraits(seleccionado ? .isSelected : [])
    }
}

#Preview {
    @Previewable @State var tab: AppTab = .inicio
    VStack {
        Spacer()
        FerTabBar(seleccion: $tab)
    }
    .background(Color.ferBackground)
}
