import Foundation
import SwiftData

/// A building standing on one square of the village.
@Model
final class PlacedBuilding {
    /// Which building it is, matching an `id` in `BuildingCatalog`.
    var buildingID: String
    var column: Int
    var row: Int
    var placedAt: Date

    init(buildingID: String, column: Int, row: Int, placedAt: Date = Date()) {
        self.buildingID = buildingID
        self.column = column
        self.row = row
        self.placedAt = placedAt
    }

    var position: GridPosition {
        GridPosition(column: column, row: row)
    }
}
