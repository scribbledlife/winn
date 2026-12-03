import AudioToolbox
import UIKit

@MainActor
final class HapticsManager {
    static let shared = HapticsManager()

    private let lightGen = UIImpactFeedbackGenerator(style: .light)
    private let mediumGen = UIImpactFeedbackGenerator(style: .medium)
    private let rigidGen = UIImpactFeedbackGenerator(style: .rigid)
    private let notifyGen = UINotificationFeedbackGenerator()

    private init() {
        prepareAll()
    }

    func prepareAll() {
        lightGen.prepare()
        mediumGen.prepare()
        rigidGen.prepare()
        notifyGen.prepare()
    }

    func light(sound: Bool = true) {
        lightGen.impactOccurred(intensity: 0.75)
        lightGen.prepare()
        if sound { AudioServicesPlaySystemSound(1104) }
    }

    func medium(sound: Bool = true) {
        mediumGen.impactOccurred(intensity: 0.9)
        mediumGen.prepare()
        if sound { AudioServicesPlaySystemSound(1104) }
    }

    func rigid(sound: Bool = true) {
        rigidGen.impactOccurred(intensity: 1.0)
        rigidGen.prepare()
        if sound { AudioServicesPlaySystemSound(1105) }
    }

    func success(sound: Bool = true) {
        notifyGen.notificationOccurred(.success)
        notifyGen.prepare()
        if sound { AudioServicesPlaySystemSound(1105) }
    }

    func warning(sound: Bool = true) {
        notifyGen.notificationOccurred(.warning)
        notifyGen.prepare()
        if sound { AudioServicesPlaySystemSound(1057) }
    }
}
