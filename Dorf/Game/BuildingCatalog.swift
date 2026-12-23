import Foundation

/// One kind of building that can be placed in the village.
struct Building: Identifiable {
    let id: String
    let name: LocalizedStringResource
    let tier: Int
    let cost: Int
    /// Placeholder picture until there is real artwork.
    let emoji: String
    /// Paths and fences can be built as often as you like, everything else once.
    let canBuildMany: Bool
}

/// All buildings of the first version, in one place so prices are easy to change.
enum BuildingCatalog {
    static let all: [Building] = [
        Building(id: "path", name: "Small path", tier: 1, cost: 300, emoji: "🟫", canBuildMany: true),
        Building(id: "fence", name: "Wooden fence", tier: 1, cost: 500, emoji: "🪵", canBuildMany: true),
        Building(id: "campfire", name: "Campfire", tier: 1, cost: 500, emoji: "🔥", canBuildMany: false),
        Building(id: "bench", name: "Wooden bench", tier: 1, cost: 1_000, emoji: "🪑", canBuildMany: false),
        Building(id: "lantern", name: "Lantern", tier: 1, cost: 1_500, emoji: "🏮", canBuildMany: false),
        Building(id: "flowerbed", name: "Flower bed", tier: 1, cost: 2_000, emoji: "🌷", canBuildMany: false),
        Building(id: "garden", name: "Vegetable garden", tier: 2, cost: 8_000, emoji: "🥕", canBuildMany: false),
        Building(id: "hut", name: "Hut", tier: 2, cost: 10_000, emoji: "🛖", canBuildMany: false),
        Building(id: "pond", name: "Pond with jetty", tier: 2, cost: 12_000, emoji: "🦆", canBuildMany: false),
        Building(id: "well", name: "Well", tier: 2, cost: 15_000, emoji: "🪣", canBuildMany: false),
        Building(id: "guesthouse", name: "Guest house", tier: 2, cost: 20_000, emoji: "🏡", canBuildMany: false),
    ]

    static func building(withID id: String) -> Building? {
        all.first { $0.id == id }
    }
}
