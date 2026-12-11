import SwiftUI

/// Central Danish word database for StaveLeg.
///
/// HOW TO ADD OR EDIT WORDS:
/// 1. Pick the appropriate tier (`tier1`–`tier4`) below.
/// 2. Add a `WordItem(word: "...", emoji: "...", tier: .tierX, category: .xxx)` entry.
///    - Words are stored in lowercase and automatically shown in uppercase (with Æ, Ø, Å).
///    - You can also use an SF Symbol instead of an emoji:
///      `WordItem(word: "bold", sfSymbol: "soccerball", tint: .green, tier: .tier2, category: .fodbold)`
///    - Optional `spokenText` lets you fine-tune how iOS's Danish voice (`da-DK`) pronounces
///      loanwords or names (e.g. `spokenText: "pokébold"` for `"pokebold"`).
/// 3. Keep words within each tier ordered roughly from easiest to trickiest.
enum WordBank {

    /// Full ordered list of all words across all tiers.
    static let allWords: [WordItem] = tier1 + tier2 + tier3 + tier4

    /// Quick lookup by word ID (normalized lowercase Danish word).
    static let wordsByID: [String: WordItem] = Dictionary(
        uniqueKeysWithValues: allWords.map { ($0.id, $0) }
    )

    /// Returns all words belonging to a specific difficulty tier in pedagogical order.
    static func words(for tier: DifficultyTier) -> [WordItem] {
        switch tier {
        case .tier1: return tier1
        case .tier2: return tier2
        case .tier3: return tier3
        case .tier4: return tier4
        }
    }

    static func word(forID id: String) -> WordItem? {
        wordsByID[id]
    }

    // MARK: - Tier 1: Warm-up (2–3 letters + "spil", phonetic/lydrette, 0 distractors)

    /// Starts very easy with short, phonetic Danish words and zero distractor tiles.
    static let tier1: [WordItem] = [
        WordItem(word: "is",   emoji: "🍦", tier: .tier1, category: .familie),
        WordItem(word: "mor",  emoji: "👩", tier: .tier1, category: .familie),
        WordItem(word: "far",  emoji: "👨", tier: .tier1, category: .familie),
        WordItem(word: "jul",  emoji: "🎄", tier: .tier1, category: .jul),
        WordItem(word: "mål",  emoji: "🥅", tier: .tier1, category: .fodbold),
        WordItem(word: "sne",  emoji: "❄️", tier: .tier1, category: .jul),
        WordItem(word: "kat",  emoji: "🐱", tier: .tier1, category: .familie),
        WordItem(word: "bil",  emoji: "🚗", tier: .tier1, category: .lego),
        WordItem(word: "bog",  emoji: "📖", tier: .tier1, category: .skole),
        WordItem(word: "hus",  emoji: "🏠", tier: .tier1, category: .lego),
        WordItem(word: "sol",  emoji: "☀️", tier: .tier1, category: .skole),
        WordItem(word: "lys",  emoji: "🕯️", tier: .tier1, category: .jul),
        WordItem(word: "spil", emoji: "🎮", tier: .tier1, category: .braetspil)
    ]

    // MARK: - Tier 2: Simple 4–5 letter words (1–2 distractor letters)

    /// Everyday words across Lego, school, sports, board games, Christmas, elves, and family.
    static let tier2: [WordItem] = [
        WordItem(word: "lego",  emoji: "🧱", tier: .tier2, category: .lego),
        WordItem(word: "bold",  emoji: "⚽️", tier: .tier2, category: .fodbold),
        WordItem(word: "kort",  emoji: "🃏", tier: .tier2, category: .pokemon),
        WordItem(word: "hold",  emoji: "🏅", tier: .tier2, category: .stikbold),
        WordItem(word: "kurv",  emoji: "🧺", tier: .tier2, category: .basketball),
        WordItem(word: "gave",  emoji: "🎁", tier: .tier2, category: .jul),
        WordItem(word: "bror",  emoji: "👦", tier: .tier2, category: .familie),
        WordItem(word: "gran",  emoji: "🌲", tier: .tier2, category: .jul),
        WordItem(word: "brik",  emoji: "♟️", tier: .tier2, category: .braetspil),
        WordItem(word: "grød",  emoji: "🥣", tier: .tier2, category: .nisser),
        WordItem(word: "bane",  emoji: "🏟️", tier: .tier2, category: .fodbold),
        WordItem(word: "skole", emoji: "🏫", tier: .tier2, category: .skole),
        WordItem(word: "nisse", emoji: "🧝", tier: .tier2, category: .nisser),
        WordItem(word: "klods", emoji: "🟧", tier: .tier2, category: .lego),
        WordItem(word: "kaste", emoji: "🤾", tier: .tier2, category: .stikbold),
        WordItem(word: "vinde", emoji: "🏆", tier: .tier2, category: .braetspil)
    ]

