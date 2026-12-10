import SwiftUI

/// The optional Apple Health card on the check-in home. It lives inside a screen that already
/// shows the disclaimer footer. Numbers only, in neutral colours, never part of the result.
struct HealthCardView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(HealthModel.self) private var health

    var body: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 12) {
                HealthStatusView(intro: .healthCardIntro)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } label: {
            Text(settings.text(.healthHeading)).font(.headline)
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
            Text(settings.text(.healthUnavailable))
        case .notConnected:
            if let intro { Text(settings.text(intro)) }
            HealthConnectButton()
        case .loading:
            HStack(spacing: 8) {
                ProgressView()
                Text(settings.text(.healthLoading)).foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .combine)
        case .noData:
            Text(settings.text(.healthNoData))
        case .ready(let picture):
            Text(settings.text(.healthWeekTitle)).font(.subheadline.weight(.semibold))
            if let sleep = picture.sleep {
                HealthMetricRow(metric: sleep, lineKey: .healthSleepLine) {
                    HealthFormat.sleep(hours: $0, language: settings.language)
                }
            }
            if let steps = picture.steps {
                HealthMetricRow(metric: steps, lineKey: .healthStepsLine) {
                    HealthFormat.steps($0, language: settings.language)
                }
            }
            Text(settings.text(.healthShownHere)).font(.footnote).foregroundStyle(.secondary)
        }
    }
}

/// One metric: this week's value, the usual, and a neutral comparison. Read as one sentence.
private struct HealthMetricRow: View {
    let metric: WeekPicture.Metric
    let lineKey: S
    let format: (Double) -> String
    @Environment(AppSettings.self) private var settings

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(settings.text(lineKey, format(metric.thisWeek)))
            if let usual = metric.usual, let relation = metric.relation {
                Text(settings.text(HealthFormat.relation(relation)))
                Text(settings.text(.healthUsualLine, format(usual)))
                    .font(.subheadline).foregroundStyle(.secondary)
            } else {
                Text(settings.text(.healthNotEnough))
                    .font(.subheadline).foregroundStyle(.secondary)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}

/// The only place that asks iOS for Apple Health access, and only when tapped.
struct HealthConnectButton: View {
    @Environment(AppSettings.self) private var settings
    @Environment(HealthModel.self) private var health

    var body: some View {
        Button(settings.text(.healthConnect)) {
            settings.healthConnected = true
            Task { await health.connect() }
        }
        .buttonStyle(.bordered)
    }
}
