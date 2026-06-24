import SpriteKit
import UIKit

class TileNode: SKNode {

    let tileType: TileType
    var isFaceDown: Bool
    var isFalling: Bool = false
    var hasFallen: Bool = false
    var hasExploded: Bool = false
    var isSelected: Bool = false
    var chainHighlightTimer: TimeInterval = 0

    private let body: SKShapeNode
    private let faceLayer: SKShapeNode
    private let shadowNode: SKShapeNode

    static let tileWidth = PhysicsConfig.tileWidth
    static let tileHeight = PhysicsConfig.tileHeight

    weak var gameScene: SKScene?

    init(tileType: TileType, isFaceDown: Bool = false) {
        self.tileType = tileType
        self.isFaceDown = isFaceDown

        let w = TileNode.tileWidth
        let h = TileNode.tileHeight

        // Shadow
        let shadowRect = CGRect(x: -w/2 + 2, y: -h/2 - 2, width: w, height: h)
        shadowNode = SKShapeNode(rect: shadowRect, cornerRadius: 3)
        shadowNode.fillColor = UIColor.black.withAlphaComponent(0.2)
        shadowNode.strokeColor = .clear
        shadowNode.zPosition = -1

        // Main tile body
        let bodyRect = CGRect(x: -w/2, y: -h/2, width: w, height: h)
        body = SKShapeNode(rect: bodyRect, cornerRadius: 3)
        body.lineWidth = 1.5

        // Face layer (slightly smaller inset)
        let faceInset: CGFloat = 2
        let faceRect = CGRect(x: -w/2 + faceInset, y: -h/2 + faceInset,
                              width: w - faceInset*2, height: h - faceInset*2)
        faceLayer = SKShapeNode(rect: faceRect, cornerRadius: 2)
        faceLayer.lineWidth = 0

        super.init()

        addChild(shadowNode)
        addChild(body)
        body.addChild(faceLayer)

        applyStyle()
        drawFace()
        setupPhysics()
    }

    required init?(coder aDecoder: NSCoder) { fatalError() }

    private func applyStyle() {
        switch tileType.category {
        case .number:
            body.fillColor = UIColor(red: 0.96, green: 0.94, blue: 0.90, alpha: 1)
            body.strokeColor = UIColor(red: 0.7, green: 0.65, blue: 0.58, alpha: 1)
            faceLayer.fillColor = UIColor(red: 0.98, green: 0.97, blue: 0.95, alpha: 1)
        case .honor:
            body.fillColor = UIColor(red: 0.15, green: 0.35, blue: 0.15, alpha: 1)
            body.strokeColor = UIColor(red: 0.83, green: 0.65, blue: 0.29, alpha: 1)
            body.lineWidth = 2
            faceLayer.fillColor = UIColor(red: 0.1, green: 0.28, blue: 0.1, alpha: 1)
        case .flower:
            body.fillColor = UIColor(red: 0.85, green: 0.35, blue: 0.55, alpha: 1)
            body.strokeColor = UIColor(red: 0.83, green: 0.65, blue: 0.29, alpha: 1)
            body.lineWidth = 2
            faceLayer.fillColor = UIColor(red: 0.75, green: 0.25, blue: 0.45, alpha: 0.8)
        }
    }

    private func drawFace() {
        faceLayer.removeAllChildren()
        guard !isFaceDown else {
            drawBackFace()
            return
        }

        let w = TileNode.tileWidth
        let h = TileNode.tileHeight

        switch tileType.category {
        case .number:
            drawNumberFace(width: w, height: h)
        case .honor:
            drawHonorFace(width: w, height: h)
        case .flower:
            drawFlowerFace(width: w, height: h)
        }
    }

    private func drawBackFace() {
        let pattern = SKShapeNode(rect: CGRect(x: -12, y: -18, width: 24, height: 36), cornerRadius: 2)
        pattern.fillColor = UIColor(red: 0.3, green: 0.3, blue: 0.5, alpha: 1)
        pattern.strokeColor = UIColor(red: 0.5, green: 0.5, blue: 0.7, alpha: 1)
        faceLayer.addChild(pattern)
    }

    private func drawNumberFace(width: CGFloat, height: CGFloat) {
        let topLabel = makeLabel(text: tileType.chineseChar, fontSize: 10)
        topLabel.position = CGPoint(x: 0, y: height/2 - 8)
        faceLayer.addChild(topLabel)

        let centerContent = makeDotPattern(suit: tileType.suit, value: tileType.value)
        faceLayer.addChild(centerContent)

        let bottomLabel = makeLabel(text: tileType.chineseChar, fontSize: 8)
        bottomLabel.position = CGPoint(x: 0, y: -height/2 + 6)
        bottomLabel.zRotation = .pi
        faceLayer.addChild(bottomLabel)
    }

