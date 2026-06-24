import SceneKit
import UIKit

/// One standing mahjong domino as a 3D rigid body.
/// Local axes: width→X, height→Y (up), thickness→Z (topple direction).
/// The broad faces (±Z) carry the tile-face texture.
final class DominoTile3D: SCNNode {

    let tileType: TileType
    private(set) var isFaceDown: Bool
    let placementIndex: Int

    var isFalling: Bool = false
    var hasFallen: Bool = false
    var hasExploded: Bool = false

    // World-space size of the box (in scene units)
    static let width: CGFloat  = 1.0
    static let height: CGFloat = 1.5
    static let thickness: CGFloat = 0.28

    private let box: SCNBox
    private var faceMaterial: SCNMaterial!
    private var backMaterial: SCNMaterial!
    private var edgeMaterials: [SCNMaterial] = []

    /// Both broad faces (+Z front and -Z back). Highlights must light up both,
    /// since a tile's yaw can turn either face toward the camera.
    private var broadFaces: [SCNMaterial] { [faceMaterial, backMaterial] }

    /// The resting transform, captured for reset.
    var restingPosition: SCNVector3 = SCNVector3Zero
    var restingOrientation: SCNQuaternion = SCNQuaternion(0, 0, 0, 1)

    init(tileType: TileType, faceDown: Bool, index: Int) {
        self.tileType = tileType
        self.isFaceDown = faceDown
        self.placementIndex = index

        box = SCNBox(width: DominoTile3D.width,
                     height: DominoTile3D.height,
                     length: DominoTile3D.thickness,
                     chamferRadius: 0.04)

        super.init()

        self.geometry = box
        buildMaterials()
        setupPhysics()
    }

    required init?(coder: NSCoder) { fatalError() }

    // MARK: - Materials

    private func buildMaterials() {
        let factory = TileTextureFactory.shared

        // SCNBox material order: front(+Z), right(+X), back(-Z), left(-X), top(+Y), bottom(-Y)
        let faceImg = factory.faceTexture(for: tileType, faceDown: isFaceDown)
        let edgeColor = factory.edgeColor(for: tileType)

        let front = SCNMaterial()
        front.diffuse.contents = faceImg
        front.locksAmbientWithDiffuse = true
        faceMaterial = front

        let back = SCNMaterial()
        back.diffuse.contents = faceImg
        back.locksAmbientWithDiffuse = true
        backMaterial = back

        func edge() -> SCNMaterial {
            let m = SCNMaterial()
            m.diffuse.contents = edgeColor
            m.locksAmbientWithDiffuse = true
            return m
        }
        let right = edge(), left = edge(), top = edge(), bottom = edge()
        edgeMaterials = [right, left, top, bottom]

        box.materials = [front, right, back, left, top, bottom]
    }

    // MARK: - Physics

    private func setupPhysics() {
        let shape = SCNPhysicsShape(geometry: box, options: [
            SCNPhysicsShape.Option.type: SCNPhysicsShape.ShapeType.boundingBox
        ])
        let body = SCNPhysicsBody(type: .dynamic, shape: shape)
        body.mass = tileType.mass
        body.friction = tileType.friction
        body.restitution = tileType.restitution
        body.rollingFriction = 0.4
        body.damping = 0.15
        body.angularDamping = 0.25
        body.categoryBitMask = Domino3DCategory.tile
        body.collisionBitMask = Domino3DCategory.tile | Domino3DCategory.floor
        body.contactTestBitMask = Domino3DCategory.tile
        // Start asleep / inert until activated
        body.isAffectedByGravity = true
        self.physicsBody = body
    }

    // MARK: - Topple detection

    /// True local-up tilt in radians from vertical, using the rendered (presentation) node.
    var tiltAngle: Float {
        let up = presentation.simdWorldUp   // local +Y in world space
        // angle between up and global up (0,1,0)
        let dot = max(-1, min(1, up.y))
        return acos(dot)
    }

    /// Marks fallen if tilted beyond ~58°. Returns true when state flips to fallen.
    @discardableResult
    func updateFallenState() -> Bool {
        guard !hasFallen else { return false }
        if tiltAngle > 1.02 {   // ~58.5 degrees
            hasFallen = true
            isFalling = false
            return true
        }
        return false
    }

    // MARK: - Push

    /// World-space point near the tile's top edge, used as the impulse application point.
    func topImpulsePoint() -> SCNVector3 {
        let localTop = simd_float3(0, Float(DominoTile3D.height) * 0.42, 0)
        let world = presentation.simdConvertPosition(localTop, to: nil)
        return SCNVector3(world)
    }

    // MARK: - Visual feedback

    func setSelected(_ selected: Bool) {
        let target: CGFloat = selected ? 0.45 : 0.0
        let color = UIColor(red: 0.96, green: 0.78, blue: 0.25, alpha: 1)
        for m in broadFaces {
            m.emission.contents = color
            m.emission.intensity = target
        }
    }

    func flashChain() {
        let color = UIColor(red: 0.96, green: 0.78, blue: 0.25, alpha: 1)
        let up = CABasicAnimation(keyPath: "emission.intensity")
        up.fromValue = 0.7
        up.toValue = 0.0
        up.duration = 0.5
        for m in broadFaces {
            m.emission.contents = color
            m.addAnimation(up, forKey: "chainFlash")
            m.emission.intensity = 0.0
        }
    }

    /// Pulse the tile a few times to draw the player's eye — used by the Hint button.
    func pulseHint() {
        let color = UIColor(red: 0.30, green: 0.85, blue: 0.45, alpha: 1)
        let pulse = CAKeyframeAnimation(keyPath: "emission.intensity")
        pulse.values = [0.0, 0.7, 0.0, 0.7, 0.0]
        pulse.keyTimes = [0.0, 0.25, 0.5, 0.75, 1.0]
        pulse.duration = 1.4
        pulse.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        for m in broadFaces {
            m.emission.contents = color
            m.addAnimation(pulse, forKey: "hintPulse")
            m.emission.intensity = 0.0
        }
    }

    func revealFace() {
        guard isFaceDown else { return }
        isFaceDown = false
        let img = TileTextureFactory.shared.faceTexture(for: tileType, faceDown: false)
        faceMaterial.diffuse.contents = img
        if box.materials.count > 2 { box.materials[2].diffuse.contents = img }
    }

    // MARK: - Reset

    func resetToResting() {
        physicsBody?.clearAllForces()
        physicsBody?.velocity = SCNVector3Zero
        physicsBody?.angularVelocity = SCNVector4Zero
        simdPosition = simd_float3(restingPosition)
        simdOrientation = simd_quatf(ix: restingOrientation.x, iy: restingOrientation.y,
                                     iz: restingOrientation.z, r: restingOrientation.w)
        // Sync the physics body to the restored transform. Without this the
        // engine keeps the old (fallen-flat) pose internally, so a tile that
        // looks upright after reset is still "lying down" to the simulation and
        // a push won't topple it or start a chain.
        physicsBody?.resetTransform()
        isFalling = false
        hasFallen = false
        hasExploded = false
        setSelected(false)
    }
}
