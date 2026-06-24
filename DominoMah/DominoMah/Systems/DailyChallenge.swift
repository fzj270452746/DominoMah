import Foundation

class DailyChallenge {
    static let shared = DailyChallenge()

    private init() {}

    var todayDateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd"
        return formatter.string(from: Date())
    }

    var todayLevel: LevelData {
        // Use date as seed for deterministic generation
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd"
        let dateStr = formatter.string(from: Date())
        let seed = dateStr.hashValue
        return generateDailyLevel(seed: seed)
    }

    private func generateDailyLevel(seed: Int) -> LevelData {
        var rng = SeededRandom(seed: seed)
        let tileCount = 25 + (abs(seed) % 16)
        let patternType = abs(seed) % 4

        var placements: [TilePlacement] = []
        let numberTiles: [TileType] = [
            .man1, .man2, .man3, .man4, .man5, .man6, .man7, .man8, .man9,
            .pin1, .pin2, .pin3, .pin4, .pin5, .pin6, .pin7, .pin8, .pin9,
            .sou1, .sou2, .sou3, .sou4, .sou5, .sou6, .sou7, .sou8, .sou9
        ]

        let positions = generatePositions(count: tileCount, pattern: patternType, rng: &rng)

        for (_, pos) in positions.enumerated() {
            let tileType: TileType
            let roll = rng.nextInt(max: 10)
            if roll < 7 {
                tileType = numberTiles[rng.nextInt(max: numberTiles.count)]
            } else if roll < 9 {
                let honors: [TileType] = [.east, .south, .west, .north, .chun, .hatsu, .haku]
                tileType = honors[rng.nextInt(max: honors.count)]
            } else {
                let flowers: [TileType] = [.plum, .orchid, .bambooFlower, .mum, .spring, .summer, .autumn, .winter]
                tileType = flowers[rng.nextInt(max: flowers.count)]
            }
            placements.append(TilePlacement(x: pos.x, y: pos.y, tileType: tileType))
        }

        return LevelData(
            levelID: -1,
            worldID: 0,
            levelInWorld: 0,
            tilePlacements: placements,
            optimalMoves: 1,
            isBlindLevel: false,
            isTimedLevel: true,
            timeLimitSeconds: 10,
            isMirrorLevel: false
        )
    }

    private func generatePositions(count: Int, pattern: Int, rng: inout SeededRandom) -> [CGPoint] {
        let spacing = PhysicsConfig.standardSpacing
        var positions: [CGPoint] = []

        switch pattern % 4 {
        case 0: // Straight line
            let startX = -CGFloat(count) * spacing / 2
            for i in 0..<count {
                positions.append(CGPoint(x: startX + CGFloat(i) * spacing, y: 0))
            }
        case 1: // L-shape
            let half = count / 2
            for i in 0..<half {
                positions.append(CGPoint(x: -100 + CGFloat(i) * spacing, y: 0))
            }
            for i in 0..<(count - half) {
                positions.append(CGPoint(x: -100 + CGFloat(half - 1) * spacing, y: CGFloat(i + 1) * spacing))
            }
        case 2: // S-shape
            let third = count / 3
            for i in 0..<third {
                positions.append(CGPoint(x: -80 + CGFloat(i) * spacing, y: 40))
            }
            for i in 0..<third {
                positions.append(CGPoint(x: -80 + CGFloat(i) * spacing, y: 0))
            }
            for i in 0..<(count - third * 2) {
                positions.append(CGPoint(x: -80 + CGFloat(i) * spacing, y: -40))
            }
        default: // V-shape
            let half = count / 2
            for i in 0..<half {
                positions.append(CGPoint(x: -CGFloat(i) * spacing, y: CGFloat(i) * spacing * 0.5))
            }
            for i in 0..<(count - half) {
                positions.append(CGPoint(x: CGFloat(i) * spacing, y: CGFloat(i) * spacing * 0.5))
            }
        }
        return positions
    }

    func isCompleted() -> Bool {
        let progress = GameProgress.load()
        return progress.dailyChallengeDate == todayDateString && progress.dailyChallengeCompleted
    }

    func markCompleted(stars: Int) {
        var progress = GameProgress.load()
        progress.dailyChallengeDate = todayDateString
        progress.dailyChallengeCompleted = true
        progress.dailyChallengeStars = stars
        progress.save()
    }
}

struct SeededRandom {
    private var seed: UInt64

    init(seed: Int) {
        self.seed = UInt64(bitPattern: Int64(seed))
    }

    mutating func nextInt(max: Int) -> Int {
        seed = seed &* 6364136223846793005 &+ 1442695040888963407
        return Int((seed >> 33) % UInt64(max))
    }

    mutating func nextFloat() -> CGFloat {
        seed = seed &* 6364136223846793005 &+ 1442695040888963407
        return CGFloat(seed >> 33) / CGFloat(UInt64.max >> 33)
    }
}
