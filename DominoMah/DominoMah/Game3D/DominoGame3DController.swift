import SceneKit
import UIKit
import simd

protocol DominoGame3DDelegate: AnyObject {
    func dominoGameDidFinish(moves: Int, chainCount: Int, explosionCount: Int, allFallen: Bool, residual: Int)
    func dominoGameDidUpdateStatus(moves: Int, chain: Int, remaining: Int)
}

/// Drives the SceneKit 3D domino board: layout, camera, push interaction,
/// chain-collision physics, flower explosions, win detection, replay capture.
final class DominoGame3DController: NSObject, SCNPhysicsContactDelegate, SCNSceneRendererDelegate {

    weak var delegate: DominoGame3DDelegate?

    private(set) var scnView: SCNView
    private let scene = SCNScene()
    private let levelData: LevelData
    private let physicsSpeed: Float

    private var tiles: [DominoTile3D] = []
    private var cameraNode = SCNNode()
    private var floorNode = SCNNode()

    private var selectedTile: DominoTile3D?
    private var arrowNode: SCNNode?

    private(set) var moveCount = 0
    private(set) var chainCount = 0
    private(set) var explosionCount = 0

    private var isSimulating = false
    private var simulationClock: TimeInterval = 0
    private var quietClock: TimeInterval = 0          // time since all tiles went still
    private var lastFrameTime: TimeInterval = 0
    private var finished = false

    // Replay capture (re-uses 2D ReplaySystem; we project 3D → 2D top-down)
    private var frameAccumulator: TimeInterval = 0
    private let replayFrameRate: TimeInterval = 1.0 / 30.0

    // Timed mode
    private var isTimedMode = false
    private var remainingTime: TimeInterval = 0

    init(view: SCNView, levelData: LevelData, progress: GameProgress) {
        self.scnView = view
        self.levelData = levelData
        self.physicsSpeed = progress.physicsSpeed
        super.init()
        setupScene()
        setupCameraAndLights()
        setupFloor()
        placeTiles()
        frameCamera()
        setupGestures()
        ReplaySystem.shared.startRecording()
        if levelData.isTimedLevel, let t = levelData.timeLimitSeconds {
            isTimedMode = true
            remainingTime = TimeInterval(t)
        }
    }

    // MARK: - Scene setup

    private func setupScene() {
        scnView.scene = scene
        scnView.backgroundColor = UIColor(red: 0.93, green: 0.90, blue: 0.83, alpha: 1)
        scnView.antialiasingMode = .multisampling2X
        scnView.isJitteringEnabled = true
        scnView.delegate = self
        scnView.rendersContinuously = true

        scene.physicsWorld.gravity = SCNVector3(0, Domino3DConfig.gravity, 0)
        scene.physicsWorld.contactDelegate = self
        scene.physicsWorld.speed = CGFloat(physicsSpeed)

        // Soft fog/atmosphere for depth
        scene.background.contents = UIColor(red: 0.93, green: 0.90, blue: 0.83, alpha: 1)
    }

    private func setupCameraAndLights() {
        let camera = SCNCamera()
        camera.fieldOfView = Domino3DConfig.cameraFOV
        camera.zNear = 0.1
        camera.zFar = 4000
        camera.wantsHDR = false
        cameraNode.camera = camera
        scene.rootNode.addChildNode(cameraNode)
        scnView.pointOfView = cameraNode

        // Key light (soft top light, casts shadows)
        let keyLight = SCNLight()
        keyLight.type = .directional
        keyLight.color = UIColor(white: 1.0, alpha: 1.0)
        keyLight.intensity = 900
        keyLight.castsShadow = true
        keyLight.shadowMode = .forward   // .deferred is unsupported on simulator and breaks rendering
        keyLight.shadowSampleCount = 8
        keyLight.shadowRadius = 4
        keyLight.shadowColor = UIColor(white: 0, alpha: 0.32)
        let keyNode = SCNNode()
        keyNode.light = keyLight
        keyNode.eulerAngles = SCNVector3(-Float.pi/3, Float.pi/6, 0)
        scene.rootNode.addChildNode(keyNode)

        // Ambient fill
        let ambient = SCNLight()
        ambient.type = .ambient
        ambient.color = UIColor(white: 0.62, alpha: 1)
        ambient.intensity = 700
        let ambientNode = SCNNode()
        ambientNode.light = ambient
        scene.rootNode.addChildNode(ambientNode)
    }

