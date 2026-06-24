import UIKit

class HapticManager {
    static let shared = HapticManager()

    private var enabled: Bool = true
    private let selectionFeedback = UISelectionFeedbackGenerator()
    private let impactLight = UIImpactFeedbackGenerator(style: .light)
    private let impactMedium = UIImpactFeedbackGenerator(style: .medium)
    private let impactHeavy = UIImpactFeedbackGenerator(style: .heavy)
    private let notificationFeedback = UINotificationFeedbackGenerator()

    private var chainCollisionCount = 0

    private init() {
        selectionFeedback.prepare()
        impactLight.prepare()
        impactMedium.prepare()
        impactHeavy.prepare()
        notificationFeedback.prepare()
    }

    var isEnabled: Bool {
        get { enabled }
        set { enabled = newValue }
    }

    func tileSelected() {
        guard enabled else { return }
        selectionFeedback.selectionChanged()
    }

    func tilePushed() {
        guard enabled else { return }
        impactMedium.impactOccurred()
    }

    func chainCollision() {
        guard enabled else { return }
        chainCollisionCount += 1
        if chainCollisionCount % 3 == 0 {
            impactLight.impactOccurred()
        }
    }

    func flowerExplosion() {
        guard enabled else { return }
        impactHeavy.impactOccurred()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
            self?.impactHeavy.impactOccurred()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
            self?.impactMedium.impactOccurred()
        }
    }

    func allFallen() {
        guard enabled else { return }
        notificationFeedback.notificationOccurred(.success)
    }

    func resetChainCount() {
        chainCollisionCount = 0
    }
}
