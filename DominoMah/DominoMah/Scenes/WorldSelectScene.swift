import SpriteKit

class WorldSelectScene: SKScene {

    private var progress: GameProgress = GameProgress.load()
    private var safeTop: CGFloat = 44

    override func didMove(to view: SKView) {
        scaleMode = .aspectFill
        safeTop = view.safeAreaInsets.top
        progress = GameProgress.load()
        setupBackground()
        setupHeader()
        setupWorldGrid()
    }

    private func setupBackground() {
        let bg = SKSpriteNode(color: UIColor(red:0.96, green:0.92, blue:0.84, alpha:1), size: size)
        bg.position = CGPoint(x: size.width/2, y: size.height/2)
        bg.zPosition = -5
        addChild(bg)
    }

    private func setupHeader() {
        let header = SKNode()
        header.position = CGPoint(x: size.width/2, y: size.height - safeTop - 28)

        let backBtn = makeTextButton(text: "←  Back", name: "btnBack", fontSize: 15)
        backBtn.position = CGPoint(x: -size.width/2 + 50, y: 0)
        header.addChild(backBtn)

        let title = SKLabelNode(text: "Select World")
        title.fontName = "AvenirNext-Bold"
        title.fontSize = 20
        title.fontColor = UIColor(red:0.17, green:0.12, blue:0.08, alpha:1)
        title.horizontalAlignmentMode = .center
        title.verticalAlignmentMode = .center
        header.addChild(title)

        addChild(header)
    }

    private func setupWorldGrid() {
        let worldNames = ["Initiation", "The Turn", "Heavy Rain", "Fireworks", "Mixed Ranks", "The Final"]
        let worldIcons = ["☰", "↩", "⚖", "✦", "⊕", "★"]

        let padding: CGFloat = 16
        let cols = 2
        let cardW = (size.width - padding * CGFloat(cols + 1)) / CGFloat(cols)
        let cardH: CGFloat = 108

        // Top of grid sits just below the header
        let gridTop = size.height - safeTop - 80

        for i in 0..<6 {
            let col = i % cols
            let row = i / cols
            // Card origin = top-left corner of the grid cell, then offset to card centre
            let x = padding + CGFloat(col) * (cardW + padding) + cardW / 2
            let y = gridTop - CGFloat(row) * (cardH + padding) - cardH / 2
            let worldID = i + 1
            let unlocked = worldID <= progress.unlockedWorldID
            let stars = worldStars(worldID: worldID)
            addWorldCard(worldID: worldID, name: worldNames[i], icon: worldIcons[i],
                         position: CGPoint(x: x, y: y),
                         size: CGSize(width: cardW, height: cardH),
                         unlocked: unlocked, stars: stars)
        }
    }

    private func worldStars(worldID: Int) -> Int {
        let levels = ((worldID-1)*10+1)...((worldID)*10)
        return levels.reduce(0) { $0 + (progress.starsForLevel($1)) }
    }

