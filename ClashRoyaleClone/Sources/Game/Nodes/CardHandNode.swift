import SpriteKit

protocol CardHandDelegate: AnyObject {
    func didSelectCard(_ card: CardDefinition)
    func didDeselectCard()
}

class CardHandNode: SKNode {
    weak var delegate: CardHandDelegate?

    private var cards: [CardDefinition]
    private var cardNodes: [CardButtonNode] = []
    private var selectedIndex: Int? = nil
    private var nextCardDef: CardDefinition

    private let nextCardNode: SKNode
    private let nextLabel: SKLabelNode

    init(cards: [CardDefinition]) {
        self.cards = Array(cards.prefix(4))
        self.nextCardDef = cards.count > 4 ? cards[4] : cards[0]

        nextCardNode = SKNode()
        nextLabel = SKLabelNode(text: "Nächste")
        nextLabel.fontSize = 10
        nextLabel.fontColor = .lightGray
        nextLabel.position = CGPoint(x: 0, y: -32)

        super.init()
        addChild(nextCardNode)
        nextCardNode.addChild(nextLabel)
        buildCardNodes()
    }

    required init?(coder aDecoder: NSCoder) { fatalError() }

    private func buildCardNodes() {
        cardNodes.forEach { $0.removeFromParent() }
        cardNodes = []

        let spacing: CGFloat = 80
        let startX = -spacing * CGFloat(cards.count - 1) / 2

        for (i, card) in cards.enumerated() {
            let btn = CardButtonNode(card: card)
            btn.position = CGPoint(x: startX + CGFloat(i) * spacing, y: 0)
            btn.name = "card_\(i)"
            addChild(btn)
            cardNodes.append(btn)
        }

        // Next card indicator
        let nextEmoji = SKLabelNode(text: nextCardDef.emoji)
        nextEmoji.fontSize = 24
        nextCardNode.removeAllChildren()
        nextCardNode.addChild(nextEmoji)
        nextCardNode.addChild(nextLabel)
        nextCardNode.position = CGPoint(x: spacing * 2.2, y: 0)
    }

    func updateMana(_ mana: CGFloat) {
        for (i, btn) in cardNodes.enumerated() {
            let canAfford = mana >= CGFloat(cards[i].manaCost)
            btn.setAffordable(canAfford)
        }
    }

    func handleTouch(at point: CGPoint) -> Bool {
        let local = convert(point, from: parent ?? self)
        for (i, btn) in cardNodes.enumerated() {
            if btn.contains(convert(local, to: btn.parent ?? btn)) {
                if selectedIndex == i {
                    selectedIndex = nil
                    btn.setSelected(false)
                    delegate?.didDeselectCard()
                } else {
                    selectedIndex.map { cardNodes[$0].setSelected(false) }
                    selectedIndex = i
                    btn.setSelected(true)
                    delegate?.didSelectCard(cards[i])
                }
                return true
            }
        }
        return false
    }

    func deselectAll() {
        selectedIndex.map { cardNodes[$0].setSelected(false) }
        selectedIndex = nil
    }

    var selectedCard: CardDefinition? {
        guard let idx = selectedIndex else { return nil }
        return cards[idx]
    }

    func cardPlayed(at index: Int) {
        // Cycle card: remove played, append next
        let played = cards.remove(at: index)
        cards.append(nextCardDef)
        nextCardDef = played
        selectedIndex = nil
        buildCardNodes()
    }
}

// MARK: - CardButtonNode

class CardButtonNode: SKNode {
    let card: CardDefinition
    private let bg: SKShapeNode
    private let emojiLabel: SKLabelNode
    private let manaLabel: SKLabelNode
    private let nameLabel: SKLabelNode

    init(card: CardDefinition) {
        self.card = card

        bg = SKShapeNode(rectOf: CGSize(width: 68, height: 80), cornerRadius: 8)
        bg.fillColor = UIColor(white: 0.15, alpha: 0.9)
        bg.strokeColor = .purple

        emojiLabel = SKLabelNode(text: card.emoji)
        emojiLabel.fontSize = 30
        emojiLabel.verticalAlignmentMode = .center
        emojiLabel.position = CGPoint(x: 0, y: 10)

        manaLabel = SKLabelNode(text: "\(card.manaCost)")
        manaLabel.fontSize = 14
        manaLabel.fontColor = .cyan
        manaLabel.position = CGPoint(x: 0, y: -28)

        nameLabel = SKLabelNode(text: card.displayName)
        nameLabel.fontSize = 9
        nameLabel.fontColor = .white
        nameLabel.position = CGPoint(x: 0, y: -16)

        super.init()
        addChild(bg)
        addChild(emojiLabel)
        addChild(manaLabel)
        addChild(nameLabel)
    }

    required init?(coder aDecoder: NSCoder) { fatalError() }

    func setSelected(_ selected: Bool) {
        bg.strokeColor = selected ? .yellow : .purple
        bg.lineWidth = selected ? 3 : 1
        setScale(selected ? 1.1 : 1.0)
    }

    func setAffordable(_ affordable: Bool) {
        alpha = affordable ? 1.0 : 0.5
    }
}
