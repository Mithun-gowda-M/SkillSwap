import AVFoundation
import Observation

@MainActor
@Observable
final class SpeechCoach: NSObject, AVSpeechSynthesizerDelegate {
    private let synthesizer = AVSpeechSynthesizer()
    var activeCardId: UUID? = nil

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func toggleSpeak(text: String, skillName: String, cardId: UUID) {
        if activeCardId == cardId && synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
            activeCardId = nil
            return
        }

        synthesizer.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: languageCode(for: skillName))
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.92
        activeCardId = cardId
        synthesizer.speak(utterance)
    }

    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
        activeCardId = nil
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.activeCardId = nil
        }
    }

    private func languageCode(for skillName: String) -> String {
        let lower = skillName.lowercased()
        if lower.contains("spanish") { return "es-ES" }
        if lower.contains("japanese") { return "ja-JP" }
        if lower.contains("french") { return "fr-FR" }
        return "en-US"
    }
}