    private func addWorldCard(worldID: Int, name: String, icon: String, position: CGPoint, size: CGSize, unlocked: Bool, stars: Int) {
        let card = SKNode()
        card.position = position
        card.name = "world_\(worldID)"

        // Background
        let bg = SKShapeNode(rect: CGRect(x: -size.width/2, y: -size.height/2, width: size.width, height: size.height), cornerRadius: 12)
        bg.fillColor = unlocked
            ? UIColor(red:0.17, green:0.12, blue:0.08, alpha:0.9)
            : UIColor(red:0.6,  green:0.57, blue:0.52, alpha:0.5)
        bg.strokeColor = unlocked
            ? UIColor(red:0.83, green:0.65, blue:0.29, alpha:1)
            : UIColor(red:0.5,  green:0.47, blue:0.42, alpha:0.6)
        bg.lineWidth = unlocked ? 1.5 : 1
        card.addChild(bg)

        let goldColor  = unlocked ? UIColor(red:0.83, green:0.65, blue:0.29, alpha:1)  : UIColor.gray
        let goldFaded  = unlocked ? UIColor(red:0.83, green:0.65, blue:0.29, alpha:0.7) : UIColor.gray
        let textColor  = unlocked ? UIColor.white : UIColor.gray

        // "World N" tag — top-left
        let worldNum = SKLabelNode(text: "WORLD \(worldID)")
        worldNum.fontName = "AvenirNext-Bold"
        worldNum.fontSize = 10
        worldNum.fontColor = goldFaded
        worldNum.horizontalAlignmentMode = .left
        worldNum.verticalAlignmentMode = .center
        worldNum.position = CGPoint(x: -size.width/2 + 12, y: size.height/2 - 16)
        card.addChild(worldNum)

        // Large icon — left-centre
        let iconLabel = SKLabelNode(text: icon)
        iconLabel.fontName = "AvenirNext-Bold"
        iconLabel.fontSize = 28
        iconLabel.fontColor = goldColor
        iconLabel.horizontalAlignmentMode = .center
        iconLabel.verticalAlignmentMode = .center
        iconLabel.position = CGPoint(x: -size.width/2 + 30, y: 4)
        card.addChild(iconLabel)

        // World name — right of icon, vertically centred
        let nameLabel = SKLabelNode(text: name)
        nameLabel.fontName = "AvenirNext-Bold"
        nameLabel.fontSize = 15
        nameLabel.fontColor = textColor
        nameLabel.horizontalAlignmentMode = .left
        nameLabel.verticalAlignmentMode = .center
        nameLabel.position = CGPoint(x: -size.width/2 + 54, y: 4)
        card.addChild(nameLabel)

        // Star progress bar — bottom strip
        let barW = size.width - 24
        let starBar = makeStarBar(earned: stars, max: 30, width: barW)
        starBar.position = CGPoint(x: -barW/2, y: -size.height/2 + 18)
        card.addChild(starBar)

        // Lock overlay
        if !unlocked {
            let lock = SKLabelNode(text: "🔒")
            lock.fontSize = 20
            lock.horizontalAlignmentMode = .center
            lock.verticalAlignmentMode = .center
            lock.position = CGPoint(x: size.width/2 - 20, y: 4)
            card.addChild(lock)
        }

        addChild(card)
    }

    private func makeStarBar(earned: Int, max: Int, width: CGFloat) -> SKNode {
        let node = SKNode()
        let fraction = max > 0 ? CGFloat(earned) / CGFloat(max) : 0

        // Track (full width, centred on node origin)
        let track = SKShapeNode(rect: CGRect(x: 0, y: 0, width: width, height: 4), cornerRadius: 2)
        track.fillColor = UIColor.white.withAlphaComponent(0.15)
        track.strokeColor = .clear
        node.addChild(track)

        // Fill
        if fraction > 0 {
            let fill = SKShapeNode(rect: CGRect(x: 0, y: 0, width: width * fraction, height: 4), cornerRadius: 2)
            fill.fillColor = UIColor(red:0.83, green:0.65, blue:0.29, alpha:1)
            fill.strokeColor = .clear
            node.addChild(fill)
        }

        // Label right-aligned
        let label = SKLabelNode(text: "\(earned)/\(max) ⭐")
        label.fontName = "AvenirNext-Medium"
        label.fontSize = 9
        label.fontColor = UIColor(red:0.83, green:0.65, blue:0.29, alpha:0.8)
        label.position = CGPoint(x: width, y: 6)
        label.horizontalAlignmentMode = .right
        node.addChild(label)

        return node
    }

    private func makeTextButton(text: String, name: String, fontSize: CGFloat) -> SKNode {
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
                view?.presentScene(MainMenuScene(size: size), transition: SKTransition.push(with: .right, duration: 0.3))
                return
            }
            if name.hasPrefix("world_"), let wID = Int(name.dropFirst(6)) {
                if wID <= progress.unlockedWorldID {
                    let pulse = SKAction.sequence([SKAction.scale(to:0.95, duration:0.07), SKAction.scale(to:1.0, duration:0.07)])
                    self.childNode(withName: name)?.run(pulse)
                    HapticManager.shared.tileSelected()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
                        guard let self = self else { return }
                        let scene = LevelSelectScene(size: self.size, worldID: wID)
                        scene.scaleMode = .aspectFill
                        self.view?.presentScene(scene, transition: SKTransition.push(with: .left, duration: 0.3))
                    }
                    return
                } else {
                    HapticManager.shared.tilePushed()
                }
            }
        }
    }
}
