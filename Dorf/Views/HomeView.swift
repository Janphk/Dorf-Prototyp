import SwiftUI

/// The start screen: shows today's steps, or a friendly notice if that isn't possible.
struct HomeView: View {
    let model: StepsModel

    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.98, green: 0.95, blue: 0.86), Color(red: 0.80, green: 0.90, blue: 0.70)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 28) {
                Text("My village")
                    .font(.system(.largeTitle, design: .rounded, weight: .bold))
                    .foregroundStyle(Color(red: 0.30, green: 0.22, blue: 0.14))

                content
                    .frame(maxWidth: .infinity)
                    .padding(24)
                    .background(.white.opacity(0.75), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            }
            .padding(24)
        }
        .task {
            await model.refresh()
        }
        .onChange(of: scenePhase) { _, newPhase in
            // Re-read the steps whenever the app comes back to the screen.
            if newPhase == .active {
                Task { await model.refresh() }
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch model.state {
        case .loading:
            VStack(spacing: 12) {
                ProgressView()
                Text("Counting your steps…")
                    .foregroundStyle(.secondary)
            }

        case .loaded(let todaySteps):
            VStack(spacing: 8) {
                Text(verbatim: "👣")
                    .font(.system(size: 48))
                Text(todaySteps, format: .number)
                    .font(.system(size: 56, weight: .bold, design: .rounded))
                    .contentTransition(.numericText())
                Text("steps today")
                    .font(.title3)
                    .foregroundStyle(.secondary)

                if todaySteps == 0 {
                    NoticeView(
                        title: "No steps yet today",
                        message: "Time for a little walk! If the number stays at 0, the app may not be allowed to read your steps. You can change that in Settings → Privacy & Security → Health → Dorf."
                    )
                    .padding(.top, 12)
                }
            }

        case .unavailable:
            NoticeView(
                title: "Apple Health isn't available",
                message: "This device can't provide step data. Please use the app on an iPhone."
            )

        case .failed:
            VStack(spacing: 16) {
                NoticeView(
                    title: "Steps couldn't be read",
                    message: "Something went wrong while talking to Apple Health. Your village is safe – nothing is lost."
                )
                Button("Try again") {
                    Task { await model.refresh() }
                }
                .buttonStyle(.borderedProminent)
                .tint(Color(red: 0.45, green: 0.62, blue: 0.33))
            }
        }
    }
}

/// A small, friendly explanation box.
private struct NoticeView: View {
    let title: LocalizedStringKey
    let message: LocalizedStringKey

    var body: some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.headline)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .multilineTextAlignment(.center)
    }
}

#Preview("Steps") {
    HomeView(model: StepsModel(service: FakeStepsService(steps: 4_250)))
}

#Preview("Zero steps") {
    HomeView(model: StepsModel(service: FakeStepsService(steps: 0)))
}

#Preview("No Health") {
    HomeView(model: StepsModel(service: FakeStepsService(isAvailable: false)))
}

#Preview("Error") {
    HomeView(model: StepsModel(service: FakeStepsService(shouldFail: true)))
}
