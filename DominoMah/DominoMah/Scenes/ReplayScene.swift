import SpriteKit

class ReplayScene: SKScene {

    let levelData: LevelData
    let replayRecord: ReplayRecord
    var onBack: (() -> Void)?
    private var playbackIndex: Int = 0
    private var tiles: [TileNode] = []
    private var isPlaying: Bool = false
    private var playbackSpeed: TimeInterval = 1.0
    private var frameTimer: TimeInterval = 0
    private let frameInterval: TimeInterval = 1.0 / 30.0

    init(size: CGSize, levelData: LevelData, replayRecord: ReplayRecord) {
        self.levelData = levelData
        self.replayRecord = replayRecord
        super.init(size: size)
    }

    required init?(coder aDecoder: NSCoder) { fatalError() }

    override func didMove(to view: SKView) {
        scaleMode = .aspectFill
        setupBackground()
        setupFloor()
        setupTiles()
        setupHUD()
        startPlayback()
    }

    private func setupBackground() {
        let bg = SKSpriteNode(color: UIColor(red:0.96, green:0.92, blue:0.84, alpha:1), size: size)
        bg.position = CGPoint(x: size.width/2, y: size.height/2)
        bg.zPosition = -5
        addChild(bg)
    }

    private func setupFloor() {
        let floor = SKSpriteNode(color: UIColor(red:0.6, green:0.55, blue:0.45, alpha:1),
                                  size: CGSize(width: size.width * 3, height: 20))
        floor.position = CGPoint(x: size.width/2, y: 80)
        floor.zPosition = 0
        addChild(floor)
    }

    private func setupTiles() {
        tiles.removeAll()
        let centerX = size.width / 2
        let baseY: CGFloat = 120
        for placement in levelData.tilePlacements {
            let tile = TileNode(tileType: placement.tileType, isFaceDown: placement.isFaceDown)
            tile.position = CGPoint(x: centerX + placement.x, y: baseY + placement.y)
            tile.zPosition = 10
            tile.physicsBody = nil
            addChild(tile)
            tiles.append(tile)
        }
    }

    private func setupHUD() {
        let hud = SKNode()
        hud.zPosition = 100

        let bg = SKShapeNode(rectOf: CGSize(width: size.width, height: 50))
        bg.fillColor = UIColor(red:0.17, green:0.17, blue:0.17, alpha:0.88)
        bg.strokeColor = .clear
        bg.position = CGPoint(x: size.width/2, y: size.height - 25)
        hud.addChild(bg)

        let title = SKLabelNode(text: "Master Replay")
        title.fontName = "AvenirNext-Bold"
        title.fontSize = 16
        title.fontColor = UIColor(red:0.83, green:0.65, blue:0.29, alpha:1)
        title.position = CGPoint(x: size.width/2, y: size.height - 30)
        title.horizontalAlignmentMode = .center
        hud.addChild(title)

        let movesLabel = SKLabelNode(text: "Pushes: \(replayRecord.moves)")
        movesLabel.fontName = "AvenirNext-Medium"
        movesLabel.fontSize = 13
        movesLabel.fontColor = .white
        movesLabel.position = CGPoint(x: 20, y: size.height - 30)
        movesLabel.horizontalAlignmentMode = .left
        hud.addChild(movesLabel)

        let backBtn = SKNode()
        backBtn.name = "btnBack"
        let backLabel = SKLabelNode(text: "✕")
        backLabel.fontName = "AvenirNext-Bold"
        backLabel.fontSize = 18
        backLabel.fontColor = .white
        backLabel.horizontalAlignmentMode = .center
        backLabel.verticalAlignmentMode = .center
        backBtn.addChild(backLabel)
        backBtn.position = CGPoint(x: size.width - 30, y: size.height - 25)
        hud.addChild(backBtn)

        let speedBtn = SKNode()
        speedBtn.name = "btnSpeed"
        let speedLabel = SKLabelNode(text: "1x")
        speedLabel.fontName = "AvenirNext-Bold"
        speedLabel.fontSize = 14
        speedLabel.fontColor = UIColor(red:0.83, green:0.65, blue:0.29, alpha:1)
        speedLabel.horizontalAlignmentMode = .center
        speedLabel.verticalAlignmentMode = .center
        speedLabel.name = "speedLabel"
        speedBtn.addChild(speedLabel)
        speedBtn.position = CGPoint(x: size.width - 65, y: size.height - 25)
        hud.addChild(speedBtn)

        addChild(hud)
    }

    private func startPlayback() {
        playbackIndex = 0
        isPlaying = true
    }

    override func update(_ currentTime: TimeInterval) {
        guard isPlaying else { return }
        frameTimer += 1.0 / 60.0 * playbackSpeed
        while frameTimer >= frameInterval && playbackIndex < replayRecord.frames.count {
            frameTimer -= frameInterval
            applyFrame(replayRecord.frames[playbackIndex])
            playbackIndex += 1
        }
        if playbackIndex >= replayRecord.frames.count {
            isPlaying = false
        }
    }

    private func applyFrame(_ frame: [ReplayFrame]) {
        for rf in frame {
            if rf.tileIndex < tiles.count {
                tiles[rf.tileIndex].position = CGPoint(x: rf.x, y: rf.y)
                tiles[rf.tileIndex].zRotation = rf.rotation
            }
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let loc = touch.location(in: self)
        for node in nodes(at: loc) {
            let name = node.name ?? node.parent?.name ?? ""
            if name == "btnBack" { onBack?(); return }
            if name == "btnSpeed" {
                cycleSpeed()
                return
            }
        }
    }

    private func cycleSpeed() {
        switch playbackSpeed {
        case 0.5: playbackSpeed = 1.0
        case 1.0: playbackSpeed = 2.0
        default: playbackSpeed = 0.5
        }
        let label = childNode(withName: "//speedLabel") as? SKLabelNode
        label?.text = playbackSpeed == 0.5 ? "0.5x" : playbackSpeed == 1.0 ? "1x" : "2x"
    }
}
