import SpriteKit

class SettingsScene: SKScene {

    private var progress = GameProgress.load()
    private var safeTop: CGFloat = 44

    override func didMove(to view: SKView) {
        scaleMode = .aspectFill
        safeTop = view.safeAreaInsets.top
        setupBackground()
        setupHeader()
        setupOptions()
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

        let backBtn = makeTextNode(text: "← Back", name: "btnBack", fontSize: 15)
        backBtn.position = CGPoint(x: -size.width/2 + 40, y: 0)
        header.addChild(backBtn)

        let title = SKLabelNode(text: "Settings")
        title.fontName = "AvenirNext-Bold"
        title.fontSize = 22
        title.fontColor = UIColor(red:0.17, green:0.12, blue:0.08, alpha:1)
        title.horizontalAlignmentMode = .center
        header.addChild(title)

        addChild(header)
    }

    private func setupOptions() {
        let cx = size.width / 2
        var y = size.height - safeTop - 90
        let rowH: CGFloat = 64

        addToggleRow(title: "Sound Effects", enabled: progress.soundEnabled, name: "toggleSound", x: cx, y: y)
        y -= rowH
        addToggleRow(title: "Haptic Feedback", enabled: progress.hapticEnabled, name: "toggleHaptic", x: cx, y: y)
        y -= rowH
        addToggleRow(title: "Color Blind Mode", enabled: progress.colorBlindMode, name: "toggleColorBlind", x: cx, y: y)
        y -= rowH

        addSpeedRow(speed: progress.physicsSpeed, x: cx, y: y)
        y -= rowH + 12

        addSeparator(y: y)
        y -= 30

        addDangerButton(title: "Reset All Progress", name: "btnReset", x: cx, y: y)
    }

    private func addToggleRow(title: String, enabled: Bool, name: String, x: CGFloat, y: CGFloat) {
        let row = SKNode()
        row.position = CGPoint(x: x, y: y)
        row.name = "row_\(name)"

        let bg = SKShapeNode(rect: CGRect(x: -size.width/2 + 16, y: -24, width: size.width - 32, height: 48), cornerRadius: 10)
        bg.fillColor = UIColor(red:0.17, green:0.12, blue:0.08, alpha:0.07)
        bg.strokeColor = .clear
        row.addChild(bg)

        let label = SKLabelNode(text: title)
        label.fontName = "AvenirNext-Medium"
        label.fontSize = 16
        label.fontColor = UIColor(red:0.2, green:0.16, blue:0.12, alpha:1)
        label.position = CGPoint(x: -size.width/2 + 32, y: -6)
        label.horizontalAlignmentMode = .left
        label.verticalAlignmentMode = .center
        row.addChild(label)

        let toggle = makeToggle(enabled: enabled, name: name)
        toggle.position = CGPoint(x: size.width/2 - 56, y: 0)
        row.addChild(toggle)

        addChild(row)
    }

    private func makeToggle(enabled: Bool, name: String) -> SKNode {
        let node = SKNode()
        node.name = name

        let track = SKShapeNode(rect: CGRect(x: -22, y: -12, width: 44, height: 24), cornerRadius: 12)
        track.fillColor = enabled ? UIColor(red:0.83, green:0.65, blue:0.29, alpha:1) : UIColor.gray.withAlphaComponent(0.4)
        track.strokeColor = .clear
        track.name = "track_\(name)"
        node.addChild(track)

        let knob = SKShapeNode(circleOfRadius: 10)
        knob.fillColor = .white
        knob.strokeColor = .clear
        knob.position = CGPoint(x: enabled ? 11 : -11, y: 0)
        knob.name = "knob_\(name)"
        node.addChild(knob)

        return node
    }

