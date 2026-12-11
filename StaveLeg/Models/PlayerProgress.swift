import Foundation

/// Per-word learning statistics stored locally in UserDefaults.
struct WordRecord: Codable, Hashable {
    let wordID: String
    var attempts: Int = 0
    /// Number of times the child spelled this word cleanly without using the hint button.
    var masteredWithoutHintCount: Int = 0
    /// Total number of hints used across all attempts on this word.
    var hintCount: Int = 0
    /// `true` when the child used a hint on their most recent attempt so it gets mixed back in naturally.
    var needsReview: Bool = false
    var lastPracticedAt: Date?
    var lastMasteredAt: Date?

    /// A word is considered mastered once spelled without a hint and not currently flagged for review.
    var isMastered: Bool {
        masteredWithoutHintCount > 0 && !needsReview
    }
}

/// Complete persisted state for seamless session continuity across app launches.
struct PlayerProgress: Codable, Equatable {
    var currentTier: DifficultyTier = .tier1
    var wordRecords: [String: WordRecord] = [:]
    var totalWordsCompleted: Int = 0
    var completedSessions: Int = 0
    /// Most-recently-mastered word IDs (newest first) used for the 2-word confidence warm-up.
    var recentlyMasteredWordIDs: [String] = []
    var lastSessionDate: Date?

    static let empty = PlayerProgress()

    var masteredWordCount: Int {
        wordRecords.values.filter { $0.isMastered && WordBank.word(forID: $0.wordID) != nil }.count
    }

    var reviewWordIDs: [String] {
        wordRecords.values
            .filter(\.needsReview)
            .sorted { ($0.lastPracticedAt ?? .distantPast) < ($1.lastPracticedAt ?? .distantPast) }
            .map(\.wordID)
    }

    func record(for wordID: String) -> WordRecord? {
        wordRecords[wordID]
    }
}
