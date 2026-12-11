import Foundation
import Observation
import SwiftUI

/// Top-level navigation destinations in StaveLeg.
enum AppScreen: Equatable {
    case home
    case playing
    case sessionComplete
}

/// Coordinates gameplay, Danish speech playback, gentle feedback, hints, and session continuity.
@MainActor
@Observable
final class GameViewModel {

    // MARK: - Dependencies

    let speechManager: SpeechManager
    let progressStore: ProgressStore

    // MARK: - Navigation & Session State

    var screen: AppScreen = .home
    private(set) var sessionRounds: [PlannedRound] = []
    private(set) var currentRoundIndex: Int = 0
    private(set) var completedCountInSession: Int = 0
    private(set) var sessionHadTierUp: DifficultyTier? = nil

    /// Ensures the first session after launching (or after 30+ min away) begins with a
    /// 2-word confidence warm-up, while immediate back-to-back rounds keep flowing smoothly.
    private var hasCompletedLaunchWarmUp: Bool = false

    // MARK: - Current Round State

    private(set) var placedLetters: [Character?] = []
    private(set) var tiles: [LetterTile] = []
    private(set) var usedHintInCurrentRound: Bool = false
    private(set) var hintedTileID: UUID? = nil
    private(set) var hintedSlotIndex: Int? = nil

    /// Per-tile animation counters driving the gentle horizontal wrong-tap wiggle.
    private(set) var wiggleCounts: [UUID: CGFloat] = [:]
    /// Temporarily tints a gently-wiggling tile with warm honey (never harsh red).
    private(set) var softFlashTileID: UUID? = nil

    // MARK: - Celebration & Haptics Triggers

    private(set) var isCelebratingWord: Bool = false
    private(set) var celebrationPraise: String = ""
    private(set) var newlyPromotedTier: DifficultyTier? = nil
    private(set) var celebrationTrigger: Int = 0
    private(set) var correctTapTrigger: Int = 0
    private(set) var gentleWiggleTrigger: Int = 0
    private(set) var hintTapTrigger: Int = 0

    // MARK: - Private Tasks

    private var autoAdvanceTask: Task<Void, Never>?
    private var speakDelayTask: Task<Void, Never>?
    private var flashClearTask: Task<Void, Never>?
    private var lastPraisePhrase: String?

    init(
        speechManager: SpeechManager? = nil,
        progressStore: ProgressStore? = nil
    ) {
        self.speechManager = speechManager ?? SpeechManager()
        self.progressStore = progressStore ?? ProgressStore()
    }

    // MARK: - Computed Helpers

    var currentRound: PlannedRound? {
        guard sessionRounds.indices.contains(currentRoundIndex) else { return nil }
        return sessionRounds[currentRoundIndex]
    }

    var currentWord: WordItem? {
        currentRound?.word
    }

    var activeSlotIndex: Int? {
        placedLetters.firstIndex(where: { $0 == nil })
    }

    var totalRoundsInSession: Int {
        max(1, sessionRounds.count)
    }

    /// `true` when the child has already requested a highlight hint for the current slot,
    /// so a second tap on the lightbulb fills the letter right in.
    var isHintActiveForCurrentSlot: Bool {
        guard let activeSlotIndex else { return false }
        return hintedSlotIndex == activeSlotIndex && hintedTileID != nil
    }

    // MARK: - Session Lifecycle

    /// Starts a new 6-word spelling session.
    /// Returning players begin with a 2-word confidence warm-up, then continue right where they left off.
    func startSession() {
        cancelPendingTasks()
        speechManager.stop()

        let shouldWarmUp = !hasCompletedLaunchWarmUp && progressStore.hasWarmUpWordsAvailable
        let planned = SessionPlanner.buildSession(
            using: progressStore,
            includeWarmUp: shouldWarmUp
        )

        sessionRounds = planned
        currentRoundIndex = 0
        completedCountInSession = 0
        sessionHadTierUp = nil
        screen = .playing

        prepareCurrentRound(speakAutomatically: true)
    }