    private func addSpeedRow(speed: Float, x: CGFloat, y: CGFloat) {
        let row = SKNode()
        row.position = CGPoint(x: x, y: y)

        let bg = SKShapeNode(rect: CGRect(x: -size.width/2 + 16, y: -24, width: size.width - 32, height: 48), cornerRadius: 10)
        bg.fillColor = UIColor(red:0.17, green:0.12, blue:0.08, alpha:0.07)
        bg.strokeColor = .clear
        row.addChild(bg)

        let label = SKLabelNode(text: "Physics Speed")
        label.fontName = "AvenirNext-Medium"
        label.fontSize = 16
        label.fontColor = UIColor(red:0.2, green:0.16, blue:0.12, alpha:1)
        label.position = CGPoint(x: -size.width/2 + 32, y: -6)
        label.horizontalAlignmentMode = .left
        label.verticalAlignmentMode = .center
        row.addChild(label)

        let speeds: [(Float, String)] = [(0.5, "0.5x"), (1.0, "1x"), (1.5, "1.5x")]
        for (i, (spd, title)) in speeds.enumerated() {
            let selected = abs(spd - speed) < 0.01
            let btn = SKShapeNode(rect: CGRect(x: -20, y: -14, width: 40, height: 28), cornerRadius: 7)
            btn.fillColor = selected ? UIColor(red:0.83, green:0.65, blue:0.29, alpha:1) : UIColor.white.withAlphaComponent(0.2)
            btn.strokeColor = selected ? UIColor(red:0.95, green:0.80, blue:0.40, alpha:1) : UIColor.clear
            btn.lineWidth = 1
            btn.position = CGPoint(x: size.width/2 - 136 + CGFloat(i) * 44, y: 0)
            btn.name = "speed_\(spd)"
            let lbl = SKLabelNode(text: title)
            lbl.fontName = "AvenirNext-Bold"
            lbl.fontSize = 12
            lbl.fontColor = selected ? UIColor(red:0.12, green:0.09, blue:0.06, alpha:1) : UIColor(red:0.3, green:0.25, blue:0.2, alpha:1)
            lbl.horizontalAlignmentMode = .center
            lbl.verticalAlignmentMode = .center
            btn.addChild(lbl)
            row.addChild(btn)
        }

        addChild(row)
    }

    private func addSeparator(y: CGFloat) {
        let line = SKShapeNode(rect: CGRect(x: 16, y: 0, width: size.width - 32, height: 1))
        line.fillColor = UIColor(red:0.17, green:0.12, blue:0.08, alpha:0.15)
        line.strokeColor = .clear
        line.position = CGPoint(x: 0, y: y)
        addChild(line)
    }

