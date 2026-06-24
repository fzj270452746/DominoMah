import SpriteKit

class ResultScene: SKScene {

    let moves: Int
    let chainCount: Int
    let explosionCount: Int
    let allFallen: Bool
    let levelData: LevelData
    var onNext: (() -> Void)?
    var onReplay: (() -> Void)?
    var onBack: (() -> Void)?

    init(size: CGSize, levelData: LevelData, moves: Int, chainCount: Int, explosionCount: Int, allFallen: Bool) {
        self.moves = moves
        self.chainCount = chainCount
        self.explosionCount = explosionCount
        self.allFallen = allFallen
        self.levelData = levelData
        super.init(size: size)
    }

    required init?(coder aDecoder: NSCoder) { fatalError() }

    override func didMove(to view: SKView) {
        scaleMode = .aspectFill
        setupBlurBg()
        setupPanel()
        if allFallen { animateStars() }
    }

    private func setupBlurBg() {
        let dim = SKSpriteNode(color: UIColor.black.withAlphaComponent(0.6), size: size)
        dim.position = CGPoint(x: size.width/2, y: size.height/2)
        dim.zPosition = 0
        addChild(dim)
        dim.alpha = 0
        dim.run(SKAction.fadeAlpha(to: 0.6, duration: 0.25))
    }

    private func setupPanel() {
        let panelW: CGFloat = min(size.width - 48, 340)
        let panelH: CGFloat = allFallen ? 420 : 360
        let panel = SKNode()
        panel.position = CGPoint(x: size.width/2, y: size.height/2)
        panel.zPosition = 10
        panel.alpha = 0
        addChild(panel)

        let bg = SKShapeNode(rect: CGRect(x: -panelW/2, y: -panelH/2, width: panelW, height: panelH), cornerRadius: 18)
        bg.fillColor = UIColor(red:0.14, green:0.11, blue:0.09, alpha:0.97)
        bg.strokeColor = UIColor(red:0.83, green:0.65, blue:0.29, alpha:0.8)
        bg.lineWidth = 2
        panel.addChild(bg)

        let titleText = allFallen ? "All Fallen!" : "Keep Trying!"
        let title = SKLabelNode(text: titleText)
        title.fontName = "AvenirNext-Bold"
        title.fontSize = 26
        title.fontColor = allFallen ? UIColor(red:0.95, green:0.85, blue:0.40, alpha:1) : UIColor(red:0.76, green:0.65, blue:0.55, alpha:1)
        title.horizontalAlignmentMode = .center
        title.verticalAlignmentMode = .center
        title.position = CGPoint(x: 0, y: panelH/2 - 42)
        panel.addChild(title)

        if allFallen {
            // Star row
            let stars = starsForMoves(moves)
            let starNode = buildStars(count: stars, panelW: panelW)
            starNode.position = CGPoint(x: 0, y: panelH/2 - 100)
            starNode.name = "starRow"
            starNode.alpha = 0
            panel.addChild(starNode)

            // Save
            var prog = GameProgress.load()
            prog.recordResult(levelID: levelData.levelID, moves: moves, chainCount: chainCount, explosionCount: explosionCount)
            prog.save()
            SoundManager.shared.playStarReveal(count: stars)
        }

        // Stats
        let statsY = allFallen ? 20.0 : 40.0
        addStat(parent: panel, title: "Pushes", value: "\(moves)", y: statsY)
        addStat(parent: panel, title: "Chain", value: "\(chainCount)", y: statsY - 38)
        addStat(parent: panel, title: "Explosions", value: "\(explosionCount)", y: statsY - 76)

        // Buttons — keep everything inside the panel using consistent inset + gap.
        let sidePad: CGFloat = 20          // inset from panel edge
        let btnGap: CGFloat = 12           // gap between the two secondary buttons
        let btnY: CGFloat = -panelH/2 + 66
        let primaryW = panelW - sidePad * 2
        let secondaryW = (panelW - sidePad * 2 - btnGap) / 2
        let secondaryX = panelW/2 - sidePad - secondaryW/2   // center of the right button
        addActionButton(parent: panel, text: allFallen ? "Next Level" : "Retry", name: "btnNext", x: 0, y: btnY + 40, isPrimary: true, width: primaryW)
        addActionButton(parent: panel, text: "Replay", name: "btnReplay", x: -secondaryX, y: btnY - 14, isPrimary: false, width: secondaryW)
        addActionButton(parent: panel, text: "Levels", name: "btnBack", x: secondaryX, y: btnY - 14, isPrimary: false, width: secondaryW)

        panel.run(SKAction.sequence([
            SKAction.wait(forDuration: 0.2),
            SKAction.group([
                SKAction.fadeIn(withDuration: 0.25),
                SKAction.sequence([
                    SKAction.moveTo(y: size.height/2 + 30, duration: 0),
                    SKAction.moveTo(y: size.height/2, duration: 0.25)
                ])
            ])
        ]))
    }