    /// Returns to the icon-driven home screen. Progress for every completed word is already saved.
    func returnHome() {
        cancelPendingTasks()
        speechManager.stop()
        screen = .home
    }

    /// Called when the app returns to the foreground so returning later triggers a fresh warm-up.
    func handleAppDidBecomeActive() {
        if screen == .home && progressStore.shouldTreatAsNewSession() {
            hasCompletedLaunchWarmUp = false
        }
    }

    // MARK: - Gameplay Interactions

    /// Speaks the current target word aloud in Danish (`da-DK`).
    func repeatCurrentWord() {
        guard let word = currentWord else { return }
        speakDelayTask?.cancel()
        speechManager.speakWord(word)
    }

    /// Handles tapping a chunky letter tile below the slots.
    func tapTile(_ tile: LetterTile) {
        guard !isCelebratingWord,
              !tile.isUsed,
              let word = currentWord,
              let targetSlot = activeSlotIndex else { return }

        let expectedLetters = word.uppercaseLetters
        guard expectedLetters.indices.contains(targetSlot) else { return }

        if tile.letter == expectedLetters[targetSlot] {
            placeTile(tile, at: targetSlot)
        } else {
            triggerGentleWiggle(for: tile)
        }
    }

    /// Lightbulb hint scaffolding:
    /// - 1st tap for the active slot: highlights and gently bounces a matching letter tile below.
    /// - 2nd tap for the same slot: automatically places the next correct letter into the slot.
    func requestHint() {
        guard !isCelebratingWord,
              let word = currentWord,
              let targetSlot = activeSlotIndex else { return }

        let expectedLetters = word.uppercaseLetters
        guard expectedLetters.indices.contains(targetSlot) else { return }

        let expectedChar = expectedLetters[targetSlot]
        guard let matchingTile = tiles.first(where: { !$0.isUsed && $0.letter == expectedChar }) else {
            return
        }

        usedHintInCurrentRound = true
        hintTapTrigger += 1

        if hintedSlotIndex == targetSlot, hintedTileID != nil {
            // Second tap on the same slot: fill in the letter automatically so the child never gets stuck.
            placeTile(matchingTile, at: targetSlot)
        } else {
            // First tap: highlight the matching tile so the child gets to tap it themselves!
            withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                hintedSlotIndex = targetSlot
                hintedTileID = matchingTile.id
            }
        }
    }

    /// Moves immediately to the next word (either via auto-advance or tapping the Next button).
    func advanceToNextRound() {
        autoAdvanceTask?.cancel()
        autoAdvanceTask = nil

        guard isCelebratingWord else { return }

        if currentRoundIndex + 1 < sessionRounds.count {
            currentRoundIndex += 1
            prepareCurrentRound(speakAutomatically: true)
        } else {
            hasCompletedLaunchWarmUp = true
            progressStore.markSessionCompleted()
            isCelebratingWord = false
            newlyPromotedTier = nil
            withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                screen = .sessionComplete
            }
            speechManager.speakCelebration(DanishPraise.sessionCompleteSpeech)
        }
    }

    // MARK: - Parent Overview Actions

    func parentSetTier(_ tier: DifficultyTier) {
        progressStore.setCurrentTier(tier)
    }

    func parentResetProgress() {
        cancelPendingTasks()
        speechManager.stop()
        progressStore.resetProgress()
        hasCompletedLaunchWarmUp = false
        screen = .home
    }

    // MARK: - Private Round Logic

    private func prepareCurrentRound(speakAutomatically: Bool) {
        guard let word = currentWord else {
            screen = .home
            return
        }

        autoAdvanceTask?.cancel()
        flashClearTask?.cancel()

        withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
            placedLetters = Array(repeating: nil, count: word.uppercaseLetters.count)
            tiles = SessionPlanner.generateTiles(for: word)
            usedHintInCurrentRound = false
            hintedTileID = nil
            hintedSlotIndex = nil
            wiggleCounts = [:]
            softFlashTileID = nil
            isCelebratingWord = false
            celebrationPraise = ""
            newlyPromotedTier = nil
        }

        if speakAutomatically {
            speakDelayTask?.cancel()
            speakDelayTask = Task { [weak self] in
                try? await Task.sleep(for: .milliseconds(260))
                guard !Task.isCancelled, let self, let activeWord = self.currentWord else { return }
                self.speechManager.speakWord(activeWord)
            }
        }
    }

    private func placeTile(_ tile: LetterTile, at slotIndex: Int) {
        guard let tileIndex = tiles.firstIndex(where: { $0.id == tile.id }) else { return }

        withAnimation(.spring(response: 0.32, dampingFraction: 0.62)) {
            tiles[tileIndex].isUsed = true
            placedLetters[slotIndex] = tile.letter
            hintedTileID = nil
            hintedSlotIndex = nil
        }

        correctTapTrigger += 1

        if !placedLetters.contains(nil) {
            handleWordCompleted()
        }
    }

    private func triggerGentleWiggle(for tile: LetterTile) {
        gentleWiggleTrigger += 1
        softFlashTileID = tile.id

        withAnimation(.easeInOut(duration: 0.36)) {
            wiggleCounts[tile.id, default: 0] += 1
        }

        flashClearTask?.cancel()
        flashClearTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(360))
            guard !Task.isCancelled, let self else { return }
            withAnimation(.easeOut(duration: 0.18)) {
                if self.softFlashTileID == tile.id {
                    self.softFlashTileID = nil
                }
            }
        }
    }

    private func handleWordCompleted() {
        guard let word = currentWord else { return }

        let outcome = progressStore.recordWordCompleted(
            word: word,
            usedHint: usedHintInCurrentRound
        )

        completedCountInSession = currentRoundIndex + 1

        // Once the child finishes their launch warm-up words, don't repeat warm-up back-to-back in the same launch.
        if currentRound?.kind == .warmUp {
            let nextIsWarmUp = sessionRounds.indices.contains(currentRoundIndex + 1)
                && sessionRounds[currentRoundIndex + 1].kind == .warmUp
            if !nextIsWarmUp {
                hasCompletedLaunchWarmUp = true
            }
        }

        if let promotedTier = outcome.newlyPromotedTier {
            newlyPromotedTier = promotedTier
            sessionHadTierUp = promotedTier
            celebrationPraise = "Nyt niveau!"
            refreshRemainingSessionAfterTierUp()
            speechManager.speakCelebration(DanishPraise.tierUpSpeech)
        } else {
            let phrase = DanishPraise.randomWordPraise(excluding: lastPraisePhrase)
            lastPraisePhrase = phrase
            celebrationPraise = phrase
            speechManager.speakPraise(phrase)
        }

        withAnimation(.spring(response: 0.42, dampingFraction: 0.68)) {
            isCelebratingWord = true
            celebrationTrigger += 1
        }

        let waitDuration: Duration = (outcome.newlyPromotedTier != nil)
            ? .milliseconds(2800)
            : .milliseconds(2200)

        autoAdvanceTask?.cancel()
        autoAdvanceTask = Task { [weak self] in
            try? await Task.sleep(for: waitDuration)
            guard !Task.isCancelled, let self else { return }
            self.advanceToNextRound()
        }
    }

    /// When the child levels up mid-session, smoothly updates upcoming rounds to reflect the new tier.
    private func refreshRemainingSessionAfterTierUp() {
        let remainingSlots = sessionRounds.count - (currentRoundIndex + 1)
        guard remainingSlots > 0 else { return }

        let completedWordIDs = Set(sessionRounds.prefix(currentRoundIndex + 1).map(\.word.id))
        let updatedTail = SessionPlanner.buildProgressionRounds(
            count: remainingSlots,
            progress: progressStore.progress,
            excluding: completedWordIDs
        )

        guard !updatedTail.isEmpty else { return }
        sessionRounds = Array(sessionRounds.prefix(currentRoundIndex + 1)) + updatedTail
    }

    private func cancelPendingTasks() {
        autoAdvanceTask?.cancel()
        autoAdvanceTask = nil
        speakDelayTask?.cancel()
        speakDelayTask = nil
        flashClearTask?.cancel()
        flashClearTask = nil
    }
}