    // MARK: - Tier 3: Medium 6–7 letter words + julemand & eevee (2–3 distractor letters)

    /// Slightly longer words and fun favorites like Pokémon characters and family members.
    static let tier3: [WordItem] = [
        WordItem(word: "eevee",    emoji: "🦊",   tier: .tier3, category: .pokemon, spokenText: "i-vi"),
        WordItem(word: "søster",   emoji: "👧",   tier: .tier3, category: .familie),
        WordItem(word: "mormor",   emoji: "👵",   tier: .tier3, category: .familie),
        WordItem(word: "farfar",   emoji: "👴",   tier: .tier3, category: .familie),
        WordItem(word: "blyant",   emoji: "✏️",   tier: .tier3, category: .skole),
        WordItem(word: "drible",   emoji: "⛹️",   tier: .tier3, category: .basketball),
        WordItem(word: "støvle",   emoji: "🥾",   tier: .tier3, category: .fodbold),
        WordItem(word: "nisser",   emoji: "🧝‍♂️", tier: .tier3, category: .nisser),
        WordItem(word: "fodbold",  emoji: "⚽️",   tier: .tier3, category: .fodbold),
        WordItem(word: "familie",  emoji: "👨‍👩‍👧‍👦", tier: .tier3, category: .familie),
        WordItem(word: "terning",  emoji: "🎲",   tier: .tier3, category: .braetspil),
        WordItem(word: "brikker",  emoji: "♟️",   tier: .tier3, category: .braetspil),
        WordItem(word: "pikachu",  emoji: "⚡️🐭", tier: .tier3, category: .pokemon),
        WordItem(word: "pokemon",  emoji: "🃏⚡️", tier: .tier3, category: .pokemon, spokenText: "pokémon"),
        WordItem(word: "julelys",  emoji: "🕯️✨", tier: .tier3, category: .jul),
        WordItem(word: "julemand", emoji: "🎅",   tier: .tier3, category: .jul)
    ]

    // MARK: - Tier 4: Longer & compound words (2–3 distractor letters)

    /// Classic Danish compound words and longer favorites for confident 1st-grade spellers.
    static let tier4: [WordItem] = [
        WordItem(word: "juletræ",    emoji: "🎄",   tier: .tier4, category: .jul),
        WordItem(word: "målmand",    emoji: "🧤",   tier: .tier4, category: .fodbold),
        WordItem(word: "snemand",    emoji: "⛄️",   tier: .tier4, category: .jul),
        WordItem(word: "julesok",    emoji: "🧦",   tier: .tier4, category: .nisser),
        WordItem(word: "stikbold",   emoji: "🏐",   tier: .tier4, category: .stikbold),
        WordItem(word: "brætspil",   emoji: "🎲♟️", tier: .tier4, category: .braetspil),
        WordItem(word: "pokebold",   emoji: "🔴⚪️", tier: .tier4, category: .pokemon, spokenText: "pokébold"),
        WordItem(word: "julegave",   emoji: "🎁✨", tier: .tier4, category: .jul),
        WordItem(word: "legoklods",  emoji: "🧱",   tier: .tier4, category: .lego),
        WordItem(word: "risengrød",  emoji: "🥣🎅", tier: .tier4, category: .nisser),
        WordItem(word: "basketball", emoji: "🏀",   tier: .tier4, category: .basketball),
        WordItem(word: "skoletaske", emoji: "🎒",   tier: .tier4, category: .skole),
        WordItem(word: "frikvarter", emoji: "🔔",   tier: .tier4, category: .skole),
        WordItem(word: "fodboldmål", emoji: "⚽️🥅", tier: .tier4, category: .fodbold)
    ]

    // MARK: - Danish Distractor Letter Pools

    /// Common Danish letters used for fair, age-appropriate distractor tiles in Tiers 2–4.
    /// Excludes rare foreign letters (Q, W, X, Z) to keep spelling focused on Danish orthography.
    static let danishVowels: [Character] = ["A", "E", "I", "O", "U", "Y", "Æ", "Ø", "Å"]
    static let danishConsonants: [Character] = [
        "B", "D", "F", "G", "H", "J", "K", "L", "M", "N", "P", "R", "S", "T", "V"
    ]
    static let danishSpecialLetters: [Character] = ["Æ", "Ø", "Å"]
}
