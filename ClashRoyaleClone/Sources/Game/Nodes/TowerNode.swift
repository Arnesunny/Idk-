import SpriteKit

enum TowerType {
    case princess   // side towers
    case king       // center tower
}

class TowerNode: SKNode {
    let towerType: TowerType
    let team: Team
    let onDestroyed: () -> Void

    private var currentHP: Int
    private let maxHP: Int

    private let bodyLabel: SKLabelNode
    private let hpBar: SKShapeNode
    private let hpFill: SKShapeNode
    private let nameLabel: SKLabelNode

    var isDestroyed = false
    var timeSinceLastAttack: TimeInterval = 0
    let attackRange: CGFloat = 220
    let attackDamage = 100
    let attackSpeed: TimeInterval = 0.8

    init(type: TowerType, team: Team, onDestroyed: @escaping () -> Void) {
        self.towerType = type
        self.team = team
        self.onDestroyed = onDestroyed
        self.maxHP = type == .king ? 6000 : 2400
        self.currentHP = self.maxHP

        let emoji = type == .king ? (team == .player ? "🏰" : "🏯") : (team == .player ? "🗼" : "⛩️")
        bodyLabel = SKLabelNode(text: emoji)
        bodyLabel.fontSize = type == .king ? 52 : 40
        bodyLabel.verticalAlignmentMode = .center

        nameLabel = SKLabelNode(text: type == .king ? "König" : "Prinzessin")
        nameLabel.fontSize = 11
        nameLabel.fontColor = team == .player ? .cyan : .orange
        nameLabel.position = CGPoint(x: 0, y: -32)

        let barWidth: CGFloat = 60
        let barHeight: CGFloat = 7
        hpBar = SKShapeNode(rectOf: CGSize(width: barWidth, height: barHeight), cornerRadius: 2)
        hpBar.fillColor = .darkGray
        hpBar.strokeColor = .clear
        hpBar.position = CGPoint(x: 0, y: 42)

        hpFill = SKShapeNode(rectOf: CGSize(width: barWidth, height: barHeight), cornerRadius: 2)
        hpFill.fillColor = team == .player ? .green : .red
        hpFill.strokeColor = .clear
        hpFill.position = hpBar.position

        super.init()
        addChild(bodyLabel)
        addChild(nameLabel)
        addChild(hpBar)
        addChild(hpFill)

        name = "tower_\(team)_\(type)"
    }

    required init?(coder aDecoder: NSCoder) { fatalError() }

    func takeDamage(_ amount: Int) {
        guard !isDestroyed else { return }
        currentHP = max(0, currentHP - amount)
        updateHPBar()

        // Shake effect
        let shake = SKAction.sequence([
            SKAction.moveBy(x: -5, y: 0, duration: 0.05),
            SKAction.moveBy(x: 10, y: 0, duration: 0.05),
            SKAction.moveBy(x: -5, y: 0, duration: 0.05)
        ])
        run(shake)

        if currentHP <= 0 { destroy() }
    }

    private func updateHPBar() {
        let ratio = CGFloat(currentHP) / CGFloat(maxHP)
        let barWidth: CGFloat = 60
        hpFill.xScale = ratio
        hpFill.position = CGPoint(x: -(barWidth * (1 - ratio)) / 2, y: 42)
    }

    private func destroy() {
        isDestroyed = true
        bodyLabel.text = "💥"
        nameLabel.removeFromParent()
        hpBar.removeFromParent()
        hpFill.removeFromParent()
        onDestroyed()
    }

    func update(deltaTime: TimeInterval, enemies: [TroopNode]) {
        guard !isDestroyed else { return }
        timeSinceLastAttack += deltaTime
        guard timeSinceLastAttack >= attackSpeed else { return }

        // Find nearest enemy in range
        let target = enemies
            .filter { !$0.isDead }
            .min(by: {
                hypot($0.position.x - position.x, $0.position.y - position.y) <
                hypot($1.position.x - position.x, $1.position.y - position.y)
            })

        guard let t = target else { return }
        let dist = hypot(t.position.x - position.x, t.position.y - position.y)
        guard dist <= attackRange else { return }

        timeSinceLastAttack = 0
        t.takeDamage(attackDamage)

        // Arrow effect
        let arrow = SKLabelNode(text: "✦")
        arrow.fontSize = 14
        arrow.fontColor = team == .player ? .cyan : .orange
        arrow.position = position
        parent?.addChild(arrow)
        arrow.run(SKAction.sequence([
            SKAction.move(to: t.position, duration: 0.2),
            SKAction.removeFromParent()
        ]))
    }
}