    private func setupFloor() {
        let floor = SCNFloor()
        floor.reflectivity = 0.04
        floor.firstMaterial?.diffuse.contents = UIColor(red: 0.80, green: 0.75, blue: 0.66, alpha: 1)
        floor.firstMaterial?.locksAmbientWithDiffuse = true
        floorNode = SCNNode(geometry: floor)
        floorNode.position = SCNVector3(0, 0, 0)

        let shape = SCNPhysicsShape(geometry: floor, options: nil)
        let body = SCNPhysicsBody(type: .static, shape: shape)
        body.friction = 0.7
        body.restitution = 0.05
        body.categoryBitMask = Domino3DCategory.floor
        body.collisionBitMask = Domino3DCategory.tile
        body.contactTestBitMask = 0
        floorNode.physicsBody = body
        scene.rootNode.addChildNode(floorNode)
    }

    // MARK: - Tile placement

    /// Convert a 2D layout point (centered around origin, +y = away) into a floor position.
    private func worldXZ(for p: TilePlacement) -> simd_float2 {
        let s = Float(Domino3DConfig.pointToUnit)
        // layout +y maps to -z so larger y sits further from the camera
        return simd_float2(Float(p.x) * s, -Float(p.y) * s)
    }

    private func placeTiles() {
        let placements = levelData.tilePlacements
        guard !placements.isEmpty else { return }

        let xz = placements.map { worldXZ(for: $0) }

        // Orient each tile so its WIDTH axis (local X) runs along the chain tangent
        // and its broad face (local ±Z) turns toward the camera/player. The tile then
        // topples sideways along local X onto its neighbour, classic face-on domino row.
        for (i, p) in placements.enumerated() {
            let tile = DominoTile3D(tileType: p.tileType, faceDown: p.isFaceDown, index: i)

            let pos = xz[i]
            let yawAngle = chainYaw(at: i, points: xz)
            tile.simdPosition = simd_float3(pos.x, Float(DominoTile3D.height) / 2.0 + 0.02, pos.y)
            tile.simdOrientation = simd_quatf(angle: yawAngle, axis: simd_float3(0, 1, 0))

            tile.restingPosition = tile.position
            tile.restingOrientation = tile.orientation
            tile.physicsBody?.isAffectedByGravity = false   // inert until first push

            scene.rootNode.addChildNode(tile)
            tiles.append(tile)
        }
    }

    /// Yaw so the tile's WIDTH (local +X) lies along the path tangent, leaving its
    /// broad face (local ±Z) turned toward the player. The tile topples sideways
    /// along that width axis to reach the next tile.
    private func chainYaw(at i: Int, points: [simd_float2]) -> Float {
        guard points.count > 1 else { return 0 }
        let prev = points[max(0, i - 1)]
        let next = points[min(points.count - 1, i + 1)]
        var dir = next - prev
        if simd_length(dir) < 0.0001 {
            // fallback to neighbour direction
            if i + 1 < points.count { dir = points[i+1] - points[i] }
            else if i > 0 { dir = points[i] - points[i-1] }
            else { dir = simd_float2(1, 0) }
        }
        // dir is in world XZ (dir.x = ΔX, dir.y = ΔZ). We want local +X along the
        // tangent: rotating by θ about +Y sends local +X to (cosθ, 0, -sinθ),
        // so θ = atan2(-ΔZ, ΔX).
        return atan2(-dir.y, dir.x)
    }

    // MARK: - Camera framing

    /// Re-run framing once the hosting view has its final bounds (called from
    /// the view controller's layout pass). At `init` time the SCNView is often
    /// not laid out yet, so the aspect ratio would be a guess.
    func reframe() { frameCamera() }

