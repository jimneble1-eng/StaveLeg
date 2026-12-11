import AVFoundation
import Foundation
import Observation

/// Speaks Danish words and praise phrases using iOS's native `AVSpeechSynthesizer` (`da-DK`).
/// No external audio files are required.
@MainActor
@Observable
final class SpeechManager: NSObject {

    /// `true` while the synthesizer is actively speaking (used to animate the speaker icon).
    private(set) var isSpeaking: Bool = false

    private let synthesizer = AVSpeechSynthesizer()
    private let danishVoice: AVSpeechSynthesisVoice?
    private var audioSessionConfigured = false

    override init() {
        self.danishVoice = Self.resolveBestDanishVoice()
        super.init()
        self.synthesizer.delegate = self
    }

    /// Speaks a target spelling word slowly and clearly in Danish.
    func speakWord(_ word: WordItem) {
        speak(
            text: word.textToSpeak,
            rate: 0.42,
            pitch: 1.03,
            interruptCurrent: true
        )
    }

    /// Speaks a cheerful Danish praise phrase after completing a word.
    func speakPraise(_ phrase: String) {
        speak(
            text: phrase,
            rate: 0.48,
            pitch: 1.08,
            interruptCurrent: true
        )
    }

    /// Speaks celebratory announcements (e.g. leveling up or finishing a round).
    func speakCelebration(_ phrase: String) {
        speak(
            text: phrase,
            rate: 0.46,
            pitch: 1.08,
            interruptCurrent: true
        )
    }

    /// Immediately stops any current Danish speech.
    func stop() {
        if synthesizer.isSpeaking || synthesizer.isPaused {
            synthesizer.stopSpeaking(at: .immediate)
        }
        isSpeaking = false
    }

    // MARK: - Private Helpers

    private func speak(
        text: String,
        rate: Float,
        pitch: Float,
        interruptCurrent: Bool
    ) {
        configureAudioSessionIfNeeded()

        if interruptCurrent, synthesizer.isSpeaking || synthesizer.isPaused {
            synthesizer.stopSpeaking(at: .immediate)
        }

        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = danishVoice ?? AVSpeechSynthesisVoice(language: "da-DK")
        utterance.rate = rate
        utterance.pitchMultiplier = pitch
        utterance.volume = 1.0
        utterance.preUtteranceDelay = 0.04

        isSpeaking = true
        synthesizer.speak(utterance)
    }

    /// Configures `AVAudioSession` for `.playback` so spoken words are audible even when
    /// the iPhone's physical Silent/Ring switch is toggled on.
    private func configureAudioSessionIfNeeded() {
        guard !audioSessionConfigured else { return }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
            try session.setActive(true)
            audioSessionConfigured = true
        } catch {
            // Speech synthesizer will still attempt playback with the default session.
        }
    }

    /// Prefers the highest-quality installed Danish (`da-DK`) voice (Premium > Enhanced > Default).
    private static func resolveBestDanishVoice() -> AVSpeechSynthesisVoice? {
        let danishVoices = AVSpeechSynthesisVoice.speechVoices().filter {
            $0.language.lowercased().hasPrefix("da")
        }

        let sorted = danishVoices.sorted { lhs, rhs in
            if lhs.quality != rhs.quality {
                return lhs.quality.rawValue > rhs.quality.rawValue
            }
            return lhs.language == "da-DK" && rhs.language != "da-DK"
        }

        return sorted.first ?? AVSpeechSynthesisVoice(language: "da-DK")
    }
}

// MARK: - AVSpeechSynthesizerDelegate

extension SpeechManager: AVSpeechSynthesizerDelegate {
    nonisolated func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer,
        didStart utterance: AVSpeechUtterance
    ) {
        Task { @MainActor [weak self] in
            self?.isSpeaking = true
        }
    }

    nonisolated func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer,
        didFinish utterance: AVSpeechUtterance
    ) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            if !self.synthesizer.isSpeaking {
                self.isSpeaking = false
            }
        }
    }

    nonisolated func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer,
        didCancel utterance: AVSpeechUtterance
    ) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            if !self.synthesizer.isSpeaking {
                self.isSpeaking = false
            }
        }
    }
}