    private func drawHonorFace(width: CGFloat, height: CGFloat) {
        let mainChar: String
        let subChar: String
        switch (tileType.suit, tileType.value) {
        case (.wind, 1): mainChar = "東"; subChar = "風"
        case (.wind, 2): mainChar = "南"; subChar = "風"
        case (.wind, 3): mainChar = "西"; subChar = "風"
        case (.wind, 4): mainChar = "北"; subChar = "風"
        case (.dragon, 1): mainChar = "中"; subChar = "◉"
        case (.dragon, 2): mainChar = "發"; subChar = "◎"
        case (.dragon, 3): mainChar = "白"; subChar = "□"
        default: mainChar = "?"; subChar = ""
        }

        let bigLabel = makeLabel(text: mainChar, fontSize: 18, color: UIColor(red: 0.83, green: 0.65, blue: 0.29, alpha: 1))
        bigLabel.position = CGPoint(x: 0, y: 4)
        faceLayer.addChild(bigLabel)

        let smallLabel = makeLabel(text: subChar, fontSize: 9, color: UIColor(red: 0.83, green: 0.65, blue: 0.29, alpha: 0.7))
        smallLabel.position = CGPoint(x: 0, y: -12)
        faceLayer.addChild(smallLabel)
    }

    private func drawFlowerFace(width: CGFloat, height: CGFloat) {
        let flowerChar: String
        let seasonChar: String
        switch tileType.suit {
        case .flower:
            seasonChar = tileType.chineseChar
            switch tileType.value {
            case 1: flowerChar = "✿"
            case 2: flowerChar = "❀"
            case 3: flowerChar = "♧"
            case 4: flowerChar = "❁"
            default: flowerChar = "✿"
            }
        case .season:
            seasonChar = tileType.chineseChar
            switch tileType.value {
            case 1: flowerChar = "🌱"
            case 2: flowerChar = "☀"
            case 3: flowerChar = "🍂"
            case 4: flowerChar = "❄"
            default: flowerChar = "✿"
            }
        default:
            flowerChar = "✿"
            seasonChar = ""
        }

        let bigLabel = makeLabel(text: flowerChar, fontSize: 16, color: .white)
        bigLabel.position = CGPoint(x: 0, y: 4)
        faceLayer.addChild(bigLabel)

        let nameLabel = makeLabel(text: seasonChar, fontSize: 9, color: UIColor.white.withAlphaComponent(0.9))
        nameLabel.position = CGPoint(x: 0, y: -12)
        faceLayer.addChild(nameLabel)
    }

    private func makeDotPattern(suit: TileSuit, value: Int) -> SKNode {
        let container = SKNode()
        let dotColor: UIColor
        switch suit {
        case .man: dotColor = UIColor(red: 0.76, green: 0.15, blue: 0.15, alpha: 1)
        case .pin: dotColor = UIColor(red: 0.1, green: 0.35, blue: 0.7, alpha: 1)
        case .sou: dotColor = UIColor(red: 0.1, green: 0.55, blue: 0.2, alpha: 1)
        default: dotColor = UIColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1)
        }

