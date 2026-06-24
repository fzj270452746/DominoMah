import SpriteKit

class LevelSelectScene: SKScene {

    private let worldID: Int
    private var progress: GameProgress
    private var safeTop: CGFloat = 44

    init(size: CGSize, worldID: Int) {
        self.worldID = worldID
        self.progress = GameProgress.load()
        super.init(size: size)
    }

    required init?(coder aDecoder: NSCoder) { fatalError() }

    override func didMove(to view: SKView) {
        scaleMode = .aspectFill
        safeTop = view.safeAreaInsets.top
        progress = GameProgress.load()
        setupBackground()
        setupHeader()
        setupLevelGrid()
    }

    private func setupBackground() {
        let bg = SKSpriteNode(color: UIColor(red:0.96, green:0.92, blue:0.84, alpha:1), size: size)
        bg.position = CGPoint(x: size.width/2, y: size.height/2)
        bg.zPosition = -5
        addChild(bg)
    }

    private func setupHeader() {
        let worldNames = ["", "Initiation", "The Turn", "Heavy Rain", "Fireworks", "Mixed Ranks", "The Final"]
        let header = SKNode()
        header.position = CGPoint(x: size.width/2, y: size.height - safeTop - 28)

        let backBtn = makeTextNode(text: "← Worlds", name: "btnBack", fontSize: 15)
        backBtn.position = CGPoint(x: -size.width/2 + 55, y: 0)
        header.addChild(backBtn)

        let title = SKLabelNode(text: "World \(worldID): \(worldNames[min(worldID, 6)])")
        title.fontName = "AvenirNext-Bold"
        title.fontSize = 18
        title.fontColor = UIColor(red:0.17, green:0.12, blue:0.08, alpha:1)
        title.horizontalAlignmentMode = .center
        title.verticalAlignmentMode = .center
        header.addChild(title)

        addChild(header)
    }

    private func setupLevelGrid() {
        let cols = 4
        let padding: CGFloat = 16
        let cardW = (size.width - padding * CGFloat(cols + 1)) / CGFloat(cols)
        let cardH = cardW * 1.1
        let topY = size.height - safeTop - 90

        for i in 0..<10 {
            let levelID = (worldID - 1) * 10 + i + 1
            let col = i % cols
            let row = i / cols
            let x = padding + CGFloat(col) * (cardW + padding) + cardW/2
            let y = topY - CGFloat(row) * (cardH + padding)
            let unlocked = progress.isLevelUnlocked(levelID)
            let stars = progress.starsForLevel(levelID)
            addLevelCard(levelID: levelID, levelInWorld: i + 1, position: CGPoint(x: x, y: y),
                         size: CGSize(width: cardW, height: cardH),
                         unlocked: unlocked, stars: stars)
        }
    }

    private func addLevelCard(levelID: Int, levelInWorld: Int, position: CGPoint, size: CGSize, unlocked: Bool, stars: Int) {
        let card = SKNode()
        card.position = position
        card.name = "level_\(levelID)"

        let bg = SKShapeNode(rect: CGRect(x: -size.width/2, y: -size.height/2, width: size.width, height: size.height), cornerRadius: 10)
        if unlocked {
            bg.fillColor = UIColor(red:0.17, green:0.12, blue:0.08, alpha:0.88)
            bg.strokeColor = starsColor(stars: stars)
            bg.lineWidth = 2
        } else {
            bg.fillColor = UIColor(red:0.75, green:0.72, blue:0.68, alpha:0.5)
            bg.strokeColor = UIColor(red:0.6, green:0.57, blue:0.52, alpha:0.5)
            bg.lineWidth = 1
        }
        card.addChild(bg)

        if !unlocked {
            let numLabel = SKLabelNode(text: "\(levelInWorld)")
            numLabel.fontName = "AvenirNext-Bold"
            numLabel.fontSize = 20
            numLabel.fontColor = UIColor.gray
            numLabel.horizontalAlignmentMode = .center
            numLabel.verticalAlignmentMode = .center
            numLabel.position = CGPoint(x: 0, y: size.height * 0.18)
            card.addChild(numLabel)

            let lock = SKLabelNode(text: "🔒")
            lock.fontSize = 16
            lock.horizontalAlignmentMode = .center
            lock.verticalAlignmentMode = .center
            lock.position = CGPoint(x: 0, y: -size.height * 0.18)
            card.addChild(lock)
        } else {
            let numLabel = SKLabelNode(text: "\(levelInWorld)")
            numLabel.fontName = "AvenirNext-Bold"
            numLabel.fontSize = 26
            numLabel.fontColor = .white
            numLabel.horizontalAlignmentMode = .center
            numLabel.verticalAlignmentMode = .center
            numLabel.position = CGPoint(x: 0, y: stars > 0 ? 8 : 0)
            card.addChild(numLabel)

            if stars > 0 {
                let starRow = makeStarRow(count: stars)
                starRow.position = CGPoint(x: 0, y: -size.height/2 + 14)
                card.addChild(starRow)
            }
        }

        let hasReplay = progress.starsForLevel(levelID) > 0 && ReplaySystem.shared.loadBestReplay(levelID: levelID) != nil
        if hasReplay {
            let replayBtn = makeTextNode(text: "▶", name: "replay_\(levelID)", fontSize: 10)
            replayBtn.position = CGPoint(x: size.width/2 - 10, y: size.height/2 - 10)
            card.addChild(replayBtn)
        }

        addChild(card)
    }

