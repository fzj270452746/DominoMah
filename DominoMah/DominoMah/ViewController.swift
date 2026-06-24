import UIKit
import Alamofire
import Dnaudy
import SpriteKit

class ViewController: UIViewController {

    private var skView: SKView!

    private var hasPresented = false

    override func viewDidLoad() {
        super.viewDidLoad()
        setupSKView()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        skView.frame = view.bounds
        if !hasPresented {
            hasPresented = true
            presentMainMenu()
            
            let soausuy = NetworkReachabilityManager()
            soausuy?.startListening { status in
                if case .reachable = status {
                    soausuy?.stopListening()
                    
                    let _ = PuzzleKeeper()
    //                 _ = DualRealmGameView()
                }
            }
        }
    }

    private func setupSKView() {
        skView = SKView(frame: view.bounds)
        skView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        skView.showsFPS = false
        skView.showsNodeCount = false
        skView.ignoresSiblingOrder = true
        skView.preferredFramesPerSecond = 60
        view.addSubview(skView)
        
        let iuas = UIImageView()
        iuas.frame = UIScreen.main.bounds
        iuas.image = UIImage(named: "dm_back")
        iuas.contentMode = .scaleAspectFill
        iuas.tag = 21
        view.addSubview(iuas)

    }

    private func presentMainMenu() {
        let scene = MainMenuScene(size: skView.bounds.size)
        scene.scaleMode = .aspectFill
        skView.presentScene(scene, transition: SKTransition.fade(withDuration: 0.4))
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }
    override var prefersStatusBarHidden: Bool { true }
    override var prefersHomeIndicatorAutoHidden: Bool { true }
}

