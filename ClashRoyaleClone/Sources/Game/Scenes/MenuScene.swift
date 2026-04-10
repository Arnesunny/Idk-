import SpriteKit

class MenuScene: SKScene {

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.08, green: 0.08, blue: 0.2, alpha: 1)

        // Title
        let title = SKLabelNode(text: "⚔️ Clash Clone")
        title.fontSize = 44
        title.fontName = "AvenirNext-Bold"
        title.fontColor = .white
        title.position = CGPoint(x: size.width / 2, y: size.height * 0.65)
        addChild(title)

        let subtitle = SKLabelNode(text: "Das Tower-Defense Kartenspiel")
        subtitle.fontSize = 18
        subtitle.fontColor = .lightGray
        subtitle.position = CGPoint(x: size.width / 2, y: size.height * 0.57)
        addChild(subtitle)

        // Play button
        let btnBg = SKShapeNode(rectOf: CGSize(width: 200, height: 60), cornerRadius: 12)
        btnBg.fillColor = SKColor(red: 0.8, green: 0.2, blue: 0.2, alpha: 1)
        btnBg.strokeColor = .clear
        btnBg.name = "playButton"
        btnBg.position = CGPoint(x: size.width / 2, y: size.height * 0.42)
        addChild(btnBg)

        let btnLabel = SKLabelNode(text: "SPIELEN ▶")
        btnLabel.fontSize = 22
        btnLabel.fontName = "AvenirNext-Bold"
        btnLabel.fontColor = .white
        btnLabel.verticalAlignmentMode = .center
        btnLabel.name = "playButton"
        btnBg.addChild(btnLabel)

        // Pulsing animation
        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.05, duration: 0.5),
            SKAction.scale(to: 1.0, duration: 0.5)
        ])
        btnBg.run(SKAction.repeatForever(pulse))

        // Cards preview
        let cards = CardType.allCases.map { CardDefinition.definition(for: $0) }
        for (i, card) in cards.enumerated() {
            let lbl = SKLabelNode(text: card.emoji)
            lbl.fontSize = 32
            let spacing: CGFloat = 50
            let totalW = spacing * CGFloat(cards.count - 1)
            lbl.position = CGPoint(
                x: size.width / 2 - totalW / 2 + CGFloat(i) * spacing,
                y: size.height * 0.25
            )
            addChild(lbl)

            // Float animation
            let float = SKAction.sequence([
                SKAction.moveBy(x: 0, y: 8, duration: 0.5 + Double(i) * 0.1),
                SKAction.moveBy(x: 0, y: -8, duration: 0.5 + Double(i) * 0.1)
            ])
            lbl.run(SKAction.repeatForever(float))
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let nodes = self.nodes(at: touch.location(in: self))
        guard nodes.contains(where: { $0.name == "playButton" }) else { return }

        let game = GameScene(size: size)
        game.scaleMode = scaleMode
        let transition = SKTransition.push(with: .up, duration: 0.4)
        view?.presentScene(game, transition: transition)
    }
}