    private func buildStars(count: Int, panelW: CGFloat) -> SKNode {
        let node = SKNode()
        let spacing: CGFloat = 56
        for i in 0..<3 {
            let filled = i < count
            let star = SKLabelNode(text: filled ? "★" : "☆")
            star.fontName = "AvenirNext-Bold"
            star.fontSize = filled ? 44 : 36
            star.fontColor = filled ? UIColor(red:0.95, green:0.75, blue:0.20, alpha:1) : UIColor.gray.withAlphaComponent(0.5)
            star.horizontalAlignmentMode = .center
            star.verticalAlignmentMode = .center
            star.position = CGPoint(x: CGFloat(i - 1) * spacing, y: 0)
            if filled {
                star.name = "star_\(i)"
                star.setScale(0)
            }
            node.addChild(star)
        }
        return node
    }

    private func addStat(parent: SKNode, title: String, value: String, y: CGFloat) {
        let titleLabel = SKLabelNode(text: title)
        titleLabel.fontName = "AvenirNext-Medium"
        titleLabel.fontSize = 13
        titleLabel.fontColor = UIColor.white.withAlphaComponent(0.5)
        titleLabel.position = CGPoint(x: -60, y: y)
        titleLabel.horizontalAlignmentMode = .right
        parent.addChild(titleLabel)

        let valueLabel = SKLabelNode(text: value)
        valueLabel.fontName = "AvenirNext-Bold"
        valueLabel.fontSize = 16
        valueLabel.fontColor = .white
        valueLabel.position = CGPoint(x: -40, y: y)
        valueLabel.horizontalAlignmentMode = .left
        parent.addChild(valueLabel)
    }

    private func addActionButton(parent: SKNode, text: String, name: String, x: CGFloat, y: CGFloat, isPrimary: Bool, width: CGFloat) {
        let btn = SKNode()
        btn.position = CGPoint(x: x, y: y)
        btn.name = name

        let bg = SKShapeNode(rect: CGRect(x: -width/2, y: -22, width: width, height: 44), cornerRadius: 10)
        bg.fillColor = isPrimary ? UIColor(red:0.83, green:0.65, blue:0.29, alpha:1) : UIColor.white.withAlphaComponent(0.12)
        bg.strokeColor = isPrimary ? UIColor(red:0.95, green:0.80, blue:0.40, alpha:1) : UIColor.white.withAlphaComponent(0.2)
        bg.lineWidth = 1
        btn.addChild(bg)

        let label = SKLabelNode(text: text)
        label.fontName = "AvenirNext-Bold"
        label.fontSize = isPrimary ? 17 : 14
        label.fontColor = isPrimary ? UIColor(red:0.12, green:0.09, blue:0.06, alpha:1) : .white
        label.horizontalAlignmentMode = .center
        label.verticalAlignmentMode = .center
        btn.addChild(label)

        parent.addChild(btn)
    }

    private func animateStars() {
        let starRow = childNode(withName: "//starRow")
        starRow?.run(SKAction.sequence([
            SKAction.wait(forDuration: 0.5),
            SKAction.fadeIn(withDuration: 0.1)
        ]))
        for i in 0..<starsForMoves(moves) {
            let delay = 0.55 + Double(i) * 0.25
            run(SKAction.sequence([
                SKAction.wait(forDuration: delay),
                SKAction.run { [weak self] in
                    let star = self?.childNode(withName: "//star_\(i)")
                    star?.run(SKAction.sequence([
                        SKAction.scale(to: 1.3, duration: 0.12),
                        SKAction.scale(to: 1.0, duration: 0.1)
                    ]))
                    SoundManager.shared.playStarReveal(count: 1)
                }
            ]))
        }
    }

    private func starsForMoves(_ m: Int) -> Int {
        if m <= 1 { return 3 }
        if m <= 2 { return 2 }
        return 1
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let loc = touch.location(in: self)
        for node in nodes(at: loc) {
            let name = node.name ?? node.parent?.name ?? ""
            switch name {
            case "btnNext":
                HapticManager.shared.tileSelected()
                onNext?()
            case "btnReplay":
                HapticManager.shared.tileSelected()
                onReplay?()
            case "btnBack":
                HapticManager.shared.tileSelected()
                onBack?()
            default: break
            }
        }
    }
}
