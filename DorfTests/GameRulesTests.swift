import Foundation
import Testing
@testable import Dorf

struct EconomyTests {
    @Test func everyStepIsOneCoin() {
        #expect(Economy.coins(lifetimeSteps: 5_000, spentCoins: 0) == 5_000)
    }

    @Test func spentCoinsAreSubtracted() {
        #expect(Economy.coins(lifetimeSteps: 5_000, spentCoins: 1_800) == 3_200)
    }

    @Test func zeroStepsMeansZeroCoins() {
        #expect(Economy.coins(lifetimeSteps: 0, spentCoins: 0) == 0)
    }

    @Test func coinsNeverGoBelowZero() {
        #expect(Economy.coins(lifetimeSteps: 100, spentCoins: 500) == 0)
    }
}

struct BuildingCatalogTests {
    @Test func allIDsAreUnique() {
        let ids = BuildingCatalog.all.map(\.id)
        #expect(Set(ids).count == ids.count)
    }

    @Test func catalogMatchesTheDesign() {
        #expect(BuildingCatalog.all.count == 11)
        #expect(BuildingCatalog.all.filter { $0.tier == 1 }.count == 6)
        #expect(BuildingCatalog.all.filter { $0.tier == 2 }.count == 5)
    }

    @Test func onlyPathAndFenceCanBeBuiltMoreThanOnce() {
        let repeatable = BuildingCatalog.all.filter(\.canBuildMany).map(\.id)
        #expect(Set(repeatable) == ["path", "fence"])
    }

    @Test func pricesMatchTheDesign() {
        let prices = Dictionary(uniqueKeysWithValues: BuildingCatalog.all.map { ($0.id, $0.cost) })
        #expect(prices == [
            "path": 300, "fence": 500, "campfire": 500, "bench": 1_000, "lantern": 1_500, "flowerbed": 2_000,
            "garden": 8_000, "hut": 10_000, "pond": 12_000, "well": 15_000, "guesthouse": 20_000,
        ])
    }

    @Test func findsBuildingsByID() {
        #expect(BuildingCatalog.building(withID: "well")?.cost == 15_000)
        #expect(BuildingCatalog.building(withID: "castle")?.id == nil)
    }
}

struct VillageGridTests {
    @Test func emptyVillageStartsTopLeft() {
        #expect(VillageGrid.firstFreePosition(occupied: []) == GridPosition(column: 0, row: 0))
    }

    @Test func skipsTakenSquares() {
        let taken: Set = [GridPosition(column: 0, row: 0), GridPosition(column: 1, row: 0)]
        #expect(VillageGrid.firstFreePosition(occupied: taken) == GridPosition(column: 2, row: 0))
    }

    @Test func fullVillageHasNoFreeSquare() {
        var all = Set<GridPosition>()
        for row in 0..<8 {
            for column in 0..<8 {
                all.insert(GridPosition(column: column, row: row))
            }
        }
        #expect(VillageGrid.firstFreePosition(occupied: all) == nil)
    }

    @Test func knowsWhatIsInsideTheVillage() {
        #expect(VillageGrid.contains(GridPosition(column: 7, row: 7)))
        #expect(!VillageGrid.contains(GridPosition(column: 8, row: 0)))
        #expect(!VillageGrid.contains(GridPosition(column: 0, row: -1)))
    }
}
