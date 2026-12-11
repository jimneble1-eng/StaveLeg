import SwiftUI

/// Interest categories tailored to a 6–7-year-old Danish 1st grader.
enum WordCategory: String, CaseIterable, Codable, Identifiable {
    case skole
    case lego
    case pokemon
    case stikbold
    case basketball
    case fodbold
    case braetspil
    case jul
    case nisser
    case familie

    var id: String { rawValue }

    /// Danish label shown in the Parent Overview.
    var displayName: String {
        switch self {
        case .skole: return "Skole"
        case .lego: return "Lego"
        case .pokemon: return "Pokémon"
        case .stikbold: return "Stikbold"
        case .basketball: return "Basketball"
        case .fodbold: return "Fodbold"
        case .braetspil: return "Brætspil"
        case .jul: return "Jul"
        case .nisser: return "Nisser"
        case .familie: return "Familie"
        }
    }

    var badgeEmoji: String {
        switch self {
        case .skole: return "🏫"
        case .lego: return "🧱"
        case .pokemon: return "⚡️"
        case .stikbold: return "🏐"
        case .basketball: return "🏀"
        case .fodbold: return "⚽️"
        case .braetspil: return "🎲"
        case .jul: return "🎄"
        case .nisser: return "🧝"
        case .familie: return "👨‍👩‍👧‍👦"
        }
    }
}

/// Gradual difficulty tiers from phonetic 2–3 letter warm-up words to longer Danish compound words.
enum DifficultyTier: Int, CaseIterable, Codable, Comparable, Identifiable {
    case tier1 = 1
    case tier2 = 2
    case tier3 = 3
    case tier4 = 4

    var id: Int { rawValue }

    static func < (lhs: DifficultyTier, rhs: DifficultyTier) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    var next: DifficultyTier? {
        DifficultyTier(rawValue: rawValue + 1)
    }

    /// Danish title shown in the Parent Overview and accessibility labels.
    var title: String {
        "Niveau \(rawValue)"
    }

    var subtitle: String {
        switch self {
        case .tier1: return "Opvarmning · 2–4 bogstaver (lydrette)"
        case .tier2: return "Lette ord · 4–5 bogstaver"
        case .tier3: return "Mellemord · 6–8 bogstaver"
        case .tier4: return "Lange & sammensatte ord"
        }
    }

    /// Number of extra distractor letter tiles added for this tier.
    func distractorCount(forWordLength length: Int) -> Int {
        switch self {
        case .tier1:
            return 0
        case .tier2:
            return length <= 4 ? 1 : 2
        case .tier3:
            return length <= 6 ? 2 : 3
        case .tier4:
            // Keep the chunky tile tray comfortably scannable on iPhone portrait screens.
            return length >= 10 ? 2 : 3
        }
    }

    /// Accent color representing each tier visually for pre-readers.
    var accentColor: Color {
        switch self {
        case .tier1: return Color(red: 0.24, green: 0.74, blue: 0.45) // Fresh meadow green
        case .tier2: return Color(red: 0.20, green: 0.62, blue: 0.94) // Clear sky blue
        case .tier3: return Color(red: 0.96, green: 0.60, blue: 0.18) // Warm tangerine
        case .tier4: return Color(red: 0.60, green: 0.42, blue: 0.92) // Playful violet
        }
    }
}

/// Visual representation shown on the round card: either a clear emoji or an SF Symbol.
enum WordVisual: Hashable {
    case emoji(String)
    case sfSymbol(name: String, tint: Color)
}

/// A single Danish spelling word in the game.
struct WordItem: Identifiable, Hashable {
    /// Stable lowercase Danish identifier used for persisting mastery in UserDefaults.
    let id: String
    /// The target spelling word in Danish (lowercase in data, displayed uppercase for 1st graders).
    let word: String
    /// Large visual cue (emoji or SF Symbol) representing the word.
    let visual: WordVisual
    /// Difficulty tier (1–4).
    let tier: DifficultyTier
    /// Interest category.
    let category: WordCategory
    /// Optional pronunciation hint for `AVSpeechSynthesizer` (da-DK).
    /// Leave `nil` to speak `word` directly. Useful for loanwords or names (e.g. "pokébold").
    let spokenText: String?

    init(
        word: String,
        emoji: String,
        tier: DifficultyTier,
        category: WordCategory,
        spokenText: String? = nil
    ) {
        let normalized = word
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased(with: Locale(identifier: "da_DK"))
        self.id = normalized
        self.word = normalized
        self.visual = .emoji(emoji)
        self.tier = tier
        self.category = category
        self.spokenText = spokenText
    }

    init(
        word: String,
        sfSymbol: String,
        tint: Color = .blue,
        tier: DifficultyTier,
        category: WordCategory,
        spokenText: String? = nil
    ) {
        let normalized = word
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased(with: Locale(identifier: "da_DK"))
        self.id = normalized
        self.word = normalized
        self.visual = .sfSymbol(name: sfSymbol, tint: tint)
        self.tier = tier
        self.category = category
        self.spokenText = spokenText
    }

    /// Uppercase Danish characters (preserving Æ, Ø, Å) for clear 1st-grade tiles and slots.
    var uppercaseLetters: [Character] {
        Array(word.uppercased(with: Locale(identifier: "da_DK")))
    }

    /// Text sent to `AVSpeechSynthesizer` in Danish (`da-DK`).
    var textToSpeak: String {
        spokenText ?? word
    }
}
