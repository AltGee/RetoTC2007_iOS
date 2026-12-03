//
//  NotificationsPermissionView.swift
//  fer
//
//  Last onboarding step (3 of 3): asks if the user wants notifications.
//  "Activar notificaciones" shows the iOS permission alert; "Ahora no" skips it.
//  Either way the answer is saved in "notificationsEnabled" (the same switch as
//  Preferencias > Notificaciones push) and the onboarding ends.
//

import SwiftUI
import UserNotifications

struct NotificationsPermissionView: View {
    var onFinish: () -> Void = {}

    // Same key as the "Notificaciones push" switch in PreferenceView.
    @AppStorage("notificationsEnabled") private var notificationsEnabled = false

    // True while the iOS alert is on screen, so the buttons can't be tapped twice.
    @State private var isAsking = false

    var body: some View {
        VStack(spacing: 16) {
            // Third dot of three, like the other onboarding steps.
            HStack {
                StepIndicator(total: 3, current: 2)
                Spacer()
            }
            .padding(.bottom, 40)

            // Bell on a pale circle.
            Image(systemName: "bell")
                .font(.system(size: 40, weight: .regular))
                .foregroundStyle(Color.ferOnSurface)
                .frame(width: 112, height: 112)
                .background(Circle().fill(Color.ferPrimaryContainer))
                .accessibilityHidden(true)
                .padding(.bottom, 16)

            Text("No te pierdas ningún aviso")
                .font(.openSans(.title, weight: .bold))
                .foregroundStyle(Color.ferOnSurface)
                .multilineTextAlignment(.center)

            Text("Te avisaremos cuando haya nuevas publicaciones, fechas límite o recordatorios de los temas que elegiste.")
                .font(.openSans(.body))
                .foregroundStyle(Color.ferOnSurfaceVariant)
                .multilineTextAlignment(.center)

            Spacer()

            Button {
                Task { await activate() }
            } label: {
                Text("Activar notificaciones")
                    .font(.openSans(.headline))
                    .foregroundStyle(Color.ferSurface)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.ferPrimary)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)

            Button {
                notificationsEnabled = false
                onFinish()
            } label: {
                Text("Ahora no")
                    .font(.openSans(.headline))
                    .foregroundStyle(Color.ferPrimary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
            }
            .buttonStyle(.plain)
        }
        .disabled(isAsking)
        .padding()
        // On big screens everything stays in a centered column.
        .readableWidth()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.ferBackground.ignoresSafeArea())
    }

    // Shows the iOS alert ("fer quiere enviarte notificaciones") and saves the answer.
    // If the user already answered before, iOS doesn't show it again and just returns that answer.
    private func activate() async {
        isAsking = true
        let granted = (try? await UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .badge, .sound])) ?? false
        notificationsEnabled = granted
        isAsking = false
        onFinish()
    }
}

#Preview {
    NotificationsPermissionView()
}
