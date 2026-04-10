import SpriteKit

class GameScene: SKScene {

    // MARK: - State
    private var gameState = GameState()
    private var enemyAI = EnemyAI()

    // MARK: - Nodes
    private var playerTowers: [TowerNode] = []
    private var enemyTowers: [TowerNode] = []
    private var playerTroops: [TroopNode] = []
    private var enemyTroops: [TroopNode] = []

    private var cardHand: CardHandNode!
    private var manaBar: SKShapeNode!
    private var manaFill: SKShapeNode!
    private var timerLabel: SKLabelNode!
    private var crownLabel: SKLabelNode!

    private var pendingCard: CardDefinition? = nil
    private var placementIndicator: SKLabelNode? = nil

    // MARK: - Layout constants
    private var arenaCenter: CGPoint { CGPoint(x: size.width / 2, y: size.height / 2) }
    private let towerOffset: CGFloat = 200   // y distance from center to home row
    private let sideTowerXOffset: CGFloat = 90

    // MARK: - Setup

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.1, green: 0.5, blue: 0.15, alpha: 1)
        setupArena()
        setupTowers()
        setupHUD()
        setupCardHand()
    }

    private func setupArena() {
        // River divider
        let river = SKShapeNode(rectOf: CGSize(width: size.width, height: 18))
        river.fillColor = SKColor(red: 0.1, green: 0.3, blue: 0.8, alpha: 0.7)
        river.strokeColor = .clear
        river.position = arenaCenter
        addChild(river)

        // Bridge
        for x in [size.width * 0.3, size.width * 0.7] {
            let bridge = SKShapeNode(rectOf: CGSize(width: 36, height: 18))
            bridge.fillColor = SKColor(red: 0.6, green: 0.4, blue: 0.2, alpha: 1)
            bridge.strokeColor = .clear
            bridge.position = CGPoint(x: x, y: arenaCenter.y)
            addChild(bridge)
        }
    }

    private func setupTowers() {
        let cy = arenaCenter.y
        let cx = arenaCenter.x

        // Player towers (bottom)
        let pLeft = makeTower(.princess, team: .player, x: cx - sideTowerXOffset, y: cy - towerOffset)
        let pRight = makeTower(.princess, team: .player, x: cx + sideTowerXOffset, y: cy - towerOffset)
        let pKing = makeTower(.king, team: .player, x: cx, y: cy - towerOffset - 70)
        playerTowers = [pLeft, pRight, pKing]

        // Enemy towers (top)
        let eLeft = makeTower(.princess, team: .enemy, x: cx - sideTowerXOffset, y: cy + towerOffset)
        let eRight = makeTower(.princess, team: .enemy, x: cx + sideTowerXOffset, y: cy + towerOffset)
        let eKing = makeTower(.king, team: .enemy, x: cx, y: cy + towerOffset + 70)
        enemyTowers = [eLeft, eRight, eKing]

        (playerTowers + enemyTowers).forEach { addChild($0) }
    }

    private func makeTower(_ type: TowerType, team: Team, x: CGFloat, y: CGFloat) -> TowerNode {
        let node = TowerNode(type: type, team: team) { [weak self] in
            self?.gameState.towerDestroyed(team: team)
            self?.updateCrowns()
        }
        node.position = CGPoint(x: x, y: y)
        return node
    }

    private func setupHUD() {
        // Timer
        timerLabel = SKLabelNode(text: "3:00")
        timerLabel.fontSize = 22
        timerLabel.fontColor = .white
        timerLabel.fontName = "AvenirNext-Bold"
        timerLabel.position = CGPoint(x: size.width / 2, y: size.height - 44)
        addChild(timerLabel)

        // Crowns
        crownLabel = SKLabelNode(text: "👑 0 - 0 👑")
        crownLabel.fontSize = 16
        crownLabel.fontColor = .yellow
        crownLabel.position = CGPoint(x: size.width / 2, y: size.height - 68)
        addChild(crownLabel)

        // Mana bar background
        let barW: CGFloat = size.width - 40
        manaBar = SKShapeNode(rectOf: CGSize(width: barW, height: 14), cornerRadius: 5)
        manaBar.fillColor = UIColor(white: 0.2, alpha: 0.8)
        manaBar.strokeColor = .clear
        manaBar.position = CGPoint(x: size.width / 2, y: 100)
        addChild(manaBar)

        manaFill = SKShapeNode(rectOf: CGSize(width: 0.01, height: 10), cornerRadius: 4)
        manaFill.fillColor = .purple
        manaFill.strokeColor = .clear
        manaFill.position = CGPoint(x: -(barW / 2), y: 100)
        addChild(manaFill)

        // Mana label
        let manaTextLabel = SKLabelNode(text: "💧 Mana")
        manaTextLabel.fontSize = 11
        manaTextLabel.fontColor = .purple
        manaTextLabel.position = CGPoint(x: size.width / 2, y: 118)
        addChild(manaTextLabel)
    }

    private func setupCardHand() {
        let allCards = CardType.allCases.map { CardDefinition.definition(for: $0) }
        var deck = allCards.shuffled()
        // pad to at least 5
        while deck.count < 5 { deck += allCards.shuffled() }

        cardHand = CardHandNode(cards: deck)
        cardHand.delegate = self
        cardHand.position = CGPoint(x: size.width / 2, y: 50)
        addChild(cardHand)
    }

    // MARK: - Game Loop

    private var lastUpdateTime: TimeInterval = 0

    override func update(_ currentTime: TimeInterval) {
        let dt = lastUpdateTime == 0 ? 0 : currentTime - lastUpdateTime
        lastUpdateTime = currentTime

        guard gameState.phase != .ended else { return }

        gameState.update(deltaTime: dt)
        updateHUD()

        // Clean dead troops
        playerTroops = playerTroops.filter { !$0.isDead }
        enemyTroops = enemyTroops.filter { !$0.isDead }

        // Update player troops
        for troop in playerTroops {
            troop.update(deltaTime: dt, enemies: enemyTroops, enemyTowers: enemyTowers)
        }

        // Update enemy troops
        for troop in enemyTroops {
            troop.update(deltaTime: dt, enemies: playerTroops, enemyTowers: playerTowers)
        }

        // Update towers (auto-attack)
        for tower in playerTowers {
            tower.update(deltaTime: dt, enemies: enemyTroops)
        }
        for tower in enemyTowers {
            tower.update(deltaTime: dt, enemies: playerTroops)
        }

        // Enemy AI
        if let aiPlay = enemyAI.update(deltaTime: dt, enemyMana: gameState.enemyMana) {
            gameState.enemyPlay(card: aiPlay.card)
            spawnTroop(card: aiPlay.card, team: .enemy,
                       at: CGPoint(x: arenaCenter.x + aiPlay.xOffset,
                                   y: arenaCenter.y + 40))
        }

        // Check game over
        if gameState.phase == .ended {
            showGameOver()
        }
    }

    private func updateHUD() {
        // Timer
        let t = Int(gameState.timeRemaining)
        let mins = t / 60
        let secs = t % 60
        timerLabel.text = String(format: "%d:%02d", mins, secs)
        timerLabel.fontColor = gameState.phase == .overtime ? .orange : .white

        // Mana bar
        let ratio = gameState.playerMana / GameState.maxMana
        let barW = size.width - 40
        manaFill.xScale = max(0.001, ratio)
        manaFill.position = CGPoint(x: -(barW / 2) + (barW * ratio / 2), y: 100)

        // Cards affordability
        cardHand.updateMana(gameState.playerMana)
    }

    private func updateCrowns() {
        crownLabel.text = "👑 \(gameState.playerCrowns) - \(gameState.enemyCrowns) 👑"
    }

    // MARK: - Touch Handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let loc = touch.location(in: self)

        // Check card hand area (bottom)
        if loc.y < 130 {
            let _ = cardHand.handleTouch(at: loc)
            return
        }

        // If a card is selected, place it
        if let card = pendingCard ?? cardHand.selectedCard {
            tryPlaceCard(card, at: loc)
        }
    }

    private func tryPlaceCard(_ card: CardDefinition, at point: CGPoint) {
        guard gameState.canPlayerPlay(card: card) else {
            // Flash "not enough mana"
            showNotEnoughMana()
            return
        }

        // Only allow placement in player's half (bottom)
        guard point.y < arenaCenter.y else {
            let msg = SKLabelNode(text: "Nur in deiner Hälfte!")
            msg.fontSize = 16
            msg.fontColor = .red
            msg.position = point
            addChild(msg)
            msg.run(SKAction.sequence([SKAction.wait(forDuration: 1), SKAction.removeFromParent()]))
            return
        }

        gameState.playerPlay(card: card)
        cardHand.deselectAll()
        pendingCard = nil

        if card.spellRadius != nil {
            castSpell(card: card, at: point)
        } else {
            spawnTroop(card: card, team: .player, at: point)
        }
    }

    private func spawnTroop(card: CardDefinition, team: Team, at point: CGPoint) {
        let troop = TroopNode(definition: card, team: team)
        troop.position = point
        addChild(troop)

        if team == .player {
            playerTroops.append(troop)
        } else {
            enemyTroops.append(troop)
        }

        // Spawn animation
        let spawn = SKAction.sequence([
            SKAction.scale(to: 0.1, duration: 0),
            SKAction.scale(to: 1.2, duration: 0.15),
            SKAction.scale(to: 1.0, duration: 0.1)
        ])
        troop.run(spawn)
    }

    private func castSpell(card: CardDefinition, at point: CGPoint) {
        guard let radius = card.spellRadius, let dmg = card.spellDamage else { return }

        // Visual
        let circle = SKShapeNode(circleOfRadius: radius)
        circle.fillColor = card.type == .fireball ?
            UIColor(red: 1, green: 0.3, blue: 0, alpha: 0.4) :
            UIColor(red: 0.5, green: 0.8, blue: 1.0, alpha: 0.4)
        circle.strokeColor = .clear
        circle.position = point
        addChild(circle)
        circle.run(SKAction.sequence([
            SKAction.scale(to: 0.1, duration: 0),
            SKAction.scale(to: 1.0, duration: 0.3),
            SKAction.wait(forDuration: 0.2),
            SKAction.fadeOut(withDuration: 0.3),
            SKAction.removeFromParent()
        ]))

        // Damage in radius
        let targets: [SKNode] = enemyTroops + enemyTowers
        for node in targets {
            let dist = hypot(node.position.x - point.x, node.position.y - point.y)
            if dist <= radius {
                if let t = node as? TroopNode { t.takeDamage(dmg) }
                if let t = node as? TowerNode { t.takeDamage(dmg) }
            }
        }
    }

    private func showNotEnoughMana() {
        let msg = SKLabelNode(text: "Nicht genug Mana! 💧")
        msg.fontSize = 18
        msg.fontColor = .purple
        msg.position = CGPoint(x: size.width / 2, y: size.height / 2)
        addChild(msg)
        msg.run(SKAction.sequence([
            SKAction.moveBy(x: 0, y: 30, duration: 0.5),
            SKAction.fadeOut(withDuration: 0.3),
            SKAction.removeFromParent()
        ]))
    }

    private func showGameOver() {
        let overlay = SKShapeNode(rectOf: size)
        overlay.fillColor = UIColor(white: 0, alpha: 0.6)
        overlay.strokeColor = .clear
        overlay.position = CGPoint(x: size.width / 2, y: size.height / 2)
        addChild(overlay)

        let result: String
        switch gameState.winner {
        case .player: result = "🏆 Du gewinnst!"
        case .enemy:  result = "💀 Du verlierst!"
        case nil:     result = "🤝 Unentschieden!"
        }

        let label = SKLabelNode(text: result)
        label.fontSize = 42
        label.fontName = "AvenirNext-Bold"
        label.fontColor = .white
        label.position = CGPoint(x: size.width / 2, y: size.height / 2 + 20)
        addChild(label)

        let sub = SKLabelNode(text: "Tippe zum Neustart")
        sub.fontSize = 18
        sub.fontColor = .lightGray
        sub.position = CGPoint(x: size.width / 2, y: size.height / 2 - 30)
        addChild(sub)
    }
}

// MARK: - CardHandDelegate
extension GameScene: CardHandDelegate {
    func didSelectCard(_ card: CardDefinition) {
        pendingCard = card
    }

    func didDeselectCard() {
        pendingCard = nil
    }
}