    private func frameCamera() {
        guard !tiles.isEmpty else {
            cameraNode.position = SCNVector3(0, 14, 14)
            cameraNode.eulerAngles = SCNVector3(-Float.pi/4, 0, 0)
            return
        }
        var minX = Float.greatestFiniteMagnitude, maxX = -Float.greatestFiniteMagnitude
        var minZ = Float.greatestFiniteMagnitude, maxZ = -Float.greatestFiniteMagnitude
        for t in tiles {
            minX = min(minX, t.position.x); maxX = max(maxX, t.position.x)
            minZ = min(minZ, t.position.z); maxZ = max(maxZ, t.position.z)
        }
        let centerX = (minX + maxX) / 2
        let centerZ = (minZ + maxZ) / 2

        // The layout's volume to fit: expand the tile-center box by a per-tile
        // half-extent in XZ and include the tile HEIGHT (tiles stand up), so the
        // standing board never clips on any edge.
        let ext: Float = 0.85                       // per-tile half-extent in XZ + margin
        let tileH = Float(DominoTile3D.height)
        let xs: [Float] = [minX - ext, maxX + ext]
        let zs: [Float] = [minZ - ext, maxZ + ext]
        let ys: [Float] = [0, tileH]
        var corners: [simd_float3] = []
        for x in xs { for y in ys { for z in zs { corners.append(simd_float3(x, y, z)) } } }
        let target = simd_float3(centerX, tileH * 0.30, centerZ)

        // FOV: treat the camera's `fieldOfView` as the VERTICAL fov. In a portrait
        // viewport that yields the smallest fov on both axes (so the fit is
        // conservative and never overflows regardless of SceneKit's fov axis
        // convention). Horizontal fov is then narrower by the aspect ratio.
        let bounds = scnView.bounds
        let aspect = (bounds.width > 1 && bounds.height > 1)
            ? Float(bounds.width / bounds.height) : 0.46    // portrait fallback
        let vFov = Float(Domino3DConfig.cameraFOV) * .pi / 180
        let hFov = 2 * atan(tan(vFov / 2) * aspect)
        let tanH = tan(hFov / 2)
        let tanV = tan(vFov / 2)
        let pitch = Float(Domino3DConfig.cameraPitchDegrees) * .pi / 180
        let margin: Float = 0.93                    // keep content inside 93% of the frame

        // Camera sits above and behind (+z) the board, looking down at `target`.
        func cameraPos(_ d: Float) -> simd_float3 {
            simd_float3(centerX, d * sin(pitch), centerZ + d * cos(pitch))
        }
        // True if every corner projects inside the (margin-shrunk) frame at distance d.
        func fits(_ d: Float) -> Bool {
            let pos = cameraPos(d)
            let fwd = simd_normalize(target - pos)          // camera looks along -Z → forward
            let worldUp = simd_float3(0, 1, 0)
            var right = simd_cross(fwd, worldUp)
            if simd_length(right) < 1e-5 { right = simd_float3(1, 0, 0) }
            right = simd_normalize(right)
            let up = simd_cross(right, fwd)
            for c in corners {
                let rel = c - pos
                let z = simd_dot(rel, fwd)                  // depth in front of camera
                if z <= 0.05 { return false }               // behind / too close
                let ndcX = simd_dot(rel, right) / (z * tanH)
                let ndcY = simd_dot(rel, up) / (z * tanV)
                if abs(ndcX) > margin || abs(ndcY) > margin { return false }
            }
            return true
        }

        // Binary-search the smallest distance that fits the whole layout.
        var lo: Float = 2
        var hi: Float = 8
        var guard16 = 0
        while !fits(hi) && hi < 4000 && guard16 < 40 { hi *= 1.5; guard16 += 1 }
        for _ in 0..<28 {
            let mid = (lo + hi) / 2
            if fits(mid) { hi = mid } else { lo = mid }
        }
        let distance = hi

        let pos = cameraPos(distance)
        cameraNode.simdPosition = pos
        // Orient the camera to look at the target (set transform directly instead of
        // a constraint so projection math above and the rendered view always agree).
        let fwd = simd_normalize(target - pos)
        let worldUp = simd_float3(0, 1, 0)
        var right = simd_cross(fwd, worldUp)
        if simd_length(right) < 1e-5 { right = simd_float3(1, 0, 0) }
        right = simd_normalize(right)
        let up = simd_cross(right, fwd)
        let rot = simd_float3x3(columns: (right, up, -fwd))
        cameraNode.simdOrientation = simd_quatf(rot)
        cameraNode.constraints = nil
    }

    // MARK: - Gestures

