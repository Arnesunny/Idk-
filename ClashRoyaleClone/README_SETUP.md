# ClashRoyaleClone – iOS Setup

## Projekt öffnen

1. Xcode öffnen (macOS erforderlich)
2. **File → New → Project** → iOS → Game → SpriteKit auswählen
3. Produktname: `ClashRoyaleClone`
4. Die Dateien aus `Sources/Game/` in das Xcode-Projekt ziehen

## Alternativ: Xcode-Projekt direkt erstellen

```
Xcode → File → New → Project
  Template:   iOS › Game
  Game Tech:  SpriteKit
  Language:   Swift
  Bundle ID:  com.yourname.clashroyaleclone
```

Dann alle `.swift` Dateien aus `Sources/Game/` in den Projektnavigator ziehen.

## Projektstruktur

```
Sources/Game/
├── AppDelegate.swift          – App-Einstiegspunkt
├── GameViewController.swift   – SKView Host
├── Models/
│   ├── Card.swift             – Kartendefinitionen (6 Karten)
│   └── GameState.swift        – Spielzustand, Mana, Timer
├── Nodes/
│   ├── TroopNode.swift        – Einheiten (Bewegung, KI, Kampf)
│   ├── TowerNode.swift        – Türme (HP, Auto-Angriff)
│   └── CardHandNode.swift     – Karten-UI unten
├── Managers/
│   └── EnemyAI.swift          – Gegner-KI
└── Scenes/
    ├── MenuScene.swift        – Hauptmenü
    └── GameScene.swift        – Spielszene
```

## Spielmechanik

| Feature | Detail |
|---|---|
| Karten | 6 Karten: Ritter, Schütze, Riese, Skelett, Feuerball, Pfeile |
| Mana | Regeneriert automatisch (1/s), max. 10 |
| Türme | 3 Türme pro Seite (2 Prinzessin + 1 König) |
| Ziel | 3 feindliche Türme zerstören oder nach 3min mehr Kronen haben |
| Overtime | Letzte Minute: Mana regeneriert 2x schneller |
| KI-Gegner | Spielt alle 4s eine Karte, wenn genug Mana |

## Karte spielen

1. Karte unten antippen → gelb markiert
2. In die **eigene Hälfte** (untere Hälfte) tippen → Einheit erscheint
3. Einheiten marschieren automatisch zum Feind
