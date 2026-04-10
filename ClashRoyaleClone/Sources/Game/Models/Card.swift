import SpriteKit

enum CardType: String, CaseIterable {
    case knight = "Knight"
    case archer = "Archer"
    case giant = "Giant"
    case fireball = "Fireball"
    case arrows = "Arrows"
    case skeleton = "Skeleton"
}

enum TroopTarget {
    case buildings
    case ground
    case air
    case all
}

struct CardDefinition {
    let type: CardType
    let manaCost: Int
    let displayName: String
    let emoji: String

    // Troop stats (nil for spells)
    let hp: Int?
    let damage: Int?
    let attackSpeed: TimeInterval?
    let moveSpeed: CGFloat?
    let range: CGFloat?
    let isFlying: Bool
    let targets: TroopTarget

    // Spell stats
    let spellRadius: CGFloat?
    let spellDamage: Int?

    static let all: [CardDefinition] = [
        CardDefinition(
            type: .knight,
            manaCost: 3,
            displayName: "Ritter",
            emoji: "⚔️",
            hp: 1400,
            damage: 160,
            attackSpeed: 1.2,
            moveSpeed: 60,
            range: 80,
            isFlying: false,
            targets: .ground,
            spellRadius: nil,
            spellDamage: nil
        ),
        CardDefinition(
            type: .archer,
            manaCost: 3,
            displayName: "Schütze",
            emoji: "🏹",
            hp: 340,
            damage: 80,
            attackSpeed: 1.0,
            moveSpeed: 60,
            range: 200,
            isFlying: false,
            targets: .all,
            spellRadius: nil,
            spellDamage: nil
        ),
        CardDefinition(
            type: .giant,
            manaCost: 5,
            displayName: "Riese",
            emoji: "👹",
            hp: 4000,
            damage: 200,
            attackSpeed: 1.5,
            moveSpeed: 40,
            range: 90,
            isFlying: false,
            targets: .buildings,
            spellRadius: nil,
            spellDamage: nil
        ),
        CardDefinition(
            type: .skeleton,
            manaCost: 1,
            displayName: "Skelett",
            emoji: "💀",
            hp: 150,
            damage: 60,
            attackSpeed: 0.8,
            moveSpeed: 80,
            range: 70,
            isFlying: false,
            targets: .ground,
            spellRadius: nil,
            spellDamage: nil
        ),
        CardDefinition(
            type: .fireball,
            manaCost: 4,
            displayName: "Feuerball",
            emoji: "🔥",
            hp: nil,
            damage: nil,
            attackSpeed: nil,
            moveSpeed: nil,
            range: nil,
            isFlying: false,
            targets: .all,
            spellRadius: 120,
            spellDamage: 600
        ),
        CardDefinition(
            type: .arrows,
            manaCost: 3,
            displayName: "Pfeile",
            emoji: "➿",
            hp: nil,
            damage: nil,
            attackSpeed: nil,
            moveSpeed: nil,
            range: nil,
            isFlying: false,
            targets: .all,
            spellRadius: 150,
            spellDamage: 200
        )
    ]

    static func definition(for type: CardType) -> CardDefinition {
        return all.first { $0.type == type }!
    }
}
