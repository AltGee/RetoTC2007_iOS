//
//  PreferenceView.swift
//

import SwiftUI
import UserNotifications

struct PreferenceView: View {

    // True when the user turned on "Notificaciones push" but iOS has them blocked:
    // shows an alert that takes them to Settings.
    @State private var showBlockedAlert = false

    let showDummtTopBar : Bool
    let showDummyBottomBar : Bool

    
    // Saved switch; the last onboarding step sets it ("Activar notificaciones" / "Ahora no").
    @AppStorage("notificationsEnabled") private var notificationsEnabled = false
    
    // Saved "Temas de interés"; the onboarding (InterestsView) fills the same keys.
    @AppStorage("interestScholarship") private var anunciosBecarios = true
    @AppStorage("interestApplicants") private var anunciosAspirantes = true
    @AppStorage("interestGeneral") private var anunciosGenerales = true
    
    // Saved "reduce motion" switch; ferApp reads the same key and turns off animations app-wide.
    @AppStorage("reduceMotion") private var reducirMovimiento = false
    
    // Saved theme; ferApp reads the same key and applies it to the whole app.
    @AppStorage("appearance") private var appearance = AppAppearance.system

    // Saved text size; ferApp reads the same key and applies it to the whole app.
    @AppStorage("textSize") private var textSize = AppTextSize.normal
    
    var body: some View {
        

        // Needed so the bell can open NotificationsView.
        NavigationStack {
        ZStack {
            // Theme background: adapts to light and dark mode.
            Color.ferBackground.ignoresSafeArea()
            
            VStack (spacing: 20) {
                    
                
                // Top Bar
                // Same header as the other tabs (title + bell), with the same 20-point margin.
                if showDummtTopBar {
                    ScreenHeader(title: "Preferencias")
                        .padding(.horizontal, 20)
                        .readableWidth()
                }
                
                // Main Content
                ScrollView (showsIndicators: false) {
                    VStack (spacing: 20) {
                        
                        SettingHeadline(title: "Notificaciones", description: "Elige cómo quieres enterarte de las novedades")
                        SettingField(title: "Notificaciones push", description: "Recibe avisos directamente en tu celular.", isOn: $notificationsEnabled)
                        
                        SettingHeadline(title: "Temas de interés", description: "Selecciona qué publicaciones te interesan")
                        SettingField(title: "Anuncios para becarios", description: "Renovaciones, requisitos y recordatorios", isOn: $anunciosBecarios)
                        SettingField(title: "Anuncios para aspirantes", description: "Convocatorias y procesos de solicitud", isOn: $anunciosAspirantes)
                        SettingField(title: "Avisos generales", description: "Eventos y noticias de la fundación", isOn: $anunciosGenerales)
                        
                        SettingHeadline(title: "Apariencia", description: "Elige cómo se ve la aplicación")
                        Picker("Apariencia", selection: $appearance) {
                            ForEach(AppAppearance.allCases) { option in
                                Text(option.displayName).tag(option)
                            }
                        }
                        .pickerStyle(.segmented)
                        
                        SettingHeadline(title: "Accesibilidad", description: "Ajusta la app para leerla con más comodidad")
                        Picker("Tamaño de texto", selection: $textSize) {
                            ForEach(AppTextSize.allCases) { option in
                                Text(option.displayName).tag(option)
                            }
                        }
                        .pickerStyle(.segmented)
                        
                        SettingField(title: "Reducir el movimiento", description: "Quita las animaciones que deslizan o agrandan elementos", isOn: $reducirMovimiento)
                        
                        SettingHeadline(title: "Acerca de la fundación", description: "Conoce más de la fundación y síguenos en redes sociales")
                        
                            
                        InfoTable()
                    }
                    // 20 points from the edge, same as the header and every other screen.
                    .padding(.horizontal, 20)
                    .padding(.bottom, 24)
                    // Centered column on big screens (iPad, landscape).
                    .readableWidth()
                }


                if showDummyBottomBar {
                    Spacer()
                    BottomBarTemp()
                }
            }
        }
        // Own top bar, so the system bar stays hidden (same as Inicio and Anuncios).
        .toolbar(.hidden, for: .navigationBar)
        .withTabBar() // only on this first screen: notifications cover it
        // Turning the push switch on asks iOS for permission (the alert only shows the first time).
        .onChange(of: notificationsEnabled) { _, isOn in
            if isOn {
                Task { await askPermission() }
            }
        }
        .alert("Notificaciones desactivadas", isPresented: $showBlockedAlert) {
            Button("Abrir Configuración") {
                // Opens this app's notification settings in iOS Settings.
                if let url = URL(string: UIApplication.openNotificationSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Para recibir avisos, permite las notificaciones de FER Movil en Configuración.")
        }
        }
    }

    // If iOS doesn't allow notifications (the user said "No permitir" before), the switch
    // goes back to off and the alert explains how to allow them.
    private func askPermission() async {
        let granted = (try? await UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .badge, .sound])) ?? false
        if !granted {
            notificationsEnabled = false
            showBlockedAlert = true
        }
    }
}


