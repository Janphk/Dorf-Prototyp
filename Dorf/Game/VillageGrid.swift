import Foundation

/// A square on the village map. Column and row both go from 0 to 7.
struct GridPosition: Hashable {
    let column: Int
    let row: Int
}

/// The village is a grid of 8 × 8 squares.
enum VillageGrid {
    static let size = 8

    static func contains(_ position: GridPosition) -> Bool {
        (0..<size).contains(position.column) && (0..<size).contains(position.row)
    }

    /// The first empty square, reading row by row from the top left.
    /// `nil` when the village is full.
    static func firstFreePosition(occupied: Set<GridPosition>) -> GridPosition? {
        for row in 0..<size {
            for column in 0..<size {
                let position = GridPosition(column: column, row: row)
                if !occupied.contains(position) { return position }
            }
        }
        return nil
    }
}
