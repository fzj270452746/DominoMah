import Foundation
import CoreGraphics

struct TilePlacement: Codable {
    let x: CGFloat
    let y: CGFloat
    let tileType: TileType
    let isFaceDown: Bool

    init(x: CGFloat, y: CGFloat, tileType: TileType, isFaceDown: Bool = false) {
        self.x = x
        self.y = y
        self.tileType = tileType
        self.isFaceDown = isFaceDown
    }
}

struct LevelData: Codable {
    let levelID: Int
    let worldID: Int
    let levelInWorld: Int
    let tilePlacements: [TilePlacement]
    let optimalMoves: Int
    let isBlindLevel: Bool
    let isTimedLevel: Bool
    let timeLimitSeconds: Int?
    let isMirrorLevel: Bool

    var totalTiles: Int { tilePlacements.count }

    var worldName: String {
        switch worldID {
        case 1: return "Initiation"
        case 2: return "The Turn"
        case 3: return "Heavy Rain"
        case 4: return "Fireworks"
        case 5: return "Mixed Ranks"
        case 6: return "The Final"
        default: return "Unknown"
        }
    }
}

struct GameProgress: Codable {
    var unlockedWorldID: Int = 1
    var unlockedLevelID: Int = 1
    var stars: [Int: Int] = [:]
    var bestMoves: [Int: Int] = [:]
    var totalChains: Int = 0
    var totalExplosions: Int = 0
    var dailyChallengeDate: String = ""
    var dailyChallengeCompleted: Bool = false
    var dailyChallengeStars: Int = 0
    var physicsSpeed: Float = 1.0
    var colorBlindMode: Bool = false
    var soundEnabled: Bool = true
    var hapticEnabled: Bool = true

    mutating func recordResult(levelID: Int, moves: Int, chainCount: Int, explosionCount: Int) {
        let star = starsForMoves(moves)
        if (stars[levelID] ?? 0) < star { stars[levelID] = star }
        if (bestMoves[levelID] ?? Int.max) > moves { bestMoves[levelID] = moves }
        totalChains += chainCount
        totalExplosions += explosionCount

        if levelID >= unlockedLevelID {
            unlockedLevelID = levelID + 1
        }
        let worldOfLevel = ((levelID - 1) / 10) + 1
        if worldOfLevel > unlockedWorldID { unlockedWorldID = worldOfLevel }
        if worldOfLevel + 1 <= 6 {
            let firstLevelOfNextWorld = worldOfLevel * 10 + 1
            if unlockedLevelID >= firstLevelOfNextWorld {
                unlockedWorldID = max(unlockedWorldID, worldOfLevel + 1)
            }
        }
    }

    func starsForMoves(_ moves: Int) -> Int {
        if moves <= 1 { return 3 }
        if moves <= 2 { return 2 }
        return 1
    }

    func starsForLevel(_ levelID: Int) -> Int {
        return stars[levelID] ?? 0
    }

    func isLevelUnlocked(_ levelID: Int) -> Bool {
        return levelID <= unlockedLevelID
    }

    static func load() -> GameProgress {
        guard let data = UserDefaults.standard.data(forKey: "gameProgress"),
              let progress = try? JSONDecoder().decode(GameProgress.self, from: data) else {
            return GameProgress()
        }
        return progress
    }

    func save() {
        if let data = try? JSONEncoder().encode(self) {
            UserDefaults.standard.set(data, forKey: "gameProgress")
        }
    }
}