    private func setupGestures() {
        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        scnView.addGestureRecognizer(pan)
        let doubleTap = UITapGestureRecognizer(target: self, action: #selector(handleDoubleTap(_:)))
        doubleTap.numberOfTapsRequired = 2
        scnView.addGestureRecognizer(doubleTap)
    }

    private var panStart: CGPoint = .zero

    @objc private func handlePan(_ gr: UIPanGestureRecognizer) {
        guard !isSimulating, !finished else { return }
        let loc = gr.location(in: scnView)

        switch gr.state {
        case .began:
            panStart = loc
            if let tile = hitTile(at: loc) {
                select(tile)
            } else {
                deselect()
            }
        case .changed:
            guard let tile = selectedTile else { return }
            let dx = loc.x - panStart.x
            updateArrow(for: tile, screenDX: dx)
        case .ended, .cancelled:
            guard let tile = selectedTile else { return }
            let dx = loc.x - panStart.x
            let threshold: CGFloat = 18
            if abs(dx) > threshold {
                let dir: CGFloat = dx > 0 ? 1 : -1
                push(tile, screenDirection: dir)
            } else {
                deselect()
            }
        default: break
        }
    }

    @objc private func handleDoubleTap(_ gr: UITapGestureRecognizer) {
        resetLevel()
    }

    private func hitTile(at point: CGPoint) -> DominoTile3D? {
        let results = scnView.hitTest(point, options: [
            SCNHitTestOption.boundingBoxOnly: true,
            SCNHitTestOption.firstFoundOnly: false
        ])
        for r in results {
            var node: SCNNode? = r.node
            while let n = node {
                if let tile = n as? DominoTile3D, !tile.hasFallen { return tile }
                node = n.parent
            }
        }
        return nil
    }

    private func select(_ tile: DominoTile3D) {
        selectedTile?.setSelected(false)
        selectedTile = tile
        tile.setSelected(true)
        SoundManager.shared.playSelect()
        HapticManager.shared.tileSelected()
    }

    private func deselect() {
        selectedTile?.setSelected(false)
        selectedTile = nil
        removeArrow()
    }

    // MARK: - Push

    /// Map a left/right screen swipe to a world topple direction along the tile's topple axis.
    private func push(_ tile: DominoTile3D, screenDirection: CGFloat) {
        removeArrow()
        tile.setSelected(false)
        selectedTile = nil

        // Tile's local +X (width / topple axis) in world space
        let worldX = tile.presentation.simdWorldRight   // local +X
        // Camera right vector, projected on XZ
        let camRight = cameraNode.presentation.simdWorldRight
        let camRightXZ = simd_normalize(simd_float3(camRight.x, 0, camRight.z))
        // Choose topple sign so that it matches the swipe direction on screen
        let alignment = simd_dot(simd_normalize(simd_float3(worldX.x, 0, worldX.z)), camRightXZ)
        let sign: Float = (alignment >= 0) ? Float(screenDirection) : -Float(screenDirection)

        let toppleDir = simd_normalize(simd_float3(worldX.x, 0, worldX.z)) * sign
        // Once play starts, every tile is subject to gravity. Standing tiles rest
        // stably on the floor; bumped tiles fall naturally instead of floating /
        // hanging tilted in mid-air (which happened when only chain-detected tiles
        // had gravity enabled).
        activateAll()
        tile.isFalling = true

        let mag = Float(Domino3DConfig.pushImpulseBase) * Float(tile.tileType.mass)
        let impulse = SCNVector3(toppleDir.x * mag, 0, toppleDir.z * mag)
        let at = tile.topImpulsePoint()
        tile.physicsBody?.applyForce(impulse, at: at, asImpulse: true)

        moveCount += 1
        ReplaySystem.shared.recordPush(tileIndex: tile.placementIndex, direction: screenDirection)
        SoundManager.shared.playPush()
        HapticManager.shared.tilePushed()
        HapticManager.shared.resetChainCount()
        isSimulating = true
        simulationClock = 0
        quietClock = 0
        notifyStatus()
    }

    /// Wake a tile's physics body so gravity & impulses take effect.
    private func activate(_ tile: DominoTile3D) {
        tile.physicsBody?.isAffectedByGravity = true
    }

    private func activateAll() {
        for t in tiles { t.physicsBody?.isAffectedByGravity = true }
    }

    // MARK: - Arrow guide

    private func updateArrow(for tile: DominoTile3D, screenDX: CGFloat) {
        removeArrow()
        guard abs(screenDX) > 6 else { return }
        let cone = SCNCone(topRadius: 0, bottomRadius: 0.18, height: 0.42)
        cone.firstMaterial?.diffuse.contents = UIColor(red: 0.96, green: 0.78, blue: 0.25, alpha: 0.9)
        cone.firstMaterial?.lightingModel = .constant
        let arrow = SCNNode(geometry: cone)

        let worldX = tile.presentation.simdWorldRight
        let camRight = cameraNode.presentation.simdWorldRight
        let camRightXZ = simd_normalize(simd_float3(camRight.x, 0, camRight.z))
        let alignment = simd_dot(simd_normalize(simd_float3(worldX.x, 0, worldX.z)), camRightXZ)
        let sign: Float = (alignment >= 0) ? Float(screenDX > 0 ? 1 : -1) : -Float(screenDX > 0 ? 1 : -1)
        let dir = simd_normalize(simd_float3(worldX.x, 0, worldX.z)) * sign

        let base = tile.simdWorldPosition + simd_float3(0, Float(DominoTile3D.height) * 0.7, 0)
        arrow.simdPosition = base + dir * 0.9
        // point cone along dir (cone default points +Y)
        let yaw = atan2(dir.x, dir.z)
        arrow.eulerAngles = SCNVector3(Float.pi/2, yaw, 0)
        scene.rootNode.addChildNode(arrow)
        arrowNode = arrow
    }

    private func removeArrow() {
        arrowNode?.removeFromParentNode()
        arrowNode = nil
    }

    // MARK: - Physics contact (chain reactions)

    func physicsWorld(_ world: SCNPhysicsWorld, didBegin contact: SCNPhysicsContact) {
        guard let a = contact.nodeA as? DominoTile3D,
              let b = contact.nodeB as? DominoTile3D else { return }
        // Strong enough impact only
        if contact.collisionImpulse < 0.05 { return }

        if a.isFalling && !b.hasFallen && !b.isFalling {
            registerChain(to: b)
        }
        if b.isFalling && !a.hasFallen && !a.isFalling {
            registerChain(to: a)
        }
    }

    private func registerChain(to tile: DominoTile3D) {
        tile.isFalling = true
        activate(tile)
        chainCount += 1
        ReplaySystem.shared.recordChain()

        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            tile.flashChain()
            SoundManager.shared.playChainCollision()
            HapticManager.shared.chainCollision()
            if tile.isFaceDown { tile.revealFace() }
            self.notifyStatus()
        }

        if tile.tileType.isExplosive && !tile.hasExploded {
            tile.hasExploded = true
            triggerExplosion(at: tile.simdWorldPosition)
        }
    }

