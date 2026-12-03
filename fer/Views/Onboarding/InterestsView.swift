//
//  ContentView.swift
//  PantallaIntereses
//
//  Created by MAC on 24/11/26.
//

import SwiftUI

struct InterestsView: View {
    let advertisements = Interest(title: "Anuncios generales", description: "Eventos, noticias y avisos de la Fundación")
    let interns = Interest(title:  "Becarios", description: "Renovaciones, requisitos y recordatorios")
    let applicants = Interest(title: "Aspirantes", description: "Convocatorias y procesos de solicitud")
    
    var onContinue: () -> Void = {}
    
    @State private var selected_items : Set<String> = []

    // "Continuar" works only after choosing at least one option.
    private var canContinue: Bool { !selected_items.isEmpty }

    var body: some View {
        
        VStack (alignment:.leading, spacing:16 ){
            StepIndicator(total : 3,current : 1).padding(.bottom, 40)
            Text("¿Que te interesa?")
                .font(.largeTitle.bold())
                .foregroundStyle(Color.ferOnSurface)
            Text("Elige al menos una opción. Recibirás avisos solo de lo que elijas y puedes cambiarlo después en Preferencias.")
                .font(.body)
                .padding(.bottom, 16)
                .foregroundStyle(Color.ferOnSurfaceVariant)
            InterestCard(interest: advertisements,
                           icon: "megaphone.fill",
                           selected: selected_items.contains(advertisements.title))
            .onTapGesture { change(advertisements) }
            
            InterestCard(interest: interns,
                           icon: "graduationcap.fill",
                           selected: selected_items.contains(interns.title))
            .onTapGesture { change(interns) }
            
            InterestCard(interest: applicants,
                           icon: "doc.text.fill",
                           selected: selected_items.contains(applicants.title))
            .onTapGesture { change(applicants) }
            
            Spacer()
            HStack(){
                Spacer()
                // Enabled: filled with the primary color.
                // Disabled (nothing chosen yet): gray, so it doesn't look tappable.
                Button {
                    onContinue()
                } label: {
                    Text("Continuar")
                        .font(.headline)
                        .foregroundStyle(canContinue ? Color.ferSurface : Color.ferOnSurfaceVariant)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 14)
                        .background(canContinue ? Color.ferPrimary : Color.ferOutlineVariant)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain) // the colors above are the only ones (no system tint or dimming)
                .disabled(!canContinue)
                Spacer()
            }
            Spacer()
            
        }
        .padding()
        // On big screens the options stay in a centered column instead of edge to edge.
        .readableWidth()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // Theme background (the old .backgroundStyle didn't paint anything).
        .background(Color.ferBackground.ignoresSafeArea())
        
        
    }
    
    func change(_ interest: Interest) {
        if selected_items.contains(interest.title) {
            selected_items.remove(interest.title)
            } else {
                selected_items.insert(interest.title)
            }
        }
}

struct StepIndicator: View {
    let total : Int
    let current : Int
    
    var body: some View {
        HStack(spacing:6){
            ForEach(0..<total, id: \.self){ i in
                Capsule()
                    .fill(i <= current ? Color.ferPrimary : Color.ferOutlineVariant)
                    .frame(width: i == current ? 28:8, height: 8)
            }
        }
    }
}

struct Interest {
    let title: String
    let description: String
}

struct InterestCard: View {
    let interest: Interest
    let icon: String
    let selected : Bool
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(selected ? Color.ferSurface : Color.ferPrimary)
                .frame(width: 56, height: 56)
                .background(Circle().fill(selected ? Color.ferPrimary : Color.ferPrimaryContainer))
            VStack(alignment: .leading, spacing: 4) {
                Text(interest.title)
                    .font(.headline)
                    .foregroundStyle(Color.ferOnSurface)
                Text(interest.description)
                    .font(.subheadline)
                    .foregroundStyle(Color.ferOnSurfaceVariant)
            }
            Spacer()
            Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                            .font(.title)
                            .foregroundStyle(selected ? Color.ferPrimary : Color.ferOnSurfaceVariant)
        }
        .padding()
        .background(selected ? Color.ferPrimaryContainer : Color.ferSurface)
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(selected ? Color.ferPrimary : Color.ferOutlineVariant, lineWidth: 2)
                )
    }
}

#Preview {
    InterestsView()
}
