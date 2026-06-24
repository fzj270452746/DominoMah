import SpriteKit

class MainMenuScene: SKScene {

    override func didMove(to view: SKView) {
        scaleMode = .aspectFill
        setupBackground()
        setupTitle()
        setupButtons()
        setupDecoTiles()
        animateDecoTiles()
    }

    private func setupBackground() {
        let bg = SKSpriteNode(color: UIColor(red:0.12, green:0.10, blue:0.08, alpha:1), size: size)
        bg.position = CGPoint(x: size.width/2, y: size.height/2)
        bg.zPosition = -10
        addChild(bg)

        // Ink wash texture overlay
        let wash = SKShapeNode(rectOf: size)
        wash.fillColor = UIColor(red:0.96, green:0.92, blue:0.84, alpha:1)
        wash.strokeColor = .clear
        wash.position = CGPoint(x: size.width/2, y: size.height/2)
        wash.zPosition = -9
        addChild(wash)

        // Vignette
        let vignette = SKShapeNode(rectOf: size)
        vignette.fillColor = .clear
        vignette.strokeColor = .clear
        vignette.position = CGPoint(x: size.width/2, y: size.height/2)
        vignette.zPosition = -8
        addChild(vignette)
    }

    private func setupTitle() {
        let titleGroup = SKNode()
        titleGroup.position = CGPoint(x: size.width/2, y: size.height * 0.72)

        let titleEn = SKLabelNode(text: "Domino Mahjong")
        titleEn.fontName = "HiraMinProN-W6"
        titleEn.fontSize = 32
        titleEn.fontColor = UIColor(red:0.17, green:0.12, blue:0.08, alpha:1)
        titleEn.horizontalAlignmentMode = .center
        titleEn.verticalAlignmentMode = .center
        titleGroup.addChild(titleEn)

        let subtitle = SKLabelNode(text: "One Push · One Chain · All Fall")
        subtitle.fontName = "AvenirNext-Medium"
        subtitle.fontSize = 13
        subtitle.fontColor = UIColor(red:0.55, green:0.48, blue:0.38, alpha:1)
        subtitle.position = CGPoint(x: 0, y: -38)
        subtitle.horizontalAlignmentMode = .center
        titleGroup.addChild(subtitle)

        let deco = SKShapeNode(rectOf: CGSize(width: 200, height: 2))
        deco.fillColor = UIColor(red:0.83, green:0.65, blue:0.29, alpha:0.6)
        deco.strokeColor = .clear
        deco.position = CGPoint(x: 0, y: -22)
        titleGroup.addChild(deco)

        addChild(titleGroup)
    }

    private func setupButtons() {
        let centerX = size.width / 2
        let startY = size.height * 0.48

        addMenuButton(title: "Play", subtitle: nil, position: CGPoint(x: centerX, y: startY), name: "btnPlay", isPrimary: true)
        addMenuButton(title: "Daily Challenge", subtitle: nil, position: CGPoint(x: centerX, y: startY - 72), name: "btnDaily", isPrimary: false)
        addMenuButton(title: "Settings", subtitle: nil, position: CGPoint(x: centerX, y: startY - 144), name: "btnSettings", isPrimary: false)
    }

    private func addMenuButton(title: String, subtitle: String?, position: CGPoint, name: String, isPrimary: Bool) {
        let btn = SKNode()
        btn.position = position
        btn.name = name

        let w: CGFloat = 220, h: CGFloat = 52
        let bg = SKShapeNode(rect: CGRect(x: -w/2, y: -h/2, width: w, height: h), cornerRadius: 10)
        if isPrimary {
            bg.fillColor = UIColor(red:0.17, green:0.12, blue:0.08, alpha:1)
            bg.strokeColor = UIColor(red:0.83, green:0.65, blue:0.29, alpha:1)
            bg.lineWidth = 1.5
        } else {
            bg.fillColor = UIColor(red:0.85, green:0.80, blue:0.72, alpha:1)
            bg.strokeColor = UIColor(red:0.65, green:0.58, blue:0.48, alpha:1)
            bg.lineWidth = 1
        }
        bg.zPosition = 1
        btn.addChild(bg)

        let label = SKLabelNode(text: title)
        label.fontName = "AvenirNext-Bold"
        label.fontSize = isPrimary ? 20 : 17
        label.fontColor = isPrimary ? UIColor(red:0.96, green:0.92, blue:0.84, alpha:1) : UIColor(red:0.17, green:0.12, blue:0.08, alpha:1)
        label.horizontalAlignmentMode = .center
        label.verticalAlignmentMode = .center
        label.zPosition = 2
        btn.addChild(label)

        addChild(btn)
    }