    private func addDangerButton(title: String, name: String, x: CGFloat, y: CGFloat) {
        let btn = SKNode()
        btn.position = CGPoint(x: x, y: y)
        btn.name = name

        let bg = SKShapeNode(rect: CGRect(x: -(size.width/2 - 30), y: -22, width: size.width - 60, height: 44), cornerRadius: 10)
        bg.fillColor = UIColor(red:0.6, green:0.15, blue:0.15, alpha:0.15)
        bg.strokeColor = UIColor(red:0.76, green:0.15, blue:0.15, alpha:0.5)
        bg.lineWidth = 1
        btn.addChild(bg)

        let label = SKLabelNode(text: title)
        label.fontName = "AvenirNext-Bold"
        label.fontSize = 15
        label.fontColor = UIColor(red:0.76, green:0.15, blue:0.15, alpha:1)
        label.horizontalAlignmentMode = .center
        label.verticalAlignmentMode = .center
        btn.addChild(label)

        addChild(btn)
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
            if name == "confirmCancel" { childNode(withName: "confirmOverlay")?.removeFromParent(); return }
            if name == "confirmReset" { doReset(); return }
            switch name {
            case "btnBack":
                view?.presentScene(MainMenuScene(size: size), transition: SKTransition.push(with: .right, duration: 0.3))
            case "toggleSound":
                progress.soundEnabled.toggle()
                SoundManager.shared.isEnabled = progress.soundEnabled
                progress.save()
                refresh()
            case "toggleHaptic":
                progress.hapticEnabled.toggle()
                HapticManager.shared.isEnabled = progress.hapticEnabled
                progress.save()
                refresh()
            case "toggleColorBlind":
                progress.colorBlindMode.toggle()
                progress.save()
                refresh()
            case let n where n.hasPrefix("speed_"):
                if let spd = Float(n.dropFirst(6)) {
                    progress.physicsSpeed = spd
                    progress.save()
                    refresh()
                }
            case "btnReset":
                showResetConfirmation()
            default: break
            }
        }
    }

    private func refresh() {
        removeAllChildren()
        setupBackground()
        setupHeader()
        setupOptions()
    }

    private func showResetConfirmation() {
        let confirm = SKNode()
        confirm.zPosition = 200
        confirm.name = "confirmOverlay"

        let dim = SKSpriteNode(color: UIColor.black.withAlphaComponent(0.7), size: size)
        dim.position = CGPoint(x: size.width/2, y: size.height/2)
        confirm.addChild(dim)

        let panel = SKShapeNode(rect: CGRect(x: -140, y: -80, width: 280, height: 160), cornerRadius: 14)
        panel.fillColor = UIColor(red:0.14, green:0.11, blue:0.09, alpha:0.98)
        panel.strokeColor = UIColor(red:0.76, green:0.15, blue:0.15, alpha:0.8)
        panel.lineWidth = 1.5
        panel.position = CGPoint(x: size.width/2, y: size.height/2)

        let warningLabel = SKLabelNode(text: "Reset all progress?")
        warningLabel.fontName = "AvenirNext-Bold"
        warningLabel.fontSize = 17
        warningLabel.fontColor = .white
        warningLabel.position = CGPoint(x: 0, y: 30)
        warningLabel.horizontalAlignmentMode = .center
        panel.addChild(warningLabel)

        let subLabel = SKLabelNode(text: "This cannot be undone.")
        subLabel.fontName = "AvenirNext-Medium"
        subLabel.fontSize = 12
        subLabel.fontColor = UIColor.white.withAlphaComponent(0.5)
        subLabel.position = CGPoint(x: 0, y: 8)
        subLabel.horizontalAlignmentMode = .center
        panel.addChild(subLabel)

        let cancelBtn = SKShapeNode(rect: CGRect(x: -60, y: -55, width: 120, height: 36), cornerRadius: 8)
        cancelBtn.fillColor = UIColor.white.withAlphaComponent(0.12)
        cancelBtn.strokeColor = .clear
        cancelBtn.name = "confirmCancel"
        let cancelLabel = SKLabelNode(text: "Cancel")
        cancelLabel.fontName = "AvenirNext-Bold"
        cancelLabel.fontSize = 14
        cancelLabel.fontColor = .white
        cancelLabel.position = CGPoint(x: 0, y: 0)
        cancelLabel.horizontalAlignmentMode = .center
        cancelLabel.verticalAlignmentMode = .center
        cancelBtn.addChild(cancelLabel)
        panel.addChild(cancelBtn)

        let confirmBtn = SKShapeNode(rect: CGRect(x: -60, y: -55, width: 120, height: 36), cornerRadius: 8)
        confirmBtn.fillColor = UIColor(red:0.6, green:0.15, blue:0.15, alpha:0.9)
        confirmBtn.strokeColor = .clear
        confirmBtn.position = CGPoint(x: 0, y: -44)
        confirmBtn.name = "confirmReset"
        let confirmLabel = SKLabelNode(text: "Reset")
        confirmLabel.fontName = "AvenirNext-Bold"
        confirmLabel.fontSize = 14
        confirmLabel.fontColor = .white
        confirmLabel.position = CGPoint(x: 0, y: 0)
        confirmLabel.horizontalAlignmentMode = .center
        confirmLabel.verticalAlignmentMode = .center
        confirmBtn.addChild(confirmLabel)
        panel.addChild(confirmBtn)

        confirm.addChild(panel)
        addChild(confirm)


    }


    private func doReset() {
        GameProgress().save()
        progress = GameProgress.load()
        childNode(withName: "confirmOverlay")?.removeFromParent()
        refresh()
        HapticManager.shared.tilePushed()
    }


}
