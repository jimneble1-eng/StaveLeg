import Foundation
import Observation

/// Result returned when recording a completed word.
struct WordCompletionOutcome: Equatable {
    let newlyPromotedTier: DifficultyTier?
}

/// Automatically persists the child's tier, mastered words, and hint-review words in `UserDefaults`.
@MainActor
@Observable
final class ProgressStore {

    private static let storageKey = "dk.staveleg.playerProgress.v1"
    private static let maxRecentlyMasteredStored = 20

    private let userDefaults: UserDefaults
    private(set) var progress: PlayerProgress

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        self.progress = Self.load(from: userDefaults)
    }

    // MARK: - Recording Progress

    /// Updates word mastery / hint review status and saves immediately to `UserDefaults`.
    @discardableResult
    func recordWordCompleted(
        word: WordItem,
        usedHint: Bool,
        now: Date = Date()
    ) -> WordCompletionOutcome {
        var record = progress.wordRecords[word.id] ?? WordRecord(wordID: word.id)
        record.attempts += 1
        record.lastPracticedAt = now

        if usedHint {
            record.hintCount += 1
            record.needsReview = true
            // Hold off on using this word for confidence warm-ups until spelled cleanly again.
            progress.recentlyMasteredWordIDs.removeAll { $0 == word.id }
        } else {
            record.masteredWithoutHintCount += 1
            record.needsReview = false
            record.lastMasteredAt = now
            recordRecentlyMastered(word.id)
        }

        progress.wordRecords[word.id] = record
        progress.totalWordsCompleted += 1
        progress.lastSessionDate = now

        let promotedTier = evaluateTierPromotion()
        save()

        return WordCompletionOutcome(newlyPromotedTier: promotedTier)
    }

    /// Marks the current mini-session as finished and saves immediately.
    func markSessionCompleted(now: Date = Date()) {
        progress.completedSessions += 1
        progress.lastSessionDate = now
        save()
    }

    /// Allows parents to manually adjust the starting tier from the Parent Overview.
    func setCurrentTier(_ tier: DifficultyTier) {
        progress.currentTier = tier
        save()
    }

    /// Clears all saved progress and starts fresh from Tier 1.
    func resetProgress() {
        progress = .empty
        userDefaults.removeObject(forKey: Self.storageKey)
    }

    // MARK: - Queries & Thresholds

    /// Number of mastered words needed in a tier to advance smoothly to the next tier.
    /// Capped at 18 (~3–4 clean sessions) so large 60-word tiers still progress at a motivating pace.
    func masteryThreshold(for tier: DifficultyTier) -> Int {
        let count = WordBank.words(for: tier).count
        return min(18, max(1, Int(ceil(Double(count) * 0.75))))
    }

    /// Count of words in a given tier currently mastered without needing review.
    func masteredCount(in tier: DifficultyTier) -> Int {
        WordBank.words(for: tier).filter { word in
            progress.wordRecords[word.id]?.isMastered == true
        }.count
    }

    /// Words currently flagged for extra natural repetition because the child used a hint.
    var reviewWords: [WordItem] {
        progress.reviewWordIDs.compactMap { WordBank.word(forID: $0) }
    }

    /// Returns `true` if the child has at least one mastered word ready for a confidence warm-up.
    var hasWarmUpWordsAvailable: Bool {
        !warmUpCandidates.isEmpty
    }

    /// Most recently mastered valid words available for the 2-word confidence warm-up.
    var warmUpCandidates: [WordItem] {
        var result: [WordItem] = []
        var seen: Set<String> = []

        for id in progress.recentlyMasteredWordIDs {
            guard !seen.contains(id),
                  progress.wordRecords[id]?.isMastered == true,
                  let word = WordBank.word(forID: id) else { continue }
            result.append(word)
            seen.insert(id)
        }

        // Backfill from any other mastered words if needed.
        let fallbackIDs = progress.wordRecords.values
            .filter(\.isMastered)
            .sorted { ($0.lastMasteredAt ?? .distantPast) > ($1.lastMasteredAt ?? .distantPast) }
            .map(\.wordID)

        for id in fallbackIDs {
            guard !seen.contains(id), let word = WordBank.word(forID: id) else { continue }
            result.append(word)
            seen.insert(id)
        }

        return result
    }

    /// Returns `true` if enough time has elapsed (30+ minutes) that resuming from background
    /// should be treated as a brand-new session with a 2-word confidence warm-up.
    func shouldTreatAsNewSession(now: Date = Date(), idleInterval: TimeInterval = 30 * 60) -> Bool {
        guard let lastDate = progress.lastSessionDate else { return false }
        return now.timeIntervalSince(lastDate) >= idleInterval
    }

    // MARK: - Private Helpers

    private func recordRecentlyMastered(_ wordID: String) {
        progress.recentlyMasteredWordIDs.removeAll { $0 == wordID }
        progress.recentlyMasteredWordIDs.insert(wordID, at: 0)
        if progress.recentlyMasteredWordIDs.count > Self.maxRecentlyMasteredStored {
            progress.recentlyMasteredWordIDs = Array(
                progress.recentlyMasteredWordIDs.prefix(Self.maxRecentlyMasteredStored)
            )
        }
    }

    private func evaluateTierPromotion() -> DifficultyTier? {
        guard let nextTier = progress.currentTier.next else { return nil }
        let masteredInTier = masteredCount(in: progress.currentTier)
        let threshold = masteryThreshold(for: progress.currentTier)
        if masteredInTier >= threshold {
            progress.currentTier = nextTier
            return nextTier
        }
        return nil
    }

    private func save() {
        guard let encoded = try? JSONEncoder().encode(progress) else { return }
        userDefaults.set(encoded, forKey: Self.storageKey)
    }

    private static func load(from userDefaults: UserDefaults) -> PlayerProgress {
        guard let data = userDefaults.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode(PlayerProgress.self, from: data) else {
            return .empty
        }
        return decoded
    }
}