    private func starsColor(stars: Int) -> UIColor {
        switch stars {
        case 3: return UIColor(red:0.83, green:0.65, blue:0.29, alpha:1)
        case 2: return UIColor(red:0.6, green:0.6, blue:0.6, alpha:1)
        case 1: return UIColor(red:0.5, green:0.38, blue:0.28, alpha:1)
        default: return UIColor(red:0.35, green:0.30, blue:0.25, alpha:0.8)
        }
    }

    private func makeStarRow(count: Int) -> SKNode {
        let node = SKNode()
        let spacing: CGFloat = 12
        let totalW = CGFloat(3) * spacing
        for i in 0..<3 {
            let star = SKLabelNode(text: i < count ? "★" : "☆")
            star.fontName = "AvenirNext-Bold"
            star.fontSize = 10
            star.fontColor = i < count ? UIColor(red:0.83, green:0.65, blue:0.29, alpha:1) : UIColor.gray
            star.position = CGPoint(x: -totalW/2 + CGFloat(i)*spacing, y: 0)
            star.horizontalAlignmentMode = .center
            star.verticalAlignmentMode = .center
            node.addChild(star)
        }
        return node
    }

    private func makeTextNode(text: String, name: String, fontSize: CGFloat) -> SKNode {
        let node = SKNode()
        node.name = name
        let label = SKLabelNode(text: text)
        label.fontName = "AvenirNext-Medium"
        label.fontSize = fontSize
        label.fontColor = UIColor(red:0.4, green:0.35, blue:0.28, alpha:1)
        label.horizontalAlignmentMode = .center
        label.verticalAlignmentMode = .center
        node.addChild(label)
        return node
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let loc = touch.location(in: self)
        for node in nodes(at: loc) {
            let name = node.name ?? node.parent?.name ?? node.parent?.parent?.name ?? ""
            if name == "btnBack" {
                view?.presentScene(WorldSelectScene(size: size), transition: SKTransition.push(with: .right, duration: 0.3))
                return
            }
            if name.hasPrefix("level_"), let lvlID = Int(name.dropFirst(6)) {
                if progress.isLevelUnlocked(lvlID) {
                    let pulse = SKAction.sequence([SKAction.scale(to:0.95, duration:0.07), SKAction.scale(to:1.0, duration:0.07)])
                    self.childNode(withName: name)?.run(pulse)
                    HapticManager.shared.tileSelected()
                    launchLevel(levelID: lvlID)
                    return
                }
            }
            if name.hasPrefix("replay_"), let lvlID = Int(name.dropFirst(7)) {
                launchReplay(levelID: lvlID)
                return
            }
        }
    }

    private func launchLevel(levelID: Int) {
        guard let levelData = LevelDataProvider.level(id: levelID) else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
            guard let self = self else { return }
            let gameVC = GameViewController()
            gameVC.pendingLevelData = levelData
            gameVC.returnToScene = self
            gameVC.modalPresentationStyle = .fullScreen
            if let vc = self.view?.window?.rootViewController {
                vc.present(gameVC, animated: true)
            }
        }
    }

    private func launchReplay(levelID: Int) {
        guard let replay = ReplaySystem.shared.loadBestReplay(levelID: levelID),
              let levelData = LevelDataProvider.level(id: levelID) else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
            guard let self = self else { return }
            let replayVC = ReplayViewController()
            replayVC.levelData = levelData
            replayVC.replayRecord = replay
            replayVC.modalPresentationStyle = .fullScreen
            if let vc = self.view?.window?.rootViewController {
                vc.present(replayVC, animated: true)
            }
        }
    }
}
