import CoreGraphics

struct LevelDataProvider {
    static func level(id: Int) -> LevelData? {
        return allLevels.first { $0.levelID == id }
    }

    static var allLevels: [LevelData] = {
        var levels: [LevelData] = []
        // World 1: Initiation (straight lines + L shapes)
        levels += world1Levels()
        // World 2: The Turn (U/S shapes)
        levels += world2Levels()
        // World 3: Heavy Rain (honor tiles introduced)
        levels += world3Levels()
        // World 4: Fireworks (flower tiles introduced)
        levels += world4Levels()
        // World 5: Mixed Ranks (honor + flower combined)
        levels += world5Levels()
        // World 6: The Final (complex patterns)
        levels += world6Levels()
        return levels
    }()

    // MARK: - Helpers
    static let sp = PhysicsConfig.standardSpacing   // ~35.2 pts

    static func numberTile(_ v: Int, _ suit: Int = 0) -> TileType {
        switch suit {
        case 0: return TileType(category: .number, suit: .man, value: v)
        case 1: return TileType(category: .number, suit: .pin, value: v)
        default: return TileType(category: .number, suit: .sou, value: v)
        }
    }
    static func honorTile(_ v: Int) -> TileType {
        if v <= 4 { return TileType(category: .honor, suit: .wind, value: v) }
        return TileType(category: .honor, suit: .dragon, value: v - 4)
    }
    static func flowerTile(_ v: Int) -> TileType {
        if v <= 4 { return TileType(category: .flower, suit: .flower, value: v) }
        return TileType(category: .flower, suit: .season, value: v - 4)
    }

    static func straightLine(count: Int, centerY: CGFloat = 0, suit: Int = 0) -> [TilePlacement] {
        let total = CGFloat(count - 1) * sp
        return (0..<count).map { i in
            TilePlacement(x: -total/2 + CGFloat(i)*sp, y: centerY,
                          tileType: numberTile(((i % 9) + 1), suit))
        }
    }

    static func lShape(countH: Int, countV: Int, originX: CGFloat, originY: CGFloat, suit: Int = 0) -> [TilePlacement] {
        var tiles: [TilePlacement] = []
        for i in 0..<countH {
            tiles.append(TilePlacement(x: originX + CGFloat(i)*sp, y: originY,
                                       tileType: numberTile(((i % 9)+1), suit)))
        }
        for i in 1..<countV {
            tiles.append(TilePlacement(x: originX + CGFloat(countH-1)*sp, y: originY + CGFloat(i)*sp,
                                       tileType: numberTile(((i % 9)+1), suit)))
        }
        return tiles
    }
}

