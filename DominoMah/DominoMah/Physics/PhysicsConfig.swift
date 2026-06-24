import Foundation
import CoreGraphics

// Collision bitmasks
struct PhysicsCategory {
    static let none:    UInt32 = 0
    static let tile:    UInt32 = 0x1 << 0
    static let floor:   UInt32 = 0x1 << 1
    static let wall:    UInt32 = 0x1 << 2
}

struct PhysicsConfig {
    // Tile size in points (base for iPhone)
    static let tileWidth: CGFloat = 32
    static let tileHeight: CGFloat = 48
    static let tileThickness: CGFloat = 14

    // Spacing between tiles = 1.1x tile width
    static let standardSpacing: CGFloat = tileWidth * 1.1

    // Explosion radius = 1.5x tile width
    static let explosionRadius: CGFloat = tileWidth * 1.5

    // Momentum decay per collision
    static let momentumDecay: CGFloat = 0.85

    // Minimum velocity to count as "falling"
    static let fallingVelocityThreshold: CGFloat = 50

    // Angle threshold to count as "fallen" (radians, ~60 degrees)
    static let fallenAngleThreshold: CGFloat = 1.05

    // Sleep timeout for physics bodies (seconds)
    static let sleepTimeout: TimeInterval = 2.0

    // Default gravity
    static let gravity: CGFloat = -9.8 * 40
}
