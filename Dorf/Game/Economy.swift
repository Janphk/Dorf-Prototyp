import Foundation

/// The money rules of the game, kept separate from the screens so they can be tested.
enum Economy {
    /// Coins you can spend: every step since the start date is one coin,
    /// minus the coins already spent. Never below zero.
    static func coins(lifetimeSteps: Int, spentCoins: Int) -> Int {
        max(0, lifetimeSteps - max(0, spentCoins))
    }
}
