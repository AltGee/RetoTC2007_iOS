//
//  SkeletonViews.swift
//  fer
//
//  Empty gray versions of the cards, shown while a list loads (see FeedStatus).
//  They have the same size and corners as the real cards, so nothing jumps when the data arrives.
//

import SwiftUI

// One gray block. Every skeleton is made of these.
struct SkeletonBlock: View {
    var width: CGFloat? = nil   // nil = as wide as it can
    var height: CGFloat = 14
    var cornerRadius: CGFloat = 6

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(Color.ferOnSurfaceVariant.opacity(0.15))
            .frame(width: width, height: height)
            .frame(maxWidth: width == nil ? .infinity : nil, alignment: .leading)
    }
}

// Same shape as AnnouncementCardView: title + date, three lines of text and the image.
struct SkeletonCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                SkeletonBlock(width: 180, height: 18)
                Spacer()
                SkeletonBlock(width: 70, height: 12)
            }
            SkeletonBlock()
            SkeletonBlock()
            SkeletonBlock(width: 200)
            SkeletonBlock(height: 180, cornerRadius: 14)
                .padding(.top, 4)
        }
        .padding(16)
        .background(Color.ferSurface)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

// Same shape as FeaturedCard (Inicio): one big block with the text lines at the bottom.
struct SkeletonFeaturedCard: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(Color.ferOnSurfaceVariant.opacity(0.12))
            .frame(height: 300)
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 8) {
                    SkeletonBlock(width: 140, height: 12)
                    SkeletonBlock(width: 240, height: 22)
                    SkeletonBlock(height: 14)
                }
                .padding(20)
            }
    }
}

// Same shape as NotificationCardView: round icon, title + date and two lines of text.
struct SkeletonNotificationCard: View {
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(Color.ferOnSurfaceVariant.opacity(0.15))
                .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    SkeletonBlock(width: 140, height: 15)
                    Spacer()
                    SkeletonBlock(width: 60, height: 11)
                }
                SkeletonBlock()
                SkeletonBlock(width: 160)
            }
        }
        .padding(14)
        .background(Color.ferSurface)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// Gently fades the skeleton in and out so it looks alive.
// It stays still if the user asked for less motion (iOS setting or "Reducir el movimiento").
private struct SkeletonPulse: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    @AppStorage("reduceMotion") private var appReduceMotion = false
    @State private var dimmed = false

    func body(content: Content) -> some View {
        content
            .opacity(dimmed ? 0.5 : 1)
            .onAppear {
                guard !systemReduceMotion && !appReduceMotion else { return }
                withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                    dimmed = true
                }
            }
            // VoiceOver says "Cargando" instead of reading empty shapes.
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Cargando")
    }
}

extension View {
    func skeletonPulse() -> some View {
        modifier(SkeletonPulse())
    }
}

#Preview {
    ScrollView {
        VStack(spacing: 20) {
            SkeletonFeaturedCard()
            SkeletonCard()
            SkeletonNotificationCard()
        }
        .padding(20)
        .skeletonPulse()
    }
    .background(Color.ferBackground)
}