    private func triggerExplosion(at center: simd_float3) {
        explosionCount += 1
        DispatchQueue.main.async {
            SoundManager.shared.playFlowerExplosion()
            HapticManager.shared.flowerExplosion()
        }
        showExplosionEffect(at: center)

        let radius = Float(Domino3DConfig.explosionRadius)
        for t in tiles where !t.hasFallen {
            let d = simd_distance(t.simdWorldPosition, center)
            if d < radius && d > 0.01 {
                t.isFalling = true
                activate(t)
                let away = simd_normalize(t.simdWorldPosition - center)
                let falloff = (1 - d / radius)
                let mag = Float(Domino3DConfig.explosionImpulse) * falloff
                let impulse = SCNVector3(away.x * mag, mag * 0.4, away.z * mag)
                let at = t.topImpulsePoint()
                t.physicsBody?.applyForce(impulse, at: at, asImpulse: true)
            }
        }
    }

    private func showExplosionEffect(at center: simd_float3) {
        let ring = SCNNode(geometry: SCNTorus(ringRadius: 0.2, pipeRadius: 0.05))
        ring.geometry?.firstMaterial?.diffuse.contents = UIColor(red: 0.96, green: 0.78, blue: 0.25, alpha: 1)
        ring.geometry?.firstMaterial?.lightingModel = .constant
        ring.simdPosition = center
        ring.eulerAngles = SCNVector3(Float.pi/2, 0, 0)
        scene.rootNode.addChildNode(ring)
        let grow = SCNAction.scale(to: CGFloat(Domino3DConfig.explosionRadius) * 4, duration: 0.4)
        let fade = SCNAction.fadeOut(duration: 0.4)
        ring.runAction(SCNAction.sequence([SCNAction.group([grow, fade]), SCNAction.removeFromParentNode()]))
    }

    // MARK: - Render loop

    func renderer(_ renderer: SCNSceneRenderer, updateAtTime time: TimeInterval) {
        let dt: TimeInterval
        if lastFrameTime == 0 { dt = 1.0/60.0 } else { dt = min(time - lastFrameTime, 1.0/20.0) }
        lastFrameTime = time

        // Update fallen flags
        var newlyFallen = false
        for t in tiles {
            if t.updateFallenState() { newlyFallen = true }
        }
        if newlyFallen {
            notifyStatus()
            // The physics world keeps integrating after we stop our own
            // `checkSettled` monitoring, so the last tile can cross the
            // fallen threshold once `isSimulating` is already false. Detect a
            // fully-cleared board here too, independent of the sim flag, so
            // left==0 always triggers the result.
            if !finished && tiles.allSatisfy({ $0.hasFallen }) {
                finish(allFallen: true)
            }
        }

        if isSimulating {
            simulationClock += dt
            frameAccumulator += dt
            if frameAccumulator >= replayFrameRate {
                frameAccumulator = 0
                captureReplayFrame()
            }
            checkSettled(dt: dt)
        }

        if isTimedMode && !finished {
            remainingTime -= dt
            if remainingTime <= 0 {
                isTimedMode = false
                finish(allFallen: tiles.allSatisfy { $0.hasFallen })
            }
        }
    }

