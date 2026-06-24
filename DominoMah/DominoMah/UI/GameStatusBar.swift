import SpriteKit

class GameStatusBar: SKNode {

    private let bgNode: SKShapeNode
    private let movesLabel: SKLabelNode
    private let chainLabel: SKLabelNode
    private let residualLabel: SKLabelNode
    private let levelLabel: SKLabelNode
    private let backButton: SKNode

    init(width: CGFloat, levelData: LevelData) {
        let h: CGFloat = 56
        bgNode = SKShapeNode(rect: CGRect(x: 0, y: 0, width: width, height: h))
        bgNode.fillColor = UIColor(red:0.17, green:0.17, blue:0.17, alpha:0.88)
        bgNode.strokeColor = .clear

        levelLabel = SKLabelNode(text: "W\(levelData.worldID)-\(levelData.levelInWorld)")
        levelLabel.fontName = "AvenirNext-Bold"
        levelLabel.fontSize = 16
        levelLabel.fontColor = UIColor(red:0.83, green:0.65, blue:0.29, alpha:1)
        levelLabel.position = CGPoint(x: width/2, y: 18)
        levelLabel.horizontalAlignmentMode = .center

        movesLabel = SKLabelNode(text: "Pushes: 0")
        movesLabel.fontName = "AvenirNext-Medium"
        movesLabel.fontSize = 13
        movesLabel.fontColor = .white
        movesLabel.position = CGPoint(x: 20, y: 18)
        movesLabel.horizontalAlignmentMode = .left

        chainLabel = SKLabelNode(text: "Chain: 0")
        chainLabel.fontName = "AvenirNext-Medium"
        chainLabel.fontSize = 13
        chainLabel.fontColor = UIColor(red:0.95, green:0.75, blue:0.2, alpha:1)
        chainLabel.position = CGPoint(x: width - 20, y: 18)
        chainLabel.horizontalAlignmentMode = .right

        residualLabel = SKLabelNode(text: "")
        residualLabel.fontName = "AvenirNext-Medium"
        residualLabel.fontSize = 11
        residualLabel.fontColor = UIColor(red:0.76, green:0.15, blue:0.15, alpha:1)
        residualLabel.position = CGPoint(x: width/2, y: 4)
        residualLabel.horizontalAlignmentMode = .center

        backButton = SKNode()
        let backBg = SKShapeNode(rectOf: CGSize(width: 28, height: 28), cornerRadius: 6)
        backBg.fillColor = UIColor.white.withAlphaComponent(0.15)
        backBg.strokeColor = .clear
        let backArrow = SKLabelNode(text: "←")
        backArrow.fontName = "AvenirNext-Bold"
        backArrow.fontSize = 16
        backArrow.fontColor = .white
        backArrow.verticalAlignmentMode = .center
        backArrow.horizontalAlignmentMode = .center
        backBg.addChild(backArrow)
        backButton.addChild(backBg)
        backButton.position = CGPoint(x: width - 24, y: 44)
        backButton.name = "backButton"

        super.init()
        addChild(bgNode)
        bgNode.addChild(levelLabel)
        bgNode.addChild(movesLabel)
        bgNode.addChild(chainLabel)
        bgNode.addChild(residualLabel)
        addChild(backButton)
    }

    required init?(coder aDecoder: NSCoder) { fatalError() }

    func updateMoves(_ count: Int) {
        movesLabel.text = "Pushes: \(count)"
    }

    func updateChain(_ count: Int) {
        chainLabel.text = "Chain: \(count)"
        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.2, duration: 0.1),
            SKAction.scale(to: 1.0, duration: 0.1)
        ])
        chainLabel.run(pulse)
    }

    func showResidual(count: Int) {
        residualLabel.text = count > 0 ? "\(count) tiles remaining" : ""
    }
}