    private func setupDecoTiles() {
        let decoTypes: [TileType] = [.man1, .east, .plum, .pin5, .hatsu, .spring, .sou3, .north, .mum]
        let positions: [CGPoint] = [
            CGPoint(x: 30, y: size.height * 0.85),
            CGPoint(x: 80, y: size.height * 0.25),
            CGPoint(x: size.width - 40, y: size.height * 0.78),
            CGPoint(x: size.width - 70, y: size.height * 0.32),
            CGPoint(x: 50, y: size.height * 0.55),
            CGPoint(x: size.width - 50, y: size.height * 0.55),
            CGPoint(x: 20, y: size.height * 0.40),
            CGPoint(x: size.width - 25, y: size.height * 0.45),
            CGPoint(x: size.width/2, y: size.height * 0.14),
        ]
        for (i, type) in decoTypes.enumerated() {
            let tile = TileNode(tileType: type)
            tile.physicsBody = nil
            tile.position = positions[i % positions.count]
            tile.zRotation = CGFloat.random(in: -0.4...0.4)
            tile.alpha = 0.35
            tile.zPosition = 1
            tile.name = "decoTile_\(i)"
            addChild(tile)
        }
    }

    private func animateDecoTiles() {
        enumerateChildNodes(withName: "decoTile_*") { node, _ in
            let floatAction = SKAction.repeatForever(SKAction.sequence([
                SKAction.moveBy(x: 0, y: CGFloat.random(in: 3...8), duration: Double.random(in: 1.5...2.5)),
                SKAction.moveBy(x: 0, y: -CGFloat.random(in: 3...8), duration: Double.random(in: 1.5...2.5))
            ]))
            node.run(floatAction)
        }
    }

    // MARK: - Input
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let loc = touch.location(in: self)
        let nodes = self.nodes(at: loc)
        for node in nodes {
            let name = node.name ?? node.parent?.name ?? ""
            switch name {
            case "btnPlay":
                buttonPressed(node: node.parent ?? node)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
                    self?.goToWorldSelect()
                }
            case "btnDaily":
                buttonPressed(node: node.parent ?? node)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
                    self?.goToDailyChallenge()
                }
            case "btnSettings":
                buttonPressed(node: node.parent ?? node)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
                    self?.goToSettings()
                }
            default: break
            }
        }
    }

    private func buttonPressed(node: SKNode) {
        node.run(SKAction.sequence([
            SKAction.scale(to: 0.94, duration: 0.08),
            SKAction.scale(to: 1.0, duration: 0.08)
        ]))
        HapticManager.shared.tileSelected()
    }

    private func goToWorldSelect() {
        let next = WorldSelectScene(size: size)
        next.scaleMode = .aspectFill
        view?.presentScene(next, transition: SKTransition.push(with: .left, duration: 0.3))
    }

    private func goToDailyChallenge() {
        let level = DailyChallenge.shared.todayLevel
        let gameVC = GameViewController()
        gameVC.pendingLevelData = level
        gameVC.modalPresentationStyle = .fullScreen
        if let vc = view?.window?.rootViewController {
            vc.present(gameVC, animated: true)
        }
    }

    private func goToSettings() {
        let settingsScene = SettingsScene(size: size)
        settingsScene.scaleMode = .aspectFill
        view?.presentScene(settingsScene, transition: SKTransition.push(with: .left, duration: 0.3))
    }
}
