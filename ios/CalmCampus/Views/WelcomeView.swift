import SwiftUI

/// First launch: what CalmCampus is, then the optional Apple Health step. The iOS permission
/// sheet only opens when the person taps "Connect Apple Health"; "Not now" skips it.
struct WelcomeView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(HealthModel.self) private var health
    @State private var showHealthStep = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(settings.text(.welcomeLead)).font(.title3)
                    ForEach([S.welcomePoint1, .welcomePoint2, .welcomePoint3, .welcomePoint4], id: \.self) { point in
                        Label(settings.text(point), systemImage: "checkmark")
                    }
                    LanguagePicker().pickerStyle(.menu)
                    Button(settings.text(.welcomeStart)) {
                        // Without Apple Health on this device there is nothing to ask.
                        if health.state == .unavailable || settings.healthConnected {
                            settings.welcomeSeen = true
                        } else {
                            showHealthStep = true
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }
                .padding()
            }
            .navigationTitle(settings.text(.welcomeTitle))
            .navigationDestination(isPresented: $showHealthStep) { WelcomeHealthStep() }
        }
        .disclaimerFooter()
    }
}

private struct WelcomeHealthStep: View {
    @Environment(AppSettings.self) private var settings
    @Environment(HealthModel.self) private var health
    @State private var connecting = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Image(systemName: "heart.text.square")
                    .font(.largeTitle)
                    .foregroundStyle(.tint)
                    .accessibilityHidden(true)
                Text(settings.text(.welcomeHealthBody))
                Text(settings.text(.healthAccessNote)).font(.footnote).foregroundStyle(.secondary)
                Button(settings.text(.healthConnect)) {
                    connecting = true
                    settings.healthConnected = true
                    Task {
                        await health.connect()
                        settings.welcomeSeen = true
                    }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(connecting)
                Button(settings.text(.welcomeHealthNotNow)) { settings.welcomeSeen = true }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                    .disabled(connecting)
            }
            .padding()
        }
        .navigationTitle(settings.text(.welcomeHealthTitle))
    }
}