// MARK: - World 1
extension LevelDataProvider {
    static func world1Levels() -> [LevelData] {
        [
            // 1-1: 20 tiles spiral, optimal=1 (fills portrait, big tiles)
            LevelData(levelID:1, worldID:1, levelInWorld:1,
                      tilePlacements: spiralCoil(count:20),
                      optimalMoves:1, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            // 1-2: 22 tiles ring (visually distinct from the spiral of 1-1)
            LevelData(levelID:2, worldID:1, levelInWorld:2,
                      tilePlacements: ringShape(count:22),
                      optimalMoves:1, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            // 1-3: 24 tiles, two stacked rows
            LevelData(levelID:3, worldID:1, levelInWorld:3,
                      tilePlacements: doubleLine(countA:12, countB:12, withHonor:false),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            // 1-4: 25 tiles L-shape
            LevelData(levelID:4, worldID:1, levelInWorld:4,
                      tilePlacements: lShape(countH:13, countV:13, originX:-224, originY:-60, suit:0),
                      optimalMoves:1, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            // 1-5: 25 tiles L-shape reversed
            LevelData(levelID:5, worldID:1, levelInWorld:5,
                      tilePlacements: lShape(countH:13, countV:13, originX:-224, originY:-60, suit:1),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            // 1-6: 28 tiles V-shape
            LevelData(levelID:6, worldID:1, levelInWorld:6,
                      tilePlacements: vShape(count:28),
                      optimalMoves:1, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            // 1-7: 30 tiles zigzag
            LevelData(levelID:7, worldID:1, levelInWorld:7,
                      tilePlacements: zigzag(count:30),
                      optimalMoves:1, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            // 1-8: 28 tiles, mirror L
            LevelData(levelID:8, worldID:1, levelInWorld:8,
                      tilePlacements: mirrorL(count:28),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:true),
            // 1-9: 30 tiles double L
            LevelData(levelID:9, worldID:1, levelInWorld:9,
                      tilePlacements: doubleL(count:30),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            // 1-10: 30 tiles cross/plus
            LevelData(levelID:10, worldID:1, levelInWorld:10,
                      tilePlacements: crossShape(count:30),
                      optimalMoves:1, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
        ]
    }
}

// MARK: - World 2
extension LevelDataProvider {
    static func world2Levels() -> [LevelData] {
        [
            LevelData(levelID:11, worldID:2, levelInWorld:1,
                      tilePlacements: uShape(count:25),
                      optimalMoves:1, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:12, worldID:2, levelInWorld:2,
                      tilePlacements: sShape(count:28),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:13, worldID:2, levelInWorld:3,
                      tilePlacements: spiralShape(count:30),
                      optimalMoves:1, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:14, worldID:2, levelInWorld:4,
                      tilePlacements: ringShape(count:30),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:15, worldID:2, levelInWorld:5,
                      tilePlacements: uShape(count:30) + straightLine(count:5, centerY:-80, suit:1),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:16, worldID:2, levelInWorld:6,
                      tilePlacements: zigzagDouble(count:32),
                      optimalMoves:1, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:17, worldID:2, levelInWorld:7,
                      tilePlacements: tShape(count:30),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:18, worldID:2, levelInWorld:8,
                      tilePlacements: sShape(count:35),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:19, worldID:2, levelInWorld:9,
                      tilePlacements: spiralShape(count:32) + straightLine(count:4, centerY:0, suit:2),
                      optimalMoves:1, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:20, worldID:2, levelInWorld:10,
                      tilePlacements: ringShape(count:35),
                      optimalMoves:1, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:true),
        ]
    }
}

// MARK: - World 3 (Honor tiles)
extension LevelDataProvider {
    static func world3Levels() -> [LevelData] {
        return [
            // 3-1: intro honor tiles, double row
            LevelData(levelID:21, worldID:3, levelInWorld:1,
                      tilePlacements: doubleLine(countA:15, countB:15, withHonor:true),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:22, worldID:3, levelInWorld:2,
                      tilePlacements: straightWithBlocks(lineCount:20, blockCount:3),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:23, worldID:3, levelInWorld:3,
                      tilePlacements: lShapeWithHonor(countH:15, countV:12),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:24, worldID:3, levelInWorld:4,
                      tilePlacements: uShapeWithHonor(count:32),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:25, worldID:3, levelInWorld:5,
                      tilePlacements: crossWithHonor(count:35),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:26, worldID:3, levelInWorld:6,
                      tilePlacements: spiralWithHonor(count:36),
                      optimalMoves:3, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:27, worldID:3, levelInWorld:7,
                      tilePlacements: doubleLine(countA:20, countB:18, withHonor:true),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:28, worldID:3, levelInWorld:8,
                      tilePlacements: ringWithHonor(count:38),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:29, worldID:3, levelInWorld:9,
                      tilePlacements: treeShapeWithHonor(count:40),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:30, worldID:3, levelInWorld:10,
                      tilePlacements: complexWithHonor(count:40),
                      optimalMoves:3, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:true),
        ]
    }
}

// MARK: - World 4 (Flower tiles)
extension LevelDataProvider {
    static func world4Levels() -> [LevelData] {
        return [
            LevelData(levelID:31, worldID:4, levelInWorld:1,
                      tilePlacements: lineWithFlowers(lineCount:20, flowerCount:2),
                      optimalMoves:1, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:32, worldID:4, levelInWorld:2,
                      tilePlacements: lineWithFlowers(lineCount:24, flowerCount:3),
                      optimalMoves:1, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:33, worldID:4, levelInWorld:3,
                      tilePlacements: lShapeWithFlowers(countH:14, countV:12, flowerCount:3),
                      optimalMoves:1, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:34, worldID:4, levelInWorld:4,
                      tilePlacements: ringWithFlower(count:35, flowerCount:4),
                      optimalMoves:1, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:35, worldID:4, levelInWorld:5,
                      tilePlacements: blindLineWithFlowers(lineCount:22, flowerCount:3),
                      optimalMoves:1, isBlindLevel:true, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:36, worldID:4, levelInWorld:6,
                      tilePlacements: crossWithFlowers(count:38, flowerCount:5),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:37, worldID:4, levelInWorld:7,
                      tilePlacements: spiralWithFlowers(count:40, flowerCount:6),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:38, worldID:4, levelInWorld:8,
                      tilePlacements: doubleLineWithFlowers(count:42, flowerCount:5),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:39, worldID:4, levelInWorld:9,
                      tilePlacements: treeWithFlowers(count:42, flowerCount:6),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:40, worldID:4, levelInWorld:10,
                      tilePlacements: mirrorCrossWithFlowers(count:45, flowerCount:8),
                      optimalMoves:1, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:true),
        ]
    }
}

// MARK: - World 5 (Mixed)
extension LevelDataProvider {
    static func world5Levels() -> [LevelData] {
        return [
            LevelData(levelID:41, worldID:5, levelInWorld:1,
                      tilePlacements: mixedLine(count:35, honorRatio:0.2, flowerRatio:0.1),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:42, worldID:5, levelInWorld:2,
                      tilePlacements: mixedL(countH:18, countV:15, honorRatio:0.2, flowerRatio:0.1),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:43, worldID:5, levelInWorld:3,
                      tilePlacements: mixedU(count:38, honorRatio:0.2, flowerRatio:0.1),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:44, worldID:5, levelInWorld:4,
                      tilePlacements: mixedSpiral(count:40, honorRatio:0.25, flowerRatio:0.12),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:45, worldID:5, levelInWorld:5,
                      tilePlacements: mixedLine(count:40, honorRatio:0.25, flowerRatio:0.15),
                      optimalMoves:2, isBlindLevel:true, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:46, worldID:5, levelInWorld:6,
                      tilePlacements: mixedRing(count:42, honorRatio:0.25, flowerRatio:0.12),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:47, worldID:5, levelInWorld:7,
                      tilePlacements: mixedTree(count:44, honorRatio:0.2, flowerRatio:0.15),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:48, worldID:5, levelInWorld:8,
                      tilePlacements: mixedCross(count:46, honorRatio:0.25, flowerRatio:0.12),
                      optimalMoves:3, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:49, worldID:5, levelInWorld:9,
                      tilePlacements: mixedSpiral(count:48, honorRatio:0.3, flowerRatio:0.15),
                      optimalMoves:3, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:50, worldID:5, levelInWorld:10,
                      tilePlacements: mixedTree(count:50, honorRatio:0.3, flowerRatio:0.15),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:true),
        ]
    }
}

// MARK: - World 6 (Final)
extension LevelDataProvider {
    static func world6Levels() -> [LevelData] {
        return [
            LevelData(levelID:51, worldID:6, levelInWorld:1,
                      tilePlacements: megaSpiral(count:50),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:52, worldID:6, levelInWorld:2,
                      tilePlacements: megaTree(count:52),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:53, worldID:6, levelInWorld:3,
                      tilePlacements: megaRing(count:55),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:54, worldID:6, levelInWorld:4,
                      tilePlacements: megaTree(count:55),
                      optimalMoves:3, isBlindLevel:true, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:55, worldID:6, levelInWorld:5,
                      tilePlacements: megaMirror(count:56),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:true),
            LevelData(levelID:56, worldID:6, levelInWorld:6,
                      tilePlacements: megaSpiral(count:58),
                      optimalMoves:3, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:57, worldID:6, levelInWorld:7,
                      tilePlacements: megaRing(count:60),
                      optimalMoves:3, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:58, worldID:6, levelInWorld:8,
                      tilePlacements: megaTree(count:62),
                      optimalMoves:3, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
            LevelData(levelID:59, worldID:6, levelInWorld:9,
                      tilePlacements: megaMirror(count:65),
                      optimalMoves:2, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:true),
            LevelData(levelID:60, worldID:6, levelInWorld:10,
                      tilePlacements: finalBoss(count:70),
                      optimalMoves:3, isBlindLevel:false, isTimedLevel:false, timeLimitSeconds:nil, isMirrorLevel:false),
        ]
    }
}

// MARK: - Pattern Generators
extension LevelDataProvider {

    static func vShape(count: Int) -> [TilePlacement] {
        var tiles: [TilePlacement] = []
        let half = count / 2
        for i in 0..<half {
            tiles.append(TilePlacement(x: -CGFloat(half - i) * sp, y: CGFloat(half - i) * sp * 0.5,
                                        tileType: numberTile((i%9)+1, 0)))
        }
        for i in 0..<(count - half) {
            tiles.append(TilePlacement(x: CGFloat(i + 1) * sp, y: CGFloat(count - half - i) * sp * 0.5,
                                        tileType: numberTile((i%9)+1, 1)))
        }
        return tiles
    }

    static func zigzag(count: Int) -> [TilePlacement] {
        (0..<count).map { i in
            TilePlacement(x: CGFloat(i - count/2) * sp,
                          y: (i % 2 == 0 ? 20.0 : -20.0),
                          tileType: numberTile((i%9)+1, i%3))
        }
    }

    static func mirrorL(count: Int) -> [TilePlacement] {
        let half = count / 2
        var tiles = lShape(countH: half/2, countV: half/2, originX: -140, originY: -60, suit: 0)
        tiles += lShape(countH: half/2, countV: half/2, originX: 140, originY: -60, suit: 1).map {
            TilePlacement(x: -$0.x, y: $0.y, tileType: $0.tileType)
        }
        return tiles
    }

    static func doubleL(count: Int) -> [TilePlacement] {
        let q = count / 4
        var tiles = lShape(countH: q, countV: q, originX: -200, originY: 0, suit: 0)
        tiles += lShape(countH: q, countV: q, originX: 0, originY: 0, suit: 1)
        return tiles
    }

    static func crossShape(count: Int) -> [TilePlacement] {
        let arm = count / 4
        var tiles: [TilePlacement] = []
        for i in 0..<arm { tiles.append(TilePlacement(x: CGFloat(i - arm/2) * sp, y: 0, tileType: numberTile((i%9)+1, 0))) }
        for i in 0..<arm { tiles.append(TilePlacement(x: 0, y: CGFloat(i - arm/2) * sp, tileType: numberTile((i%9)+1, 1))) }
        return tiles
    }

    static func uShape(count: Int) -> [TilePlacement] {
        let arm = count / 3
        var tiles: [TilePlacement] = []
        for i in 0..<arm { tiles.append(TilePlacement(x: -CGFloat(arm/2)*sp, y: CGFloat(i)*sp - CGFloat(arm)*sp/2, tileType: numberTile((i%9)+1, 0))) }
        for i in 0..<(count - arm*2) { tiles.append(TilePlacement(x: CGFloat(i - (count-arm*2)/2)*sp, y: -CGFloat(arm)*sp/2, tileType: numberTile((i%9)+1, 1))) }
        for i in 0..<arm { tiles.append(TilePlacement(x: CGFloat(arm/2)*sp, y: CGFloat(i)*sp - CGFloat(arm)*sp/2, tileType: numberTile((i%9)+1, 2))) }
        return tiles
    }

    static func sShape(count: Int) -> [TilePlacement] {
        let third = count / 3
        var tiles: [TilePlacement] = []
        for i in 0..<third { tiles.append(TilePlacement(x: CGFloat(i - third/2)*sp, y: 60, tileType: numberTile((i%9)+1, 0))) }
        for i in 0..<third { tiles.append(TilePlacement(x: CGFloat(i - third/2)*sp + CGFloat(third/2)*sp*0.5, y: 0, tileType: numberTile((i%9)+1, 1))) }
        for i in 0..<(count - third*2) { tiles.append(TilePlacement(x: CGFloat(i - (count-third*2)/2)*sp + CGFloat(third)*sp*0.5, y: -60, tileType: numberTile((i%9)+1, 2))) }
        return tiles
    }

    static func spiralShape(count: Int) -> [TilePlacement] {
        return spiralCoil(count: count)
    }

    /// Constant arc-length Archimedean spiral, chain order outer → inner.
    /// Packs `count` tiles into a compact near-round footprint so a single-push
    /// level fills the portrait screen (big tiles) instead of forming a thin,
    /// tiny line. Consecutive tiles are ~one spacing apart along the curve so the
    /// topple chains reliably; outer turns are gentle, inner ones tighter (but
    /// reached with full cascade momentum).
    static func spiralCoil(count: Int, centerX: CGFloat = 0, centerY: CGFloat = 0,
                           suitMix: Bool = true) -> [TilePlacement] {
        guard count > 0 else { return [] }
        let spacing = sp
        let coilGap: CGFloat = sp * 1.3          // radial distance between coils
        let b = coilGap / (2 * .pi)              // r = b * theta
        let rMin = spacing * 1.2                 // innermost radius floor
        // Walk outward keeping arc spacing ≈ `spacing`, then reverse for chain order.
        var thetas: [CGFloat] = []
        var theta = rMin / b
        for _ in 0..<count {
            thetas.append(theta)
            theta += spacing / (b * theta)
        }
        thetas.reverse()
        let pts = thetas.map { t in (b * t * cos(t), b * t * sin(t)) }
        let cx = pts.map { $0.0 }.reduce(0, +) / CGFloat(count)
        let cy = pts.map { $0.1 }.reduce(0, +) / CGFloat(count)
        return pts.enumerated().map { (i, p) in
            let suit = suitMix ? (i % 3) : 0
            return TilePlacement(x: p.0 - cx + centerX, y: p.1 - cy + centerY,
                                 tileType: numberTile((i % 9) + 1, suit))
        }
    }

    static func ringShape(count: Int) -> [TilePlacement] {
        // Closed loop: neighbours must NOT overlap at spawn. With only `sp` (~1.1×width)
        // arc spacing the rotated corners of adjacent tiles interpenetrate, and because
        // the ring has no free end the physics solver can only relieve that penetration
        // by pushing the whole ring outward — so it expands without bound. Use a wider
        // arc spacing that leaves a real air gap (still < tile height, so the topple
        // still chains around the ring).
        let arcSpacing = sp * 1.35
        let r: CGFloat = arcSpacing * CGFloat(count) / (2 * .pi)
        return (0..<count).map { i in
            let a = CGFloat(i) * 2 * .pi / CGFloat(count)
            return TilePlacement(x: r * cos(a), y: r * sin(a), tileType: numberTile((i%9)+1, i%3))
        }
    }

    static func zigzagDouble(count: Int) -> [TilePlacement] {
        let half = count / 2
        var tiles = zigzag(count: half)
        tiles += (0..<(count-half)).map { i in
            TilePlacement(x: CGFloat(i - half/2) * sp,
                          y: (i % 2 == 0 ? 80.0 : 60.0),
                          tileType: numberTile((i%9)+1, 1))
        }
        return tiles
    }

    static func tShape(count: Int) -> [TilePlacement] {
        let top = count / 3
        let stem = count - top
        var tiles: [TilePlacement] = []
        for i in 0..<top { tiles.append(TilePlacement(x: CGFloat(i - top/2)*sp, y: CGFloat(stem/2)*sp, tileType: numberTile((i%9)+1, 0))) }
        for i in 0..<stem { tiles.append(TilePlacement(x: 0, y: CGFloat(i - stem/2)*sp, tileType: numberTile((i%9)+1, 1))) }
        return tiles
    }
}

// MARK: - Honor & Flower Pattern Generators
extension LevelDataProvider {

    static func doubleLine(countA: Int, countB: Int, withHonor: Bool) -> [TilePlacement] {
        var tiles = straightLine(count: countA, centerY: 30, suit: 0)
        var row2: [TilePlacement] = []
        for i in 0..<countB {
            let t: TileType = (withHonor && i % 5 == 2) ? honorTile((i%7)+1) : numberTile((i%9)+1, 1)
            let total = CGFloat(countB-1)*sp
            row2.append(TilePlacement(x: -total/2 + CGFloat(i)*sp, y: -30, tileType: t))
        }
        return tiles + row2
    }

    static func straightWithBlocks(lineCount: Int, blockCount: Int) -> [TilePlacement] {
        var tiles: [TilePlacement] = []
        let total = CGFloat(lineCount-1)*sp
        for i in 0..<lineCount {
            let isBlock = (blockCount > 0) && (i % (lineCount/blockCount) == lineCount/(blockCount*2))
            let t: TileType = isBlock ? honorTile(1) : numberTile((i%9)+1, 0)
            tiles.append(TilePlacement(x: -total/2 + CGFloat(i)*sp, y: 0, tileType: t))
        }
        return tiles
    }

    static func lShapeWithHonor(countH: Int, countV: Int) -> [TilePlacement] {
        var tiles = lShape(countH: countH, countV: countV, originX: -CGFloat(countH/2)*sp, originY: -CGFloat(countV/2)*sp)
        // Insert honor tiles at key positions
        if let idx = tiles.indices.first(where: { tiles[$0].y > 0 && tiles[$0].x == -CGFloat(countH/2)*sp + CGFloat(countH-1)*sp }) {
            tiles[idx] = TilePlacement(x: tiles[idx].x, y: tiles[idx].y, tileType: honorTile(2))
        }
        return tiles
    }

    static func uShapeWithHonor(count: Int) -> [TilePlacement] {
        var tiles = uShape(count: count)
        for i in stride(from: 3, to: tiles.count, by: 8) { tiles[i] = TilePlacement(x: tiles[i].x, y: tiles[i].y, tileType: honorTile((i%7)+1)) }
        return tiles
    }

    static func crossWithHonor(count: Int) -> [TilePlacement] {
        var tiles = crossShape(count: count)
        for i in stride(from: 4, to: tiles.count, by: 7) { tiles[i] = TilePlacement(x: tiles[i].x, y: tiles[i].y, tileType: honorTile((i%7)+1)) }
        return tiles
    }

    static func spiralWithHonor(count: Int) -> [TilePlacement] {
        var tiles = spiralShape(count: count)
        for i in stride(from: 5, to: tiles.count, by: 8) { tiles[i] = TilePlacement(x: tiles[i].x, y: tiles[i].y, tileType: honorTile((i%7)+1)) }
        return tiles
    }

    static func ringWithHonor(count: Int) -> [TilePlacement] {
        var tiles = ringShape(count: count)
        for i in stride(from: 4, to: tiles.count, by: 7) { tiles[i] = TilePlacement(x: tiles[i].x, y: tiles[i].y, tileType: honorTile((i%7)+1)) }
        return tiles
    }

    static func treeShapeWithHonor(count: Int) -> [TilePlacement] {
        var tiles = buildTree(count: count)
        for i in stride(from: 3, to: tiles.count, by: 9) { tiles[i] = TilePlacement(x: tiles[i].x, y: tiles[i].y, tileType: honorTile((i%7)+1)) }
        return tiles
    }

    static func complexWithHonor(count: Int) -> [TilePlacement] {
        var tiles = spiralShape(count: count/2) + ringShape(count: count/2)
        for i in stride(from: 2, to: tiles.count, by: 6) { tiles[i] = TilePlacement(x: tiles[i].x, y: tiles[i].y, tileType: honorTile((i%7)+1)) }
        return tiles
    }

    // Flower variations
    static func lineWithFlowers(lineCount: Int, flowerCount: Int) -> [TilePlacement] {
        var tiles = straightLine(count: lineCount)
        let step = lineCount / (flowerCount + 1)
        for k in 1...flowerCount {
            let idx = k * step
            if idx < tiles.count { tiles[idx] = TilePlacement(x: tiles[idx].x, y: tiles[idx].y, tileType: flowerTile((k%8)+1)) }
        }
        return tiles
    }

    static func lShapeWithFlowers(countH: Int, countV: Int, flowerCount: Int) -> [TilePlacement] {
        var tiles = lShape(countH: countH, countV: countV, originX: -CGFloat(countH/2)*sp, originY: -CGFloat(countV/2)*sp)
        let step = tiles.count / (flowerCount + 1)
        for k in 1...flowerCount {
            let idx = k * step
            if idx < tiles.count { tiles[idx] = TilePlacement(x: tiles[idx].x, y: tiles[idx].y, tileType: flowerTile((k%8)+1)) }
        }
        return tiles
    }

    static func ringWithFlower(count: Int, flowerCount: Int) -> [TilePlacement] {
        var tiles = ringShape(count: count)
        let step = count / (flowerCount + 1)
        for k in 1...flowerCount {
            let idx = k * step
            if idx < tiles.count { tiles[idx] = TilePlacement(x: tiles[idx].x, y: tiles[idx].y, tileType: flowerTile((k%8)+1)) }
        }
        return tiles
    }

    static func blindLineWithFlowers(lineCount: Int, flowerCount: Int) -> [TilePlacement] {
        var tiles = lineWithFlowers(lineCount: lineCount, flowerCount: flowerCount)
        return tiles.map { TilePlacement(x: $0.x, y: $0.y, tileType: $0.tileType, isFaceDown: true) }
    }

    static func crossWithFlowers(count: Int, flowerCount: Int) -> [TilePlacement] {
        var tiles = crossShape(count: count)
        let step = tiles.count / (flowerCount + 1)
        for k in 1...flowerCount {
            let idx = k * step
            if idx < tiles.count { tiles[idx] = TilePlacement(x: tiles[idx].x, y: tiles[idx].y, tileType: flowerTile((k%8)+1)) }
        }
        return tiles
    }

    static func spiralWithFlowers(count: Int, flowerCount: Int) -> [TilePlacement] {
        var tiles = spiralShape(count: count)
        let step = tiles.count / (flowerCount + 1)
        for k in 1...flowerCount {
            let idx = k * step
            if idx < tiles.count { tiles[idx] = TilePlacement(x: tiles[idx].x, y: tiles[idx].y, tileType: flowerTile((k%8)+1)) }
        }
        return tiles
    }

    static func doubleLineWithFlowers(count: Int, flowerCount: Int) -> [TilePlacement] {
        var tiles = doubleLine(countA: count/2, countB: count/2, withHonor: false)
        let step = tiles.count / (flowerCount + 1)
        for k in 1...flowerCount {
            let idx = k * step
            if idx < tiles.count { tiles[idx] = TilePlacement(x: tiles[idx].x, y: tiles[idx].y, tileType: flowerTile((k%8)+1)) }
        }
        return tiles
    }

    static func treeWithFlowers(count: Int, flowerCount: Int) -> [TilePlacement] {
        var tiles = buildTree(count: count)
        let step = tiles.count / (flowerCount + 1)
        for k in 1...flowerCount {
            let idx = k * step
            if idx < tiles.count { tiles[idx] = TilePlacement(x: tiles[idx].x, y: tiles[idx].y, tileType: flowerTile((k%8)+1)) }
        }
        return tiles
    }

    static func mirrorCrossWithFlowers(count: Int, flowerCount: Int) -> [TilePlacement] {
        var tiles = crossShape(count: count)
        tiles += tiles.map { TilePlacement(x: -$0.x, y: $0.y, tileType: $0.tileType) }
        let step = tiles.count / (flowerCount + 1)
        for k in 1...flowerCount {
            let idx = k * step
            if idx < tiles.count { tiles[idx] = TilePlacement(x: tiles[idx].x, y: tiles[idx].y, tileType: flowerTile((k%8)+1)) }
        }
        return tiles
    }
}

// MARK: - Mixed & Mega Pattern Generators
extension LevelDataProvider {

    static func pickMixed(index: Int, honorRatio: Double, flowerRatio: Double) -> TileType {
        let r = Double(index * 2654435761 % 100) / 100.0
        if r < flowerRatio { return flowerTile((index % 8) + 1) }
        if r < flowerRatio + honorRatio { return honorTile((index % 7) + 1) }
        return numberTile((index % 9) + 1, index % 3)
    }

    static func mixedLine(count: Int, honorRatio: Double, flowerRatio: Double) -> [TilePlacement] {
        let total = CGFloat(count-1)*sp
        return (0..<count).map { i in
            TilePlacement(x: -total/2 + CGFloat(i)*sp, y: 0, tileType: pickMixed(index: i, honorRatio: honorRatio, flowerRatio: flowerRatio))
        }
    }

    static func mixedL(countH: Int, countV: Int, honorRatio: Double, flowerRatio: Double) -> [TilePlacement] {
        var tiles = lShape(countH: countH, countV: countV, originX: -CGFloat(countH/2)*sp, originY: -CGFloat(countV/2)*sp)
        return tiles.enumerated().map { (i, t) in
            TilePlacement(x: t.x, y: t.y, tileType: pickMixed(index: i, honorRatio: honorRatio, flowerRatio: flowerRatio))
        }
    }

    static func mixedU(count: Int, honorRatio: Double, flowerRatio: Double) -> [TilePlacement] {
        let tiles = uShape(count: count)
        return tiles.enumerated().map { (i, t) in
            TilePlacement(x: t.x, y: t.y, tileType: pickMixed(index: i, honorRatio: honorRatio, flowerRatio: flowerRatio))
        }
    }

    static func mixedSpiral(count: Int, honorRatio: Double, flowerRatio: Double) -> [TilePlacement] {
        let tiles = spiralShape(count: count)
        return tiles.enumerated().map { (i, t) in
            TilePlacement(x: t.x, y: t.y, tileType: pickMixed(index: i, honorRatio: honorRatio, flowerRatio: flowerRatio))
        }
    }

    static func mixedRing(count: Int, honorRatio: Double, flowerRatio: Double) -> [TilePlacement] {
        let tiles = ringShape(count: count)
        return tiles.enumerated().map { (i, t) in
            TilePlacement(x: t.x, y: t.y, tileType: pickMixed(index: i, honorRatio: honorRatio, flowerRatio: flowerRatio))
        }
    }

    static func mixedTree(count: Int, honorRatio: Double, flowerRatio: Double) -> [TilePlacement] {
        let tiles = buildTree(count: count)
        return tiles.enumerated().map { (i, t) in
            TilePlacement(x: t.x, y: t.y, tileType: pickMixed(index: i, honorRatio: honorRatio, flowerRatio: flowerRatio))
        }
    }

    static func mixedCross(count: Int, honorRatio: Double, flowerRatio: Double) -> [TilePlacement] {
        let tiles = crossShape(count: count)
        return tiles.enumerated().map { (i, t) in
            TilePlacement(x: t.x, y: t.y, tileType: pickMixed(index: i, honorRatio: honorRatio, flowerRatio: flowerRatio))
        }
    }

    static func buildTree(count: Int) -> [TilePlacement] {
        var tiles: [TilePlacement] = []
        var remaining = count
        var level = 0
        var y: CGFloat = 0
        while remaining > 0 {
            let rowCount = min(remaining, 2 + level)
            let startX = -CGFloat(rowCount-1)*sp/2
            for i in 0..<rowCount {
                tiles.append(TilePlacement(x: startX + CGFloat(i)*sp, y: y, tileType: numberTile((tiles.count%9)+1, level%3)))
            }
            remaining -= rowCount
            level += 1
            y -= sp
        }
        return tiles
    }

    static func megaSpiral(count: Int) -> [TilePlacement] {
        let tiles = spiralShape(count: count)
        return tiles.enumerated().map { (i, t) in
            TilePlacement(x: t.x, y: t.y, tileType: pickMixed(index: i, honorRatio: 0.3, flowerRatio: 0.15))
        }
    }

    static func megaTree(count: Int) -> [TilePlacement] {
        let tiles = buildTree(count: count)
        return tiles.enumerated().map { (i, t) in
            TilePlacement(x: t.x, y: t.y, tileType: pickMixed(index: i, honorRatio: 0.3, flowerRatio: 0.15))
        }
    }

    static func megaRing(count: Int) -> [TilePlacement] {
        let tiles = ringShape(count: count)
        return tiles.enumerated().map { (i, t) in
            TilePlacement(x: t.x, y: t.y, tileType: pickMixed(index: i, honorRatio: 0.3, flowerRatio: 0.15))
        }
    }

    static func megaMirror(count: Int) -> [TilePlacement] {
        var half = buildTree(count: count/2)
        let mirror = half.map { TilePlacement(x: -$0.x, y: $0.y, tileType: pickMixed(index: Int($0.x), honorRatio: 0.25, flowerRatio: 0.12)) }
        return half + mirror
    }

    static func finalBoss(count: Int) -> [TilePlacement] {
        var tiles = megaSpiral(count: count/3)
        tiles += megaRing(count: count/3).map { TilePlacement(x: $0.x + 200, y: $0.y, tileType: $0.tileType) }
        tiles += megaTree(count: count - tiles.count)
        return tiles
    }
}
