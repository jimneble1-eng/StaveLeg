import Foundation

/// Plans kid-friendly spelling sessions with:
/// 1. A 2-word confidence warm-up using recently mastered words at the start of each new session.
/// 2. Seamless continuation right where the child left off in their current tier.
/// 3. Periodic natural repetition of words the child previously needed hints on.
/// 4. Thoughtful Danish letter tile generation (including Æ, Ø, Å).
enum SessionPlanner {

    /// Number of words in one quick, rewarding sitting (shown on the top progress bar).
    static let defaultSessionLength = 6

    /// Maximum number of confidence warm-up words at the start of a returning session.
    static let warmUpWordCount = 2

    /// Builds a complete ordered session queue for the child.
    @MainActor
    static func buildSession(
        using store: ProgressStore,
        includeWarmUp: Bool,
        sessionLength: Int = defaultSessionLength
    ) -> [PlannedRound] {
        var rounds: [PlannedRound] = []
        var usedIDs: Set<String> = []

        // 1. Confidence warm-up (up to 2 recently mastered words) on new sessions.
        if includeWarmUp {
            let warmUpWords = Array(store.warmUpCandidates.prefix(warmUpWordCount))
            for word in warmUpWords {
                rounds.append(PlannedRound(word: word, kind: .warmUp))
                usedIDs.insert(word.id)
            }
        }

        // 2. Fill the remaining rounds seamlessly from currentTier progression + hint-review words.
        let remainingCount = max(0, sessionLength - rounds.count)
        let progressionRounds = buildProgressionRounds(
            count: remainingCount,
            progress: store.progress,
            excluding: usedIDs
        )
        rounds.append(contentsOf: progressionRounds)

        return rounds
    }

    /// Generates additional progression/review rounds (used e.g. right after leveling up mid-session
    /// so the remaining words in the current session smoothly reflect the new tier).
    static func buildProgressionRounds(
        count: Int,
        progress: PlayerProgress,
        excluding alreadyUsedIDs: Set<String>
    ) -> [PlannedRound] {
        guard count > 0 else { return [] }

        var result: [PlannedRound] = []
        var usedIDs = alreadyUsedIDs

        // Pool A: Words the child previously needed hints on (in current or earlier tiers), oldest first.
        var reviewQueue: [WordItem] = progress.reviewWordIDs
            .compactMap { WordBank.word(forID: $0) }
            .filter { $0.tier <= progress.currentTier && !usedIDs.contains($0.id) }

        // Pool B: Seamless continuation in the current tier.
        // Priority 1: Unseen words in gentle pedagogical order (picks up exactly where they left off).
        // Priority 2: Seen-but-unmastered words in this tier (oldest practiced first).
        // Priority 3: Mastered words in this tier (oldest practiced first) if the tier is already mastered.
        let currentTierWords = WordBank.words(for: progress.currentTier)

        let unseenInTier = currentTierWords.filter { word in
            !usedIDs.contains(word.id) && (progress.record(for: word.id)?.attempts ?? 0) == 0
        }

        let unmasteredSeenInTier = currentTierWords
            .filter { word in
                guard !usedIDs.contains(word.id),
                      let record = progress.record(for: word.id) else { return false }
                return record.attempts > 0 && !record.isMastered
            }
            .sorted {
                (progress.record(for: $0.id)?.lastPracticedAt ?? .distantPast)
                    < (progress.record(for: $1.id)?.lastPracticedAt ?? .distantPast)
            }

        let masteredInTier = currentTierWords
            .filter { word in
                !usedIDs.contains(word.id) && progress.record(for: word.id)?.isMastered == true
            }
            .sorted {
                (progress.record(for: $0.id)?.lastPracticedAt ?? .distantPast)
                    < (progress.record(for: $1.id)?.lastPracticedAt ?? .distantPast)
            }

        var progressionQueue = unseenInTier + unmasteredSeenInTier + masteredInTier

        // Fallback pool: any words from current or earlier tiers sorted by least recently practiced.
        let fallbackQueue = WordBank.allWords
            .filter { $0.tier <= progress.currentTier && !usedIDs.contains($0.id) }
            .sorted {
                (progress.record(for: $0.id)?.lastPracticedAt ?? .distantPast)
                    < (progress.record(for: $1.id)?.lastPracticedAt ?? .distantPast)
            }

        // Mix review words naturally at slot index 1 and 4 (every ~3rd word) when available.
        let reviewSlotIndices: Set<Int> = [1, 4]

        for slotIndex in 0..<count {
            if reviewSlotIndices.contains(slotIndex),
               let reviewWord = popNextAvailable(from: &reviewQueue, excluding: usedIDs) {
                result.append(PlannedRound(word: reviewWord, kind: .review))
                usedIDs.insert(reviewWord.id)
                continue
            }

            if let nextProgression = popNextAvailable(from: &progressionQueue, excluding: usedIDs) {
                let kind: RoundKind = progress.record(for: nextProgression.id)?.needsReview == true
                    ? .review
                    : .progression
                result.append(PlannedRound(word: nextProgression, kind: kind))
                usedIDs.insert(nextProgression.id)
                continue
            }

            if let reviewWord = popNextAvailable(from: &reviewQueue, excluding: usedIDs) {
                result.append(PlannedRound(word: reviewWord, kind: .review))
                usedIDs.insert(reviewWord.id)
                continue
            }

            if let fallbackWord = fallbackQueue.first(where: { !usedIDs.contains($0.id) }) {
                result.append(PlannedRound(word: fallbackWord, kind: .progression))
                usedIDs.insert(fallbackWord.id)
            }
        }

        return result
    }

