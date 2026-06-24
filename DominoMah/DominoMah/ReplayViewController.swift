import UIKit
import SpriteKit

class ReplayViewController: UIViewController {

    var levelData: LevelData!
    var replayRecord: ReplayRecord!
    private var skView: SKView!

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red:0.96, green:0.92, blue:0.84, alpha:1)
        skView = SKView(frame: view.bounds)
        skView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        skView.ignoresSiblingOrder = true
        view.addSubview(skView)

        let scene = ReplayScene(size: view.bounds.size, levelData: levelData, replayRecord: replayRecord)
        scene.scaleMode = .aspectFill
        scene.onBack = { [weak self] in self?.dismiss(animated: true) }
        skView.presentScene(scene)
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }
    override var prefersStatusBarHidden: Bool { true }
}
