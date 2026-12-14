import SwiftUI

/// One question at a time, full screen. Yes, No or skip; every question can be skipped.
struct CheckinFlowView: View {
    let onFinish: ([String: WeeklyResponse]) -> Void
    let onCancel: () -> Void

    @Environment(AppSettings.self) private var settings
    @State private var index = 0
    @State private var answers: [String: WeeklyResponse] = [:]
    /// Set once the last answer is in, so a quick second tap cannot save the week twice.
    @State private var finished = false

    private let questions = WeeklyQuestions.all

    var body: some View {
        let question = questions[index]
        VStack(alignment: .leading, spacing: 0) {
            topBar
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Kicker(text: settings.text(.checkinHeading), color: .ccSage)
                    Text(settings.text(WeeklyQuestions.prompt(question.id)))
                        .font(.ccTitle)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Theme.padding)
                .padding(.top, 40)
                .id(question.id)
                .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                        removal: .move(edge: .leading).combined(with: .opacity)))
            }
            .scrollBounceBehavior(.basedOnSize)
            VStack(spacing: 12) {
                answerButton(.yes, question)
                answerButton(.no, question)
                Button(settings.text(.skip)) { record(.skipped, for: question) }
                    .buttonStyle(.ccQuiet)
            }
            .padding(.horizontal, Theme.padding)
            .padding(.bottom, 8)
        }
        .foregroundStyle(Color.ccInk)
        .background(Color.ccPaper.ignoresSafeArea())
        .sensoryFeedback(.selection, trigger: index)
        .disclaimerFooter()
    }

    private var topBar: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Button { goBack() } label: {
                    Image(systemName: index == 0 ? "xmark" : "chevron.left")
                        .font(.body.weight(.semibold))
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(Color.ccCard))
                        .overlay(Circle().strokeBorder(Color.ccLine))
                }
                .accessibilityLabel(settings.text(.back))
                Spacer()
                Text(settings.text(.progress, index + 1, questions.count))
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Color.ccMuted)
                    .monospacedDigit()
            }
            HStack(spacing: 6) {
                ForEach(questions.indices, id: \.self) { step in
                    Capsule()
                        .fill(step <= index ? Color.ccSage : Color.ccLine)
                        .frame(height: 6)
                }
            }
            .accessibilityHidden(true)
            .animation(.easeInOut(duration: 0.25), value: index)
        }
        .padding(.horizontal, Theme.padding)
        .padding(.top, 8)
    }

    private func answerButton(_ response: WeeklyResponse, _ question: WeeklyQuestion) -> some View {
        let selected = answers[question.id] == response
        return Button { record(response, for: question) } label: {
            Text(settings.text(response == .yes ? .yes : .no))
        }
        .buttonStyle(AnswerButtonStyle(selected: selected))
    }

    private func record(_ response: WeeklyResponse, for question: WeeklyQuestion) {
        // Ignore taps on a question that is already sliding away.
        guard !finished, question.id == questions[index].id else { return }
        answers[question.id] = response
        if index + 1 < questions.count {
            withAnimation(.easeInOut(duration: 0.3)) { index += 1 }
        } else {
            finished = true
            onFinish(answers)
        }
    }

    private func goBack() {
        guard !finished else { return }
        if index > 0 {
            withAnimation(.easeInOut(duration: 0.3)) { index -= 1 }
        } else {
            onCancel()
        }
    }
}

/// A large answer card. Yes and No look the same: neither is the "right" answer.
private struct AnswerButtonStyle: ButtonStyle {
    let selected: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.ccTitle3)
            .frame(maxWidth: .infinity, minHeight: 64)
            .foregroundStyle(selected || configuration.isPressed ? Color.ccOnSage : Color.ccInk)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(selected || configuration.isPressed ? Color.ccSage : Color.ccCard))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(selected ? Color.clear : Color.ccLine, lineWidth: 1.5))
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}