        let positions = dotPositions(for: value)
        let dotR: CGFloat = 3.5
        for pos in positions {
            let dot = SKShapeNode(circleOfRadius: dotR)
            dot.fillColor = dotColor
            dot.strokeColor = .clear
            dot.position = CGPoint(x: pos.x * 8, y: pos.y * 8)
            container.addChild(dot)
        }
        return container
    }

    private func dotPositions(for value: Int) -> [CGPoint] {
        switch value {
        case 1: return [CGPoint(x: 0, y: 0)]
        case 2: return [CGPoint(x: 0, y: 1), CGPoint(x: 0, y: -1)]
        case 3: return [CGPoint(x: 0, y: 1), CGPoint(x: 0, y: 0), CGPoint(x: 0, y: -1)]
        case 4: return [CGPoint(x: -1, y: 1), CGPoint(x: 1, y: 1), CGPoint(x: -1, y: -1), CGPoint(x: 1, y: -1)]
        case 5: return [CGPoint(x: -1, y: 1), CGPoint(x: 1, y: 1), CGPoint(x: 0, y: 0), CGPoint(x: -1, y: -1), CGPoint(x: 1, y: -1)]
        case 6: return [CGPoint(x: -1, y: 1), CGPoint(x: 1, y: 1), CGPoint(x: -1, y: 0), CGPoint(x: 1, y: 0), CGPoint(x: -1, y: -1), CGPoint(x: 1, y: -1)]
        case 7: return [CGPoint(x: -1, y: 1), CGPoint(x: 1, y: 1), CGPoint(x: 0, y: 0.5), CGPoint(x: -1, y: 0), CGPoint(x: 1, y: 0), CGPoint(x: -1, y: -1), CGPoint(x: 1, y: -1)]
        case 8: return [CGPoint(x: -1, y: 1.2), CGPoint(x: 0, y: 1.2), CGPoint(x: 1, y: 1.2), CGPoint(x: -1, y: 0), CGPoint(x: 1, y: 0), CGPoint(x: -1, y: -1.2), CGPoint(x: 0, y: -1.2), CGPoint(x: 1, y: -1.2)]
        case 9: return [CGPoint(x: -1, y: 1.2), CGPoint(x: 0, y: 1.2), CGPoint(x: 1, y: 1.2), CGPoint(x: -1, y: 0), CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 0), CGPoint(x: -1, y: -1.2), CGPoint(x: 0, y: -1.2), CGPoint(x: 1, y: -1.2)]
        default: return []
        }
    }

    private func makeLabel(text: String, fontSize: CGFloat, color: UIColor = UIColor(red: 0.17, green: 0.17, blue: 0.17, alpha: 1)) -> SKLabelNode {
        let label = SKLabelNode(text: text)
        label.fontName = "HiraMinProN-W6"
        label.fontSize = fontSize
        label.fontColor = color
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        return label
    }

    private func setupPhysics() {
        let w = TileNode.tileWidth
        let h = TileNode.tileHeight
        let physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: w, height: h))
        physicsBody.mass = tileType.mass
        physicsBody.friction = tileType.friction
        physicsBody.restitution = tileType.restitution
        physicsBody.affectedByGravity = true
        physicsBody.allowsRotation = true
        physicsBody.isDynamic = true
        physicsBody.linearDamping = 0.5
        physicsBody.angularDamping = 0.8
        physicsBody.categoryBitMask = PhysicsCategory.tile
        physicsBody.collisionBitMask = PhysicsCategory.tile | PhysicsCategory.floor
        physicsBody.contactTestBitMask = PhysicsCategory.tile
        self.physicsBody = physicsBody
    }

    func pushTile(direction: CGFloat) {
        guard !isFalling, !hasFallen else { return }
        isFalling = true
        let force: CGFloat = 180 * direction
        physicsBody?.applyImpulse(CGVector(dx: force, dy: 0))
        physicsBody?.applyAngularImpulse(direction * 0.4)
    }

    func setSelected(_ selected: Bool) {
        isSelected = selected
        let targetScale: CGFloat = selected ? 1.06 : 1.0
        let targetGlow = selected ? UIColor(red: 0.95, green: 0.75, blue: 0.2, alpha: 1) : body.strokeColor
        run(SKAction.scale(to: targetScale, duration: 0.12))
        body.strokeColor = targetGlow
    }

    func highlightChain() {
        let highlight = SKAction.sequence([
            SKAction.run { [weak self] in
                self?.body.strokeColor = UIColor(red: 0.95, green: 0.75, blue: 0.2, alpha: 1)
                self?.body.lineWidth = 2.5
            },
            SKAction.wait(forDuration: 0.35),
            SKAction.run { [weak self] in
                self?.applyStyle()
            }
        ])
        run(highlight, withKey: "chainHighlight")
    }

    func revealFace() {
        guard isFaceDown else { return }
        isFaceDown = false
        let flip = SKAction.sequence([
            SKAction.scaleX(to: 0, duration: 0.15),
            SKAction.run { [weak self] in self?.drawFace() },
            SKAction.scaleX(to: 1, duration: 0.15)
        ])
        run(flip)
    }

    func update(deltaTime: TimeInterval) {
        guard let pb = physicsBody else { return }
        if !hasFallen && isFalling {
            let angle = abs(zRotation)
            if angle > PhysicsConfig.fallenAngleThreshold {
                hasFallen = true
                isFalling = false
            }
        }
        if !isFalling && !hasFallen {
            let speed = hypot(pb.velocity.dx, pb.velocity.dy)
            if speed > PhysicsConfig.fallingVelocityThreshold {
                isFalling = true
            }
        }
    }
}
