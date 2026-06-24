import Foundation
import CoreGraphics

// ReplayFrame stores a snapshot for one frame
struct ReplayFrame: Codable {
    let tileIndex: Int
    let x: CGFloat
    let y: CGFloat
    let rotation: CGFloat
}

struct ReplayRecord: Codable {
    let levelID: Int
    let moves: Int
    let frames: [[ReplayFrame]]  // one array of frames per timestep
    let pushIndices: [Int]        // tile indices that were pushed
    let pushDirections: [CGFloat] // +1 or -1 per push
    let totalChain: Int
}

class ReplaySystem {
    static let shared = ReplaySystem()

    private var recording: Bool = false
    private var currentFrames: [[ReplayFrame]] = []
    private var pushIndices: [Int] = []
    private var pushDirections: [CGFloat] = []
    private var currentMoves: Int = 0
    private var currentChain: Int = 0

    private init() {}

    func startRecording() {
        recording = true
        currentFrames = []
        pushIndices = []
        pushDirections = []
        currentMoves = 0
        currentChain = 0
    }

    func recordPush(tileIndex: Int, direction: CGFloat) {
        guard recording else { return }
        pushIndices.append(tileIndex)
        pushDirections.append(direction)
        currentMoves += 1
    }

    func recordFrame(tiles: [(index: Int, x: CGFloat, y: CGFloat, rotation: CGFloat)]) {
        guard recording else { return }
        let frames = tiles.map { ReplayFrame(tileIndex: $0.index, x: $0.x, y: $0.y, rotation: $0.rotation) }
        currentFrames.append(frames)
    }

    func recordChain() {
        currentChain += 1
    }

    func finishRecording(levelID: Int) -> ReplayRecord {
        recording = false
        return ReplayRecord(
            levelID: levelID,
            moves: currentMoves,
            frames: currentFrames,
            pushIndices: pushIndices,
            pushDirections: pushDirections,
            totalChain: currentChain
        )
    }

    func saveReplay(_ record: ReplayRecord) {
        guard record.moves <= (loadBestReplay(levelID: record.levelID)?.moves ?? Int.max) else { return }
        if let data = try? JSONEncoder().encode(record) {
            UserDefaults.standard.set(data, forKey: "replay_\(record.levelID)")
        }
    }

    func loadBestReplay(levelID: Int) -> ReplayRecord? {
        guard let data = UserDefaults.standard.data(forKey: "replay_\(levelID)"),
              let record = try? JSONDecoder().decode(ReplayRecord.self, from: data) else { return nil }
        return record
    }
}
