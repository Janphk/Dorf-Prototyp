import Foundation
import SwiftData

/// The saved game. There is only ever one.
@Model
final class GameState {
    /// When the app was opened for the first time. Only steps after this count.
    var startDate: Date
    /// All coins spent so far. Coins themselves are never saved, they are worked out from the steps.
    var spentCoins: Int

    init(startDate: Date, spentCoins: Int = 0) {
        self.startDate = startDate
        self.spentCoins = spentCoins
    }
}