    private func captureReplayFrame() {
        let snapshot: [(index: Int, x: CGFloat, y: CGFloat, rotation: CGFloat)] = tiles.map { t in
            let p = t.presentation.position
            // top-down projection for the 2D replay viewer
            return (index: t.placementIndex,
                    x: CGFloat(p.x) * 32, y: CGFloat(-p.z) * 32,
                    rotation: CGFloat(t.presentation.eulerAngles.z))
        }
        ReplaySystem.shared.recordFrame(tiles: snapshot)
    }

    private func checkSettled(dt: TimeInterval) {
        if tiles.allSatisfy({ $0.hasFallen }) {
            finish(allFallen: true)
            return
        }

        // Track how long the board has been quiet (no tile moving meaningfully).
        let anyMoving = tiles.contains { t in
            guard let v = t.physicsBody?.velocity else { return false }
            return simd_length(simd_float3(v)) > Domino3DConfig.settleVelocityThreshold
        }
        if anyMoving {
            quietClock = 0
        } else {
            quietClock += dt
        }

        // Once the board has been still briefly, OR we hit the hard timeout, end the
        // simulation and hand control back so the player can push the next tile.
        // The minimum-time guard stops a not-yet-accelerated first frame from
        // unlocking instantly.
        let stillLongEnough = simulationClock >= Domino3DConfig.settleMinDuration
            && quietClock >= Domino3DConfig.settleQuietDuration
        let timedOut = simulationClock > Domino3DConfig.settleTimeout
        if stillLongEnough || timedOut {
            isSimulating = false
            quietClock = 0
            let all = tiles.allSatisfy { $0.hasFallen }
            if all { finish(allFallen: true) }
            else { notifyStatus() }   // wait for player to push again
        }
    }

    private func finish(allFallen: Bool) {
        guard !finished else { return }
        finished = true
        isSimulating = false
        let residual = tiles.filter { !$0.hasFallen }.count
        if allFallen {
            SoundManager.shared.playAllFallen()
            HapticManager.shared.allFallen()
            let record = ReplaySystem.shared.finishRecording(levelID: levelData.levelID)
            ReplaySystem.shared.saveReplay(record)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
            guard let self = self else { return }
            self.delegate?.dominoGameDidFinish(moves: self.moveCount, chainCount: self.chainCount,
                                               explosionCount: self.explosionCount,
                                               allFallen: allFallen, residual: residual)
        }
    }

    private func notifyStatus() {
        let remaining = tiles.filter { !$0.hasFallen }.count
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.delegate?.dominoGameDidUpdateStatus(moves: self.moveCount, chain: self.chainCount, remaining: remaining)
        }
    }

    // MARK: - Public controls

    func resetLevel() {
        finished = false
        isSimulating = false
        simulationClock = 0
        quietClock = 0
        moveCount = 0
        chainCount = 0
        explosionCount = 0
        removeArrow()
        selectedTile = nil
        for t in tiles {
            t.resetToResting()
            t.physicsBody?.isAffectedByGravity = false
        }
        ReplaySystem.shared.startRecording()
        HapticManager.shared.resetChainCount()
        notifyStatus()
    }

    var remainingTiles: Int { tiles.filter { !$0.hasFallen }.count }
    var totalTiles: Int { tiles.count }

    // MARK: - Hint

    /// Highlight a recommended tile for the player to push next. We prefer a
    /// standing tile at an end of the chain (lowest / highest placement index),
    /// since toppling from an end produces the longest cascade.
    @discardableResult
    func showHint() -> Bool {
        // Don't distract mid-simulation; let the board settle first.
        guard !isSimulating, !finished else { return false }

        let standing = tiles.filter { !$0.hasFallen }
        guard !standing.isEmpty else { return false }

        // End of the chain = smallest placement index among standing tiles.
        let target = standing.min { $0.placementIndex < $1.placementIndex }
            ?? standing[0]

        target.pulseHint()
        HapticManager.shared.tileSelected()
        return true
    }
}
