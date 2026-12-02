//
//  HomeView.swift
//  fer
//
import SwiftUI

struct HomeView: View {

    // Shared notifications, used by the bell in the header.
    @Binding var notifications: [NotificationItem]

    // Sample data
    let announcements = [
        Announcement(
            id: 10,
            title: "Taller de desarrollo profesional",
            category: "Generales",
            date: "Hace 3 días",
            description: "Participa en los talleres y actividades que preparamos para nuestra comunidad. Aprenderás a armar tu currículum y a prepararte para entrevistas de trabajo.",
            image: "convocatoria"
        ),
        Announcement(
            id: 11,
            title: "Renovación de becas 2026",
            category: "Becarios",
            date: "Hace 5 días",
            description: "Ya se encuentran disponibles las renovaciones.",
            image: "convocatoria"
        ),
        Announcement(
            id: 12,
            title: "Actividades de octubre",
            category: "Generales",
            date: "Hace 7 días",
            description: "Consulta las próximas actividades, eventos y novedades de la fundación. Habrá pláticas, convivencias y jornadas de voluntariado.",
            image: "convocatoria"
        ),
        Announcement(
            id: 13,
            title: "Cambio de horario en oficinas",
            category: "Generales",
            date: "Hace 2 semanas",
            description: "A partir del lunes, las oficinas de la fundación atenderán de 9:00 a 15:00 horas. Gracias por tu comprensión.",
            image: "convocatoria"
        )
    ]

    // Only general announcements are published on Home.
    var generalAnnouncements: [Announcement] {
        announcements.filter { $0.category == "Generales" }
    }

    var body: some View {

        NavigationStack {

            ScrollView(showsIndicators: false) {

                VStack(alignment: .leading, spacing: 20) {

                    header

                    // The first one is the most recent: it gets featured.
                    if let featured = generalAnnouncements.first {

                        SectionLabel(text: "Lo más reciente")

                        NavigationLink {
                            AnnouncementDetailView(announcement: featured)
                        } label: {
                            FeaturedCard(announcement: featured)
                        }
                        .buttonStyle(.plain)
                    }

                    // The rest go in the list below.
                    if generalAnnouncements.count > 1 {

                        SectionLabel(text: "Publicaciones recientes")
                            .padding(.top, 12)

                        ForEach(generalAnnouncements.dropFirst()) { announcement in
                            NavigationLink {
                                AnnouncementDetailView(announcement: announcement)
                            } label: {
                                HomeCard(announcement: announcement)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .background(Color.ferBackground)
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    var header: some View {

        HStack {

            Text("Inicio")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundStyle(Color.ferOnSurface)

            Spacer()

            NotificationBell(notifications: $notifications)
        }
        .padding(.top, 8)
    }
}

struct SectionLabel: View {

    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {

            Rectangle()
                .fill(Color.ferPrimary)
                .frame(width: 26, height: 2)

            Text(text.uppercased())
                .font(.system(size: 14, weight: .bold))
                .tracking(2)
                .foregroundStyle(Color.ferPrimary)
        }
    }
}

struct FeaturedCard: View {

    let announcement: Announcement

    var body: some View {

    
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: 300)
            .overlay(
                Image(announcement.image)
                    .resizable()
                    .scaledToFill()
            )
       
            .overlay(
                LinearGradient(
                    colors: [.clear, .black.opacity(0.85)],
                    startPoint: .center,
                    endPoint: .bottom
                )
            )
            .overlay(alignment: .bottomLeading) {

                VStack(alignment: .leading, spacing: 6) {

                    Text(announcement.date)
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.8))

                    Text(announcement.title)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.leading)

                    Text(announcement.description)
                        .font(.system(size: 15))
                        .foregroundStyle(.white.opacity(0.85))
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                .padding(20)
            }
            .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}


struct HomeCard: View {

    let announcement: Announcement

    var body: some View {

        VStack(alignment: .leading, spacing: 10) {

            HStack(alignment: .firstTextBaseline) {

                Text(announcement.title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color.ferOnSurface)
                    .multilineTextAlignment(.leading)

                Spacer()

                Text(announcement.date)
                    .font(.system(size: 13))
                    .foregroundStyle(Color.ferOnSurfaceVariant)
            }

            Text(announcement.description)
                .font(.system(size: 15))
                .foregroundStyle(Color.ferOnSurfaceVariant)
                .lineLimit(3)
                .multilineTextAlignment(.leading)

            Color.clear
                .frame(maxWidth: .infinity)
                .frame(height: 180)
                .overlay(
                    Image(announcement.image)
                        .resizable()
                        .scaledToFill()
                )
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .padding(.top, 4)
        }
        .padding(16)
        .background(Color.ferSurface)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .contentShape(Rectangle())
    }
}

#Preview {
    HomeView(notifications: .constant(NotificationItem.samples))
}
