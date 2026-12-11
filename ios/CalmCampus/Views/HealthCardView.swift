import SwiftUI

/// The optional Apple Health card on the check-in home. It lives inside a screen that already
/// shows the disclaimer footer. Numbers only, in neutral colours, never part of the result.
struct HealthCardView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(HealthModel.self) private var health

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "heart.text.square.fill").foregroundStyle(Color.ccTerracotta)
                Text(settings.text(.healthHeading)).font(.ccTitle3)
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            Card {
                HealthStatusView(intro: .healthCardIntro)
            }
        }
        .task(id: settings.healthConnected) {
            await health.refresh(connected: settings.healthConnected)
        }
    }
}

/// What Apple Health shows right now, shared by the home card and the About section.
struct HealthStatusView: View {
    /// Shown above the connect button; nil when the screen already explains Apple Health.
    var intro: S?
    @Environment(AppSettings.self) private var settings
    @Environment(HealthModel.self) private var health

    var body: some View {
        switch health.state {
        case .unavailable:
            Text(settings.text(.healthUnavailable)).foregroundStyle(Color.ccMuted)
        case .notConnected:
            if let intro { Text(settings.text(intro)).fixedSize(horizontal: false, vertical: true) }
            HealthConnectButton()
        case .loading:
            HStack(spacing: 10) {
                ProgressView()
                Text(settings.text(.healthLoading)).foregroundStyle(Color.ccMuted)
            }
            .accessibilityElement(children: .combine)
        case .noData:
            Text(settings.text(.healthNoData)).foregroundStyle(Color.ccMuted)
                .fixedSize(horizontal: false, vertical: true)
        case .ready(let picture):
            Kicker(text: settings.text(.healthWeekTitle))
            VStack(spacing: 0) {
                ForEach(Array(picture.shown.enumerated()), id: \.element.metric) { index, item in
                    if index > 0 { Divider().overlay(Color.ccLine) }
                    HealthMetricRow(metric: item.value, kind: item.metric)
                        .padding(.vertical, 12)
                }
            }
            Text(settings.text(.healthShownHere)).font(.footnote).foregroundStyle(Color.ccMuted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// One value: name and usual on the left, this week and the comparison on the right. It reads
/// as one sentence for VoiceOver, and stacks at large text sizes.
private struct HealthMetricRow: View {
    let metric: WeekPicture.Metric
    let kind: HealthMetric
    @Environment(AppSettings.self) private var settings

    private func format(_ value: Double) -> String {
        HealthFormat.value(kind, value, language: settings.language)
    }

    private var sentence: String {
        var parts = [settings.text(HealthFormat.line(kind), format(metric.thisWeek))]
        if let usual = metric.usual, let relation = metric.relation {
            parts.append(settings.text(HealthFormat.relation(relation, for: kind)))
            parts.append(settings.text(HealthFormat.usualLine(kind), format(usual)))
        } else {
            parts.append(settings.text(.healthNotEnough))
        }
        return parts.joined(separator: ". ")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .center, spacing: 12) {
                    icon
                    Text(settings.text(kind.name)).font(.subheadline.weight(.semibold))
                        .fixedSize(horizontal: true, vertical: false)
                    Spacer(minLength: 8)
                    value
                }
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 12) {
                        icon
                        Text(settings.text(kind.name)).font(.subheadline.weight(.semibold))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    value
                }
            }
            VStack(alignment: .leading, spacing: 6) {
                Group {
                    if let usual = metric.usual {
                        Text(settings.text(kind.period)) + Text("  \u{00B7}  ")
                            + Text(settings.text(HealthFormat.usualLine(kind), format(usual)))
                    } else {
                        Text(settings.text(kind.period)) + Text("  \u{00B7}  ") + Text(settings.text(.healthNotEnough))
                    }
                }
                .font(.caption)
                .foregroundStyle(Color.ccMuted)
                .fixedSize(horizontal: false, vertical: true)
                if let relation = metric.relation {
                    RelationChip(relation: relation, text: settings.text(HealthFormat.relation(relation, for: kind)))
                }
            }
            .padding(.leading, 42)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(sentence)
    }

    private var icon: some View {
        Image(systemName: kind.symbol)
            .font(.subheadline)
            .foregroundStyle(Color.ccSage)
            .frame(width: 30, height: 30)
            .background(Circle().fill(Color.ccSageWash))
    }

    private var value: some View {
        Text(format(metric.thisWeek)).font(.ccTitle3).monospacedDigit()
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Lower, about or higher than the usual, in neutral colours: a number, not a judgement.
private struct RelationChip: View {
    let relation: WeekPicture.Relation
    let text: String

    private var symbol: String {
        switch relation {
        case .lower: "arrow.down.right"
        case .about: "equal"
        case .higher: "arrow.up.right"
        }
    }

    var body: some View {
        Label(text, systemImage: symbol)
            .font(.caption.weight(.medium))
            .foregroundStyle(Color.ccInk)
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(Capsule().fill(Color.ccLine.opacity(0.6)))
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// The only place that asks iOS for Apple Health access, and only when tapped.
struct HealthConnectButton: View {
    @Environment(AppSettings.self) private var settings
    @Environment(HealthModel.self) private var health

    var body: some View {
        Button {
            settings.healthConnected = true
            Task { await health.connect() }
        } label: {
            Label(settings.text(.healthConnect), systemImage: "heart.text.square")
        }
        .buttonStyle(.ccSecondary)
    }
}
