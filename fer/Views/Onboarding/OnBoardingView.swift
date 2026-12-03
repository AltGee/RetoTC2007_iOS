import SwiftUI


struct ContentView: View {
    @AppStorage("onboardingCompleted")
    private var onboardingCompleted = false
    
    @State private var paso = 0

    // Shared model: the onboarding sets which tab Anuncios opens on.
    @Environment(AppModel.self) private var model

    var body: some View {
        if onboardingCompleted {
            MainTabView()
        } else if paso == 0 {
            WelcomeView {
                paso = 1
            }
        } else if paso == 1 {
            InterestsView {
                paso = 2
            }
        } else {
            // Step 3: notifications. Its two buttons end the onboarding.
            NotificationsPermissionView {
                // AppModel was created before the interests were chosen, so Anuncios
                // picks its first tab again now (Aspirantes if the user only follows Aspirantes).
                model.announcements.type = Interests.preferredAnnouncementsType()
                onboardingCompleted = true
            }
        }
    }
}

struct WelcomeView: View {
    var onStart: () -> Void = {}

    var body: some View {
        ZStack {
            BrandBackground()
                .ignoresSafeArea()
            VStack(spacing: 0) {
                Spacer()
                LogoView()
                    .frame(width: 200, height: 200)
                Spacer().frame(height: 48)

                Text("Toda la información de la Fundación, en un solo lugar")
                    // scaledFont: grows with the text size of the phone and of Preferencias.
                    .scaledFont(size: 26, weight: .bold)
                    .lineSpacing(8)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
            
                Spacer().frame(height: 12)
                Text("Avisos, convocatorias y fechas importantes, directo en tu celular.")
                    .scaledFont(size: 16)
                    .lineSpacing(10)
                    .foregroundStyle(.white.opacity(0.85))
                    .multilineTextAlignment(.center)
                Spacer()
                Button(action: onStart) {
                    Text("Comenzar")
                        .scaledFont(size: 14, weight: .semibold)
                        .foregroundStyle(Color.ferNavy)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(.white, in: Capsule())
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 24)
            // On big screens the text and the "Comenzar" button stay in a centered column.
            .readableWidth()
        }
    }
}

struct LogoView: View {
    var body: some View {
        Image("logo_fer")
            .resizable()
            .scaledToFit()
            // The logo has its own square blue background: rounded corners and a soft
            // shadow make it look like a card on purpose, instead of a box.
            .clipShape(RoundedRectangle(cornerRadius: 28))
            .shadow(color: .black.opacity(0.25), radius: 16, y: 8)
    }
}

struct BrandBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.ferNavyBright, .ferNavy, .ferNavyDeep],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Canvas { context, size in
                let w = size.width
                let h = size.height
                let facet = GraphicsContext.Shading.color(.white.opacity(0.05))

                context.fill(polygon([
                    CGPoint(x: 0, y: h * 0.62),
                    CGPoint(x: w * 0.55, y: h * 0.80),
                    CGPoint(x: 0, y: h)
                ]), with: facet)

                context.fill(polygon([
                    CGPoint(x: w, y: h * 0.70),
                    CGPoint(x: w * 0.35, y: h),
                    CGPoint(x: w, y: h)
                ]), with: facet)

                context.fill(polygon([
                    CGPoint(x: w * 0.6, y: 0),
                    CGPoint(x: w, y: 0),
                    CGPoint(x: w, y: h * 0.25)
                ]), with: .color(.white.opacity(0.04)))
            }
        }
    }
}

private func polygon(_ points: [CGPoint]) -> Path {
    var path = Path()
    guard let first = points.first else { return path }
    path.move(to: first)
    for point in points.dropFirst() {
        path.addLine(to: point)
    }
    path.closeSubpath()
    return path
}

#Preview {
    ContentView()
        .environment(AppModel(repository: PreviewRepository()))
}