struct SettingHeadline : View {
    
    let title: String
    let description: String
    
    var body: some View {
        HStack {
            VStack (alignment: .leading, spacing: 8){
                // Same section label as Inicio and Notificaciones.
                SectionLabel(text: title)
                Text(description)
                    .font(.openSans(.caption))
                    .foregroundStyle(Color.ferOnSurfaceVariant)
            }
            Spacer()
        }
    }
    
}

struct SettingField : View{
    
    let title: String
    let description: String
    @Binding var isOn: Bool
    
    var body: some View {
        HStack (spacing: 20) {
            VStack (alignment: .leading, spacing: 8) {
                Text(title)
                    .font(.openSans(.headline, weight: .bold))
                    .foregroundStyle(Color.ferOnSurface)
                Text(description)
                    .font(.openSans(.caption))
                    .foregroundStyle(Color.ferOnSurfaceVariant)
            }
            Spacer()
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(Color.ferPrimary)
        }
        Divider()
            .overlay(Color.ferOutlineVariant)
    }
}


struct BottomBarTemp : View {
    
    var body : some View {
        HStack()
        {
            Spacer()
            BottomButtonTemp(name: "Anuncios", icon: "megaphone")
            Spacer()
            BottomButtonTemp(name: "Inicio", icon: "house")
            Spacer()
            BottomButtonTemp(name: "Preferencias", icon: "gearshape", selected: true)
            Spacer()
        }
        .frame(maxHeight: 0)
    }
    
}

struct BottomButtonTemp : View {
    let name : String
    let icon : String
    var selected : Bool = false
    
    var body : some View {
        VStack(spacing: 5) {
            Image(systemName: selected ? "\(icon).fill" : icon )
                .font(.title)
                .foregroundStyle( selected ? Color.ferPrimary : Color.ferOnSurfaceVariant )
            Text(name)
                .foregroundStyle( selected ? Color.ferPrimary : Color.ferOnSurfaceVariant)
        }
    }
    
}

struct InfoTable : View {
    
    var body : some View {
        // Card color of the theme (white in light mode, dark blue in dark mode).
        let bg = Color.ferSurface
        ZStack {
            bg.clipShape(RoundedRectangle(cornerRadius: 8))
            VStack (spacing: 20)
            {
                Text("Fundación Esposos Rodríguez")
                    .font(.openSans(.title3, weight: .semibold))
                    .foregroundStyle(Color.ferOnSurface)
                // Each row opens its link: the web ones in Safari (or the Facebook/Instagram app
                // if installed) and "tel:" in the Phone app. The URLs come from fer.org.mx.
                InfoTableRow(icon: "globe", title: "Sitio web", secondary: "fer.org.mx",
                             url: URL(string: "https://fer.org.mx/")!)
                InfoTableRow(icon: "phone", title: "Llamar", secondary: "(662) 212 - 1453",
                             url: URL(string: "tel:6622121453")!)
                InfoTableRow(icon: "globe", title: "Facebook", secondary: "fer.org.mx",
                             url: URL(string: "https://www.facebook.com/fer.org.mx/")!)
                InfoTableRow(icon: "globe", title: "Instagram", secondary: "@fundacionespososrodriguez",
                             url: URL(string: "https://www.instagram.com/fundacionespososrodriguez/")!)
            }
            .padding()
        }
    }
}

struct InfoTableRow : View {
    let icon : String
    let title : String
    let secondary : String
    let url : URL   // Where the row takes you when tapped.

    var body : some View {
        Divider()
            .overlay(Color.ferOutlineVariant)
        // Link opens the URL with the system (Safari, Phone, or the matching app).
        Link(destination: url) {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundStyle(Color.ferSurface)
                .frame(width: 45, height: 45)
                .background(Color.ferPrimary)
                .clipShape(Circle())
            VStack (alignment: .leading) {
                Text(title)
                    .font(.openSans(.headline))
                    .foregroundStyle(Color.ferOnSurface)
                Text(secondary)
                    .foregroundStyle(Color.ferOnSurfaceVariant)
                    .font(.openSans(.subheadline))
            }
            Spacer()
            Image(systemName: "link")
                .font(.system(size: 20))
                .foregroundStyle(Color.ferOnSurfaceVariant)

        }
        // Makes the empty space of the row (the Spacer) tappable too.
        .contentShape(Rectangle())
        }
    }
}

#Preview {
    PreferenceView(showDummtTopBar: true, showDummyBottomBar: true)
        .environment(AppModel(repository: PreviewRepository()))
}
