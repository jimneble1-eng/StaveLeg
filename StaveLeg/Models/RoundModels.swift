import Foundation

/// A single chunky tappable letter tile displayed in the tray below the slots.
struct LetterTile: Identifiable, Hashable {
    let id: UUID
    /// Uppercase Danish letter (including Æ, Ø, Å).
    let letter: Character
    /// Indicates whether this tile is an extra distractor (never shown visually to the child).
    let isDistractor: Bool
    /// `true` once the tile has been placed into a slot.
    var isUsed: Bool = false

    init(id: UUID = UUID(), letter: Character, isDistractor: Bool, isUsed: Bool = false) {
        self.id = id
        self.letter = letter
        self.isDistractor = isDistractor
        self.isUsed = isUsed
    }

    var displayText: String {
        String(letter)
    }
}

/// Explains why a word was picked for the current round (useful for warm-up pacing and Parent Overview).
enum RoundKind: Equatable {
    /// Quick confidence warm-up word from recently mastered words at the start of a new session.
    case warmUp
    /// Core progression word from the player's current tier.
    case progression
    /// Spaced repetition word that the player previously needed a hint on.
    case review
}

/// One planned round in a session queue.
struct PlannedRound: Identifiable, Equatable {
    let id: UUID
    let word: WordItem
    let kind: RoundKind

    init(id: UUID = UUID(), word: WordItem, kind: RoundKind) {
        self.id = id
        self.word = word
        self.kind = kind
    }
}

/// Cheerful Danish praise phrases spoken aloud and flashed briefly when a word is completed.
enum DanishPraise {
    static let wordCompleted: [String] = [
        "Flot!",
        "Sådan!",
        "Sejt!",
        "Super!",
        "Mega godt!",
        "Hurra!",
        "Godt klaret!",
        "Fantastisk!"
    ]

    static let tierUpSpeech = "Hurra! Du kom på et nyt niveau!"
    static let sessionCompleteSpeech = "Sådan! Du klarede hele runden!"

    static func randomWordPraise(excluding previous: String? = nil) -> String {
        let candidates = wordCompleted.filter { $0 != previous }
        return candidates.randomElement() ?? "Flot!"
    }
}
