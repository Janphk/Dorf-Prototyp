import SwiftData
import SwiftUI

/// The start screen: coins and today's steps at the top, the village below.
struct HomeView: View {
    let model: StepsModel

    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: \GameState.startDate) private var gameStates: [GameState]
    @Query(sort: \PlacedBuilding.placedAt) private var placedBuildings: [PlacedBuilding]

    private let brown = Color(red: 0.30, green: 0.22, blue: 0.14)

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.98, green: 0.95, blue: 0.86), Color(red: 0.80, green: 0.90, blue: 0.70)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    Text("My village")
                        .font(.system(.largeTitle, design: .rounded, weight: .bold))
                        .foregroundStyle(brown)

                    HStack(spacing: 12) {
                        StatView(emoji: "🪙", value: coins, label: "coins")
                        StatView(emoji: "👣", value: todaySteps, label: "steps today")
                    }

                    notice

                    VillageGridView(buildings: buildingsByPosition)

                    if model.isDemo {
                        demoControls
                    }
                }
                .padding(20)
            }
        }
        .task {
            await refresh()
        }
        .onChange(of: scenePhase) { _, newPhase in
            // Re-read the steps whenever the app comes back to the screen.
            if newPhase == .active {
                Task { await refresh() }
            }
        }
    }

    // MARK: - Numbers

    private var coins: Int? {
        guard case .loaded(_, let lifetimeSteps) = model.state else { return nil }
        return Economy.coins(lifetimeSteps: lifetimeSteps, spentCoins: gameStates.first?.spentCoins ?? 0)
    }

    private var todaySteps: Int? {
        guard case .loaded(let todaySteps, _) = model.state else { return nil }
        return todaySteps
    }

    private var buildingsByPosition: [GridPosition: String] {
        Dictionary(
            placedBuildings.map { ($0.position, $0.buildingID) },
            uniquingKeysWith: { first, _ in first }
        )
    }

    // MARK: - Friendly notices

    @ViewBuilder
    private var notice: some View {
        switch model.state {
        case .loading:
            HStack(spacing: 10) {
                ProgressView()
                Text("Counting your steps…")
                    .foregroundStyle(.secondary)
            }

        case .loaded(let todaySteps, _):
            if todaySteps == 0 && !model.isDemo {
                NoticeCard(
                    title: "No steps yet today",
                    message: "Time for a little walk! If the number stays at 0, the app may not be allowed to read your steps. You can change that in Settings → Privacy & Security → Health → Dorf."
                ) {
                    demoButton
                }
            }

        case .unavailable:
            NoticeCard(
                title: "Apple Health isn't available",
                message: "This device can't provide step data. Please use the app on an iPhone."
            ) {
                demoButton
            }

        case .failed:
            NoticeCard(
                title: "Steps couldn't be read",
                message: "Something went wrong while talking to Apple Health. Your buildings stay right where they are."
            ) {
                Button("Try again") {
                    Task { await refresh() }
                }
                .buttonStyle(.borderedProminent)
                .tint(Color(red: 0.45, green: 0.62, blue: 0.33))

                demoButton
            }
        }
    }

    /// Only shown where demo mode exists (the simulator).
    @ViewBuilder
    private var demoButton: some View {
        if model.canUseDemo && !model.isDemo {
            Button("Use sample steps") {
                model.startDemo()
                Task { await refresh() }
            }
            .buttonStyle(.bordered)
        }
    }

    // MARK: - Demo mode (simulator only)

    private var demoControls: some View {
        VStack(spacing: 10) {
            Text("Demo mode")
                .font(.headline)
            Text("The app is using sample steps instead of Apple Health.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            HStack {
                Button("+1,000 steps") {
                    model.addDemoSteps(1_000)
                    Task { await refresh() }
                }
                Button("Place sample building") {
                    placeSampleBuilding()
                }
                .disabled(VillageGrid.firstFreePosition(occupied: Set(buildingsByPosition.keys)) == nil)
            }
            .buttonStyle(.bordered)

            Button("Leave demo mode") {
                model.stopDemo()
                Task { await refresh() }
            }
            .font(.footnote)
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(.white.opacity(0.6), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    // MARK: - Actions

    private func refresh() async {
        await model.refresh(since: currentGameState().startDate)
    }

    /// Returns the saved game, creating it on the very first launch.
    /// Creating it is what stores the start date: steps before it never count.
    private func currentGameState() -> GameState {
        let saved = (try? modelContext.fetch(FetchDescriptor<GameState>(sortBy: [SortDescriptor(\.startDate)]))) ?? []
        if let first = saved.first {
            return first
        }
        let newState = GameState(startDate: Date())
        modelContext.insert(newState)
        try? modelContext.save()
        return newState
    }

    /// Temporary helper for testing the village: puts the next catalog building on the first free square.
    private func placeSampleBuilding() {
        guard let spot = VillageGrid.firstFreePosition(occupied: Set(buildingsByPosition.keys)) else { return }
        let building = BuildingCatalog.all[placedBuildings.count % BuildingCatalog.all.count]
        modelContext.insert(PlacedBuilding(buildingID: building.id, column: spot.column, row: spot.row))
        try? modelContext.save()
    }
}

/// A number with a small picture and a label, e.g. "🪙 5,000 coins".
private struct StatView: View {
    let emoji: String
    let value: Int?
    let label: LocalizedStringKey

    var body: some View {
        VStack(spacing: 2) {
            Text(verbatim: emoji)
                .font(.title2)
            Group {
                if let value {
                    Text(value, format: .number)
                        .contentTransition(.numericText())
                } else {
                    Text(verbatim: "–")
                }
            }
            .font(.system(.title, design: .rounded, weight: .bold))
            Text(label)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(.white.opacity(0.75), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

/// A small, friendly explanation box with optional buttons underneath.
private struct NoticeCard<Buttons: View>: View {
    let title: LocalizedStringKey
    let message: LocalizedStringKey
    @ViewBuilder let buttons: Buttons

    var body: some View {
        VStack(spacing: 10) {
            Text(title)
                .font(.headline)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            buttons
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(.white.opacity(0.75), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

#Preview("Steps") {
    HomeView(model: StepsModel(health: FakeStepsService(steps: 4_250)))
        .modelContainer(for: [GameState.self, PlacedBuilding.self], inMemory: true)
}

#Preview("Error") {
    HomeView(model: StepsModel(health: FakeStepsService(shouldFail: true)))
        .modelContainer(for: [GameState.self, PlacedBuilding.self], inMemory: true)
}
