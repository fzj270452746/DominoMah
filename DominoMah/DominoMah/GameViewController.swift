import UIKit
import SceneKit
import SpriteKit

class GameViewController: UIViewController, DominoGame3DDelegate {

    var pendingLevelData: LevelData?
    var returnToScene: SKScene?

    private var scnView: SCNView!
    private var game: DominoGame3DController?
    private var currentLevelID: Int = 1

    // Status overlay
    private var statusBar: UIView!
    private var levelLabel: UILabel!
    private var movesLabel: UILabel!
    private var chainLabel: UILabel!
    private var remainingLabel: UILabel!
    private var timerLabel: UILabel!

    private var resultView: SKView?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.93, green: 0.90, blue: 0.83, alpha: 1)
        setupSCNView()
        setupStatusBar()
        setupToolbar()
        if let level = pendingLevelData {
            loadLevel(level)
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // The SCNView only has its real bounds after layout; reframe so the camera
        // fits the board to the actual portrait aspect ratio (no overflow).
        game?.reframe()
    }

    private func setupSCNView() {
        scnView = SCNView(frame: view.bounds)
        scnView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        scnView.allowsCameraControl = false
        view.addSubview(scnView)
    }

    // MARK: - Status bar (top overlay)

    private func setupStatusBar() {
        let bar = UIView()
        bar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bar)
        statusBar = bar

        NSLayoutConstraint.activate([
            bar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bar.topAnchor.constraint(equalTo: view.topAnchor),
            bar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 52)
        ])

        // Back button
        let backBtn = UIButton(type: .system)
        backBtn.setTitle("‹ Menu", for: .normal)
        backBtn.titleLabel?.font = UIFont(name: "AvenirNext-Bold", size: 16) ?? .boldSystemFont(ofSize: 16)
        backBtn.setTitleColor(UIColor(red: 0.96, green: 0.92, blue: 0.84, alpha: 1), for: .normal)
        backBtn.translatesAutoresizingMaskIntoConstraints = false
        backBtn.addTarget(self, action: #selector(menuTapped), for: .touchUpInside)
        bar.addSubview(backBtn)

        levelLabel = makeLabel(size: 17, weight: true, color: UIColor(red: 0.85, green: 0.67, blue: 0.31, alpha: 1))
        movesLabel = makeLabel(size: 13, weight: false, color: .white)
        chainLabel = makeLabel(size: 13, weight: false, color: UIColor(red: 0.96, green: 0.78, blue: 0.25, alpha: 1))
        remainingLabel = makeLabel(size: 13, weight: false, color: .white)
        timerLabel = makeLabel(size: 15, weight: true, color: UIColor(red: 0.90, green: 0.30, blue: 0.30, alpha: 1))
        timerLabel.isHidden = true

        [levelLabel, movesLabel, chainLabel, remainingLabel, timerLabel].forEach { bar.addSubview($0) }

        // Two tiers: top line = Menu button + level title; bottom line = stats.
        // Keeping ~22pt of vertical separation so the button and the Pushes label
        // never crowd each other.
        NSLayoutConstraint.activate([
            backBtn.leadingAnchor.constraint(equalTo: bar.leadingAnchor, constant: 12),
            backBtn.bottomAnchor.constraint(equalTo: bar.bottomAnchor, constant: -28),

            levelLabel.centerXAnchor.constraint(equalTo: bar.centerXAnchor),
            levelLabel.centerYAnchor.constraint(equalTo: backBtn.centerYAnchor),

            timerLabel.trailingAnchor.constraint(equalTo: bar.trailingAnchor, constant: -12),
            timerLabel.centerYAnchor.constraint(equalTo: backBtn.centerYAnchor),

            movesLabel.leadingAnchor.constraint(equalTo: bar.leadingAnchor, constant: 12),
            movesLabel.bottomAnchor.constraint(equalTo: bar.bottomAnchor, constant: -6),

            remainingLabel.centerXAnchor.constraint(equalTo: bar.centerXAnchor),
            remainingLabel.bottomAnchor.constraint(equalTo: bar.bottomAnchor, constant: -6),

            chainLabel.trailingAnchor.constraint(equalTo: bar.trailingAnchor, constant: -12),
            chainLabel.bottomAnchor.constraint(equalTo: bar.bottomAnchor, constant: -6)
        ])
    }

    private func makeLabel(size: CGFloat, weight: Bool, color: UIColor) -> UILabel {
        let l = UILabel()
        l.font = UIFont(name: weight ? "AvenirNext-Bold" : "AvenirNext-Medium", size: size)
            ?? .systemFont(ofSize: size)
        l.textColor = color
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }

    // MARK: - Toolbar (bottom overlay)

    private func setupToolbar() {
        let toolbar = UIView()
        toolbar.tag = 99
        toolbar.backgroundColor = UIColor(red: 0.16, green: 0.16, blue: 0.16, alpha: 0.92)
        toolbar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(toolbar)
        NSLayoutConstraint.activate([
            toolbar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            toolbar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            toolbar.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            toolbar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -52)
        ])

        let stack = UIStackView()
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        toolbar.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: toolbar.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: toolbar.trailingAnchor, constant: -16),
            stack.topAnchor.constraint(equalTo: toolbar.topAnchor),
            stack.heightAnchor.constraint(equalToConstant: 52)
        ])
        stack.addArrangedSubview(makeToolbarButton(title: "Reset", action: #selector(resetTapped)))
        stack.addArrangedSubview(makeToolbarButton(title: "Hint", action: #selector(hintTapped)))
        stack.addArrangedSubview(makeToolbarButton(title: "Menu", action: #selector(menuTapped)))
    }

    private func makeToolbarButton(title: String, action: Selector) -> UIButton {
        let btn = UIButton(type: .system)
        btn.setTitle(title, for: .normal)
        btn.titleLabel?.font = UIFont(name: "AvenirNext-Bold", size: 15) ?? .boldSystemFont(ofSize: 15)
        btn.setTitleColor(UIColor(red: 0.96, green: 0.92, blue: 0.84, alpha: 1), for: .normal)
        btn.addTarget(self, action: action, for: .touchUpInside)
        return btn
    }

    // MARK: - Level loading

    private func loadLevel(_ levelData: LevelData) {
        currentLevelID = levelData.levelID
        dismissResult()
        let progress = GameProgress.load()
        let controller = DominoGame3DController(view: scnView, levelData: levelData, progress: progress)
        controller.delegate = self
        game = controller

        levelLabel.text = "World \(levelData.worldID) · Level \(levelData.levelInWorld)"
        movesLabel.text = "Pushes: 0"
        chainLabel.text = "Chain: 0"
        remainingLabel.text = "Left: \(levelData.totalTiles)"
        view.bringSubviewToFront(statusBar)
        if let toolbar = view.viewWithTag(99) { view.bringSubviewToFront(toolbar) }
    }

    // MARK: - Toolbar actions

    @objc private func resetTapped() {
        HapticManager.shared.tileSelected()
        game?.resetLevel()
    }

    @objc private func hintTapped() {
        HapticManager.shared.tileSelected()
        game?.showHint()
    }

    @objc private func menuTapped() {
        dismiss(animated: true)
    }

    // MARK: - DominoGame3DDelegate

    func dominoGameDidUpdateStatus(moves: Int, chain: Int, remaining: Int) {
        movesLabel.text = "Pushes: \(moves)"
        chainLabel.text = "Chain: \(chain)"
        remainingLabel.text = "Left: \(remaining)"
    }

    func dominoGameDidFinish(moves: Int, chainCount: Int, explosionCount: Int, allFallen: Bool, residual: Int) {
        guard let levelData = pendingLevelData else { return }

        if allFallen {
            var progress = GameProgress.load()
            progress.recordResult(levelID: levelData.levelID, moves: moves,
                                  chainCount: chainCount, explosionCount: explosionCount)
            progress.save()
        }

        let rv = SKView(frame: view.bounds)
        rv.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        rv.allowsTransparency = true
        rv.backgroundColor = .clear
        view.addSubview(rv)
        resultView = rv

        let resultScene = ResultScene(
            size: rv.bounds.size,
            levelData: levelData,
            moves: moves,
            chainCount: chainCount,
            explosionCount: explosionCount,
            allFallen: allFallen
        )
        resultScene.scaleMode = .resizeFill
        resultScene.onNext = { [weak self] in self?.onNextLevel() }
        resultScene.onReplay = { [weak self] in self?.onRetry() }
        resultScene.onBack = { [weak self] in self?.onBackToLevels() }
        rv.presentScene(resultScene)
    }

    private func dismissResult() {
        resultView?.removeFromSuperview()
        resultView = nil
    }

    private func onNextLevel() {
        let nextID = currentLevelID + 1
        guard nextID <= 60, let nextLevel = LevelDataProvider.level(id: nextID) else {
            dismiss(animated: true)
            return
        }
        pendingLevelData = nextLevel
        loadLevel(nextLevel)
    }

    private func onRetry() {
        if let level = pendingLevelData { loadLevel(level) }
    }

    private func onBackToLevels() {
        dismiss(animated: true)
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }
    override var prefersStatusBarHidden: Bool { true }
    override var prefersHomeIndicatorAutoHidden: Bool { true }
}
