//
//  NotificationCardView.swift
//  fer
//
//  Created by MAC on 27/11/26.
//

import Foundation
import SwiftUI

struct NotificationCardView: View {
    let item: NotificationItem
    var onTap: () -> Void
    
    private var isUnread: Bool {
        !item.isRead
    }

    // Notifications without a post (they open the sheet) get a filled navy circle,
    // the same as the one in NotificationDetailSheet.
    private var isStandalone: Bool {
        item.publicationId == nil
    }

    private var circleColor: Color {
        if isStandalone { return Color.ferPrimary }
        // Read cards are ferSurface, so their circle uses ferBackground to stay visible.
        return isUnread ? Color.ferPrimaryContainer : Color.ferBackground
    }

    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .top, spacing: 12){
                ZStack{
                    // Round icon background (same shape as the one in the detail sheet).
                    Circle()
                        .fill(circleColor)
                        .frame(width: 44, height: 44)

                    // On the navy circle the icon goes light (dark in dark mode), like the sheet.
                    Image(systemName: item.icon)
                        .font(.system(size:16, weight: .semibold))
                        .foregroundColor(isStandalone ? Color.ferSurface : Color.ferPrimary)
                }
                
                VStack (alignment: .leading, spacing: 4) {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        // Up to 2 lines, so long titles are read whole instead of cut with "…".
                        Text(item.title)
                            .scaledFont(size: 15, weight: .bold)
                            .foregroundColor(Color.ferOnSurface)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                        
                        Spacer()
                        
                        // Always in Spanish ("2 dic 2026"), no matter the phone's language.
                        // It is turned into a String first: Text(date, format:) ignores .locale and uses the phone's language.
                        Text(item.creationDate.formatted(.dateTime.day().month(.abbreviated).year().locale(Locale(identifier: "es_MX"))))
                            .font(.openSans(.caption))
                            .foregroundColor(Color.ferOnSurfaceVariant)
                        
                        if isUnread {
                            Circle()
                                .fill(Color.ferPrimary)
                                .frame(width: 7,height: 7)
                        }
                    }
                    
                    Text(item.message)
                        .scaledFont(size: 14)
                        .foregroundColor(Color.ferOnSurfaceVariant)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(isUnread ? Color.ferPrimaryContainer.opacity(0.45) : Color.ferSurface)
            // No border: the background color alone marks the card (and unread ones are tinted).
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }
}

struct NotificationDetailSheet: View {
    let item: NotificationItem
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 12) {
                ZStack{
                    Circle()
                        .fill(Color.ferPrimary)
                        .frame(width: 44,height: 44)
                    Image(systemName: item.icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Color.ferSurface)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.title)
                        .scaledFont(size: 18, weight: .bold)
                        .foregroundColor(Color.ferOnSurface)
                    
                    // Always in Spanish ("2 dic 2026"), no matter the phone's language.
                    // It is turned into a String first: Text(date, format:) ignores .locale and uses the phone's language.
                    Text(item.creationDate.formatted(.dateTime.day().month(.abbreviated).year().locale(Locale(identifier: "es_MX"))))
                        .scaledFont(size: 12)
                        .foregroundColor(Color.ferOnSurfaceVariant)
                }
            }
            Text(item.detailMessage ?? item.message)
                .scaledFont(size: 14)
                .foregroundColor(Color.ferOnSurface.opacity(0.88))
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
            
            Spacer()
            
            Button{
                dismiss()
            } label: {
                Text("Entendido")
                    .scaledFont(size: 15, weight: .semibold)
                    .foregroundColor(Color.ferSurface)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.ferPrimary)
                    .clipShape(Capsule())
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 24)
        .padding(.bottom, 16)
        .background(Color.ferSurface)
        .presentationDetents([.fraction(0.42), .medium])
        .presentationDragIndicator(.visible)
    }
}
    