    // MARK: - Tile Tray Generation

    /// Generates shuffled letter tiles for a word:
    /// - Tier 1: exact letters only (0 distractors).
    /// - Tiers 2–4: exact letters + age-appropriate Danish distractor letters (including Æ, Ø, Å).
    static func generateTiles(for word: WordItem) -> [LetterTile] {
        let targetLetters = word.uppercaseLetters
        var tiles = targetLetters.map { LetterTile(letter: $0, isDistractor: false) }

        let distractorCount = word.tier.distractorCount(forWordLength: targetLetters.count)
        if distractorCount > 0 {
            let distractors = chooseDanishDistractors(
                count: distractorCount,
                excluding: Set(targetLetters),
                tier: word.tier
            )
            tiles.append(contentsOf: distractors.map { LetterTile(letter: $0, isDistractor: true) })
        }

        return shuffledAvoidingExactOrder(tiles, targetLetters: targetLetters)
    }

    // MARK: - Private Helpers

    private static func popNextAvailable(
        from queue: inout [WordItem],
        excluding usedIDs: Set<String>
    ) -> WordItem? {
        while !queue.isEmpty {
            let candidate = queue.removeFirst()
            if !usedIDs.contains(candidate.id) {
                return candidate
            }
        }
        return nil
    }

    private static func chooseDanishDistractors(
        count: Int,
        excluding wordLetters: Set<Character>,
        tier: DifficultyTier
    ) -> [Character] {
        var chosen: [Character] = []
        var excluded = wordLetters

        // Naturally mix in Danish special vowels (Æ, Ø, Å) when relevant or occasionally in higher tiers.
        let vowelTriggerLetters: Set<Character> = ["A", "E", "O", "Æ", "Ø", "Å"]
        let shouldConsiderSpecialLetter = !wordLetters.isDisjoint(with: vowelTriggerLetters)
            && (tier >= .tier3 || Double.random(in: 0...1) < 0.35)

        if shouldConsiderSpecialLetter && chosen.count < count {
            let availableSpecials = WordBank.danishSpecialLetters.filter { !excluded.contains($0) }
            if let special = availableSpecials.randomElement() {
                chosen.append(special)
                excluded.insert(special)
            }
        }

        // Include one regular Danish vowel if we still need distractors and haven't picked a vowel yet.
        if chosen.isEmpty && chosen.count < count {
            let availableVowels = WordBank.danishVowels.filter { !excluded.contains($0) }
            if let vowel = availableVowels.randomElement() {
                chosen.append(vowel)
                excluded.insert(vowel)
            }
        }

        // Fill remaining distractor slots with common Danish consonants.
        var availableConsonants = WordBank.danishConsonants
            .filter { !excluded.contains($0) }
            .shuffled()

        while chosen.count < count, let consonant = availableConsonants.popLast() {
            chosen.append(consonant)
            excluded.insert(consonant)
        }

        // Final safety fallback across all Danish letters.
        if chosen.count < count {
            let remaining = (WordBank.danishVowels + WordBank.danishConsonants)
                .filter { !excluded.contains($0) }
                .shuffled()
            for letter in remaining where chosen.count < count {
                chosen.append(letter)
            }
        }

        return chosen
    }

    /// Shuffles tiles while ensuring they don't accidentally appear in the exact spelled order.
    private static func shuffledAvoidingExactOrder(
        _ tiles: [LetterTile],
        targetLetters: [Character]
    ) -> [LetterTile] {
        guard tiles.count >= 2 else { return tiles }
        let hasDistinctLetters = Set(tiles.map(\.letter)).count > 1
        guard hasDistinctLetters else { return tiles }

        var shuffled = tiles.shuffled()
        var attempts = 0

        while attempts < 12 && startsWithTargetOrder(shuffled, targetLetters: targetLetters) {
            shuffled = tiles.shuffled()
            attempts += 1
        }

        // Guaranteed deterministic fallback for 2-letter words like "IS".
        if startsWithTargetOrder(shuffled, targetLetters: targetLetters) {
            if let swapIndex = shuffled.indices.first(where: { shuffled[$0].letter != shuffled[0].letter }) {
                shuffled.swapAt(0, swapIndex)
            }
        }

        return shuffled
    }

    private static func startsWithTargetOrder(
        _ tiles: [LetterTile],
        targetLetters: [Character]
    ) -> Bool {
        guard tiles.count >= targetLetters.count else { return false }
        for (index, expected) in targetLetters.enumerated() {
            if tiles[index].letter != expected {
                return false
            }
        }
        return true
    }
}
