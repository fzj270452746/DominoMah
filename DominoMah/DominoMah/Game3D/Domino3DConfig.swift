import Foundation
import CoreGraphics

/// Collision categories for the SceneKit physics world.
enum Domino3DCategory {
    static let tile:  Int = 1 << 0
    static let floor: Int = 1 << 1
}

/// Tunable constants for the 3D domino simulation.
/// World scale: 32 layout-points == 1.0 scene unit.
enum Domino3DConfig {
    static let pointToUnit: CGFloat = 1.0 / 32.0

    // Gravity (scene units / s^2). Boosted above -9.8 for a snappier topple.
    static let gravity: CGFloat = -22.0

    // Push impulse magnitude, scaled by tile mass in the controller.
    // Tiles topple sideways about their wide base (tip angle ~34°), so this needs
    // more punch than a thickness-wise topple would.
    static let pushImpulseBase: CGFloat = 5.0

    // Flower explosion radius in scene units (1.5x tile width per design doc).
    static let explosionRadius: CGFloat = DominoTile3D.width * 1.7
    static let explosionImpulse: CGFloat = 4.5

    // Camera framing
    static let cameraPitchDegrees: CGFloat = 52.0   // look-down angle
    static let cameraFOV: CGFloat = 42.0

    // Simulation end detection
    static let settleVelocityThreshold: Float = 0.25
    static let settleTimeout: TimeInterval = 3.5
    // Board is considered settled after staying quiet this long, so the player can
    // push again quickly instead of waiting out the full timeout.
    static let settleQuietDuration: TimeInterval = 0.6
    // Minimum simulation time before a "quiet" reading is trusted (lets the just-pushed
    // tile accelerate first).
    static let settleMinDuration: TimeInterval = 0.35
}
