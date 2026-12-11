import SwiftUI

struct SupportView: View {
    @Environment(AppSettings.self) private var settings

    private var institution: Institution? { SupportData.institution(id: settings.institutionID) }

    private func institutionName(_ language: AppLanguage) -> String {
        switch settings.institutionID {
        case nil: settings.text(.institutionNone)
        case "other": settings.text(.institutionOther)
        default: institution?.name.resolve(language) ?? settings.text(.institutionNone)
        }
    }

    var body: some View {
        @Bindable var settings = settings
        let language = settings.language
        NavigationStack {
            Screen(spacing: 24) {
                Text(settings.text(.supportLead))
                    .font(.title3)
                    .foregroundStyle(Color.ccMuted)
                    .fixedSize(horizontal: false, vertical: true)

                Card(fill: .ccTerracottaWash) {
                    Label {
                        Text(settings.text(.emergencyIntro))
                            .font(.headline)
                            .fixedSize(horizontal: false, vertical: true)
                    } icon: {
                        Image(systemName: "phone.fill").foregroundStyle(Color.ccTerracotta)
                    }
                    if let url = URL(string: "tel:112") {
                        Link(destination: url) {
                            Label("\(settings.text(.call)) 112", systemImage: "phone.fill")
                        }
                        .buttonStyle(CallButtonStyle())
                    }
                }

                Section {
                    Card {
                        Menu {
                            Picker(settings.text(.institutionHeading), selection: $settings.institutionID) {
                                Text(settings.text(.institutionNone)).tag(String?.none)
                                ForEach(SupportData.institutions) { item in
                                    Text(item.name.resolve(language)).tag(String?.some(item.id))
                                }
                                Text(settings.text(.institutionOther)).tag(String?.some("other"))
                            }
                        } label: {
                            HStack {
                                Text(institutionName(language))
                                    .font(.headline)
                                    .foregroundStyle(Color.ccInk)
                                    .multilineTextAlignment(.leading)
                                Spacer()
                                Image(systemName: "chevron.up.chevron.down")
                                    .font(.footnote.weight(.semibold))
                                    .foregroundStyle(Color.ccSage)
                            }
                            .padding(.horizontal, 14)
                            .frame(minHeight: 48)
                            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.ccSageWash))
                        }
                        .accessibilityLabel(settings.text(.institutionHeading))
                        .accessibilityValue(institutionName(language))
                        Text(settings.text(.institutionHelp))
                            .font(.footnote)
                            .foregroundStyle(Color.ccMuted)
                            .fixedSize(horizontal: false, vertical: true)
                        if settings.institutionID == "other" {
                            Text(settings.text(.institutionOtherAdvice)).fixedSize(horizontal: false, vertical: true)
                        }
                    }
                } header: {
                    SectionTitle(text: settings.text(.institutionHeading))
                }

                if let institution {
                    Section {
                        if let advice = institution.advice {
                            Text(advice.resolve(language)).fixedSize(horizontal: false, vertical: true)
                        }
                        ForEach(institution.services) { ServiceCard(service: $0) }
                        ForEach(institution.campusLines) { LineCard(line: $0) }
                    } header: {
                        SectionTitle(text: settings.text(.institutionServices))
                    }
                }

                Section {
                    ForEach(SupportData.nationalLines) { LineCard(line: $0) }
                } header: {
                    SectionTitle(text: settings.text(.nationalHeading))
                }
            }
            .disclaimerFooter()
            .navigationTitle(settings.text(.supportScreenTitle))
        }
    }
}

private struct SectionTitle: View {
    let text: String
    var body: some View {
        Text(text).font(.ccTitle3).accessibilityAddTraits(.isHeader).padding(.bottom, -8)
    }
}

private struct ServiceCard: View {
    let service: SupportService
    @Environment(AppSettings.self) private var settings

    var body: some View {
        let language = settings.language
        Card {
            Text(service.name.resolve(language)).font(.headline)
            Text(service.purpose.resolve(language)).fixedSize(horizontal: false, vertical: true)
            if let note = service.note {
                Text(note.resolve(language)).font(.footnote).foregroundStyle(Color.ccMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let hours = service.hours {
                Label(hours.resolve(language), systemImage: "clock").font(.footnote).foregroundStyle(Color.ccMuted)
            }
            VStack(spacing: 8) {
                if let phone = service.phone, let url = URL(string: "tel:" + phone.filter { !$0.isWhitespace }) {
                    Link(destination: url) { Label("\(settings.text(.call)) \(phone)", systemImage: "phone") }
                }
                if let link = service.link, let url = URL(string: link.resolve(language)) {
                    Link(destination: url) { Label(settings.text(.website), systemImage: "safari") }
                }
                if let email = service.email, let url = URL(string: "mailto:" + email) {
                    Link(destination: url) { Label(email, systemImage: "envelope") }
                        .accessibilityLabel("\(settings.text(.email)): \(email)")
                }
            }
            .buttonStyle(ActionButtonStyle())
            .padding(.top, 4)
        }
    }
}

private struct LineCard: View {
    let line: EmergencyLine
    @Environment(AppSettings.self) private var settings

    var body: some View {
        let language = settings.language
        Card {
            Text(line.label.resolve(language)).font(.headline)
            Text(line.detail.resolve(language)).font(.subheadline).foregroundStyle(Color.ccMuted)
                .fixedSize(horizontal: false, vertical: true)
            if let url = URL(string: "tel:" + line.tel) {
                Link(destination: url) { Label("\(settings.text(.call)) \(line.number)", systemImage: "phone") }
                    .buttonStyle(ActionButtonStyle())
                    .padding(.top, 4)
            }
        }
    }
}

/// A compact full width row button for calling, opening a site or writing an email.
private struct ActionButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Color.ccSage)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .padding(.horizontal, 14)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.ccSageWash))
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

private struct CallButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(Color.ccCard)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(Capsule().fill(Color.ccTerracotta))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}
