import SpriteKit

class EnemyAI {
    private var availableCards: [CardDefinition]
    private var timeSinceLastPlay: TimeInterval = 0
    private var playInterval: TimeInterval = 4.0  // seconds between plays

    init() {
        availableCards = CardType.allCases
            .map { CardDefinition.definition(for: $0) }
            .filter { $0.hp != nil }  // only troop cards for AI
        availableCards.shuffle()
    }

    /// Returns a card + lane offset if AI decides to play this frame
    func update(deltaTime: TimeInterval, enemyMana: CGFloat) -> (card: CardDefinition, xOffset: CGFloat)? {
        timeSinceLastPlay += deltaTime

        guard timeSinceLastPlay >= playInterval else { return nil }

        // Try to find an affordable card
        let affordable = availableCards.filter { CGFloat($0.manaCost) <= enemyMana }
        guard let card = affordable.randomElement() else { return nil }

        timeSinceLastPlay = 0
        // Vary difficulty: sometimes go left, sometimes right
        let xOffset = Bool.random() ? CGFloat(-60) : CGFloat(60)
        return (card, xOffset)
    }
}
