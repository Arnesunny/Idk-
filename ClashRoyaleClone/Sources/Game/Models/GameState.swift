import Foundation

enum Team {
    case player
    case enemy
}

enum GamePhase {
    case normal
    case overtime  // Last 60 seconds: mana fills 2x faster
    case ended
}

class GameState: ObservableObject {
    static let maxMana: CGFloat = 10
    static let manaRegenRate: CGFloat = 1.0       // per second normal
    static let overtimeManaRate: CGFloat = 2.0    // per second overtime
    static let gameDuration: TimeInterval = 180   // 3 minutes
    static let overtimeStart: TimeInterval = 120  // last 60s

    var playerMana: CGFloat = 5
    var enemyMana: CGFloat = 5
    var timeRemaining: TimeInterval = gameDuration
    var phase: GamePhase = .normal

    var playerCrowns: Int = 0
    var enemyCrowns: Int = 0

    var winner: Team? = nil

    var currentManaRate: CGFloat {
        phase == .overtime ? GameState.overtimeManaRate : GameState.manaRegenRate
    }

    func update(deltaTime: TimeInterval) {
        guard phase != .ended else { return }

        timeRemaining -= deltaTime
        if timeRemaining <= 0 {
            timeRemaining = 0
            if phase != .ended {
                endGame()
            }
            return
        }

        if timeRemaining <= (GameState.gameDuration - GameState.overtimeStart) && phase == .normal {
            phase = .overtime
        }

        let rate = currentManaRate * CGFloat(deltaTime)
        playerMana = min(GameState.maxMana, playerMana + rate)
        enemyMana = min(GameState.maxMana, enemyMana + rate)
    }

    func canPlayerPlay(card: CardDefinition) -> Bool {
        return playerMana >= CGFloat(card.manaCost)
    }

    func playerPlay(card: CardDefinition) {
        playerMana -= CGFloat(card.manaCost)
    }

    func enemyPlay(card: CardDefinition) {
        enemyMana -= CGFloat(card.manaCost)
    }

    func towerDestroyed(team: Team) {
        if team == .player {
            enemyCrowns += 1
        } else {
            playerCrowns += 1
        }
        checkWinCondition()
    }

    private func checkWinCondition() {
        if playerCrowns >= 3 {
            winner = .player
            phase = .ended
        } else if enemyCrowns >= 3 {
            winner = .enemy
            phase = .ended
        }
    }

    func endGame() {
        phase = .ended
        if playerCrowns > enemyCrowns {
            winner = .player
        } else if enemyCrowns > playerCrowns {
            winner = .enemy
        } else {
            winner = nil // draw
        }
    }
}
