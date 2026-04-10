import SpriteKit

class TroopNode: SKNode {
    let definition: CardDefinition
    let team: Team

    private var currentHP: Int
    private let maxHP: Int

    private let bodyLabel: SKLabelNode
    private let hpBar: SKShapeNode
    private let hpFill: SKShapeNode

    var isAttacking = false
    var attackTarget: SKNode? = nil
    var timeSinceLastAttack: TimeInterval = 0

    init(definition: CardDefinition, team: Team) {
        self.definition = definition
        self.team = team
        self.maxHP = definition.hp ?? 100
        self.currentHP = self.maxHP

        bodyLabel = SKLabelNode(text: definition.emoji)
        bodyLabel.fontSize = 36
        bodyLabel.verticalAlignmentMode = .center

        let barWidth: CGFloat = 50
        let barHeight: CGFloat = 6
        hpBar = SKShapeNode(rectOf: CGSize(width: barWidth, height: barHeight), cornerRadius: 2)
        hpBar.fillColor = .darkGray
        hpBar.strokeColor = .clear
        hpBar.position = CGPoint(x: 0, y: 28)

        hpFill = SKShapeNode(rectOf: CGSize(width: barWidth, height: barHeight), cornerRadius: 2)
        hpFill.fillColor = team == .player ? .green : .red
        hpFill.strokeColor = .clear
        hpFill.position = hpBar.position

        super.init()

        addChild(bodyLabel)
        addChild(hpBar)
        addChild(hpFill)

        // Flip enemy troops visually
        if team == .enemy {
            bodyLabel.yScale = -1
        }

        name = "troop_\(team)_\(definition.type.rawValue)"
    }

    required init?(coder aDecoder: NSCoder) { fatalError() }

    func takeDamage(_ amount: Int) {
        currentHP = max(0, currentHP - amount)
        updateHPBar()
        if currentHP <= 0 {
            die()
        }
    }

    private func updateHPBar() {
        let ratio = CGFloat(currentHP) / CGFloat(maxHP)
        let barWidth: CGFloat = 50
        hpFill.xScale = ratio
        hpFill.position = CGPoint(x: -(barWidth * (1 - ratio)) / 2, y: 28)
    }

    private func die() {
        let pop = SKAction.sequence([
            SKAction.scale(to: 1.3, duration: 0.1),
            SKAction.scale(to: 0, duration: 0.2),
            SKAction.removeFromParent()
        ])
        run(pop)
    }

    var isDead: Bool { currentHP <= 0 }

    func update(deltaTime: TimeInterval, enemies: [TroopNode], enemyTowers: [TowerNode]) {
        guard !isDead else { return }

        timeSinceLastAttack += deltaTime
        let attackSpeed = definition.attackSpeed ?? 1.0
        let range = definition.range ?? 80
        let moveSpeed = definition.moveSpeed ?? 60

        // Find nearest target
        if let target = nearestTarget(enemies: enemies, towers: enemyTowers, range: range) {
            attackTarget = target
            isAttacking = true

            if timeSinceLastAttack >= attackSpeed {
                timeSinceLastAttack = 0
                performAttack(target: target)
            }
        } else {
            isAttacking = false
            attackTarget = nil
            // March toward enemy base
            march(deltaTime: deltaTime, speed: moveSpeed)
        }
    }

    private func nearestTarget(enemies: [TroopNode], towers: [TowerNode], range: CGFloat) -> SKNode? {
        var nearest: SKNode? = nil
        var nearestDist = CGFloat.infinity

        let candidates: [SKNode] = enemies.filter { !$0.isDead } + towers.filter { !$0.isDestroyed }

        for candidate in candidates {
            let dist = hypot(candidate.position.x - position.x, candidate.position.y - position.y)
            if dist < range && dist < nearestDist {
                nearestDist = dist
                nearest = candidate
            }
        }
        return nearest
    }

    private func performAttack(target: SKNode) {
        let damage = definition.damage ?? 0

        // Flash attack effect
        let flash = SKSpriteNode(color: .yellow, size: CGSize(width: 10, height: 10))
        flash.position = CGPoint(
            x: (target.position.x + position.x) / 2,
            y: (target.position.y + position.y) / 2
        )
        parent?.addChild(flash)
        flash.run(SKAction.sequence([
            SKAction.fadeOut(withDuration: 0.15),
            SKAction.removeFromParent()
        ]))

        if let troopTarget = target as? TroopNode {
            troopTarget.takeDamage(damage)
        } else if let towerTarget = target as? TowerNode {
            towerTarget.takeDamage(damage)
        }
    }

    private func march(deltaTime: TimeInterval, speed: CGFloat) {
        let direction: CGFloat = team == .player ? 1 : -1
        position.y += direction * speed * CGFloat(deltaTime)
    }
}
