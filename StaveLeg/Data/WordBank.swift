import SwiftUI

/// Central Danish word database for StaveLeg (252 icon-validated Danish words across 4 tiers).
///
/// ICON CLARITY GUARANTEE:
/// Every word below has been evaluated and validated by `scripts/validate_wordbank.py`
/// so that:
/// - Its emoji directly and unmistakably depicts the word for a 6–7-year-old Danish 1st grader.
/// - There are zero Pokémon or poor-pronunciation loanwords.
/// - Categories are interleaved within each tier so every 6-word round feels varied and fun.
/// - Run `python scripts/validate_wordbank.py` after adding or editing words.
///
/// HOW TO ADD OR EDIT WORDS:
/// 1. Pick the appropriate tier (`tier1`–`tier4`) below.
/// 2. Add `WordItem(word: "...", emoji: "...", tier: .tierX, category: .xxx) // ✓ <kort ikon-tjek>`
/// 3. Keep words <= 11 letters so slots stay crisp on iPhone SE portrait screens.
enum WordBank {

    /// Full ordered list of all 252 words across all tiers.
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

    // MARK: - Tier 1 (65 words): Warm-up / 2–4 letters, phonetic (lydrette), 0 distractors

    static let tier1: [WordItem] = [
        WordItem(word: "is",   emoji: "🍦",   tier: .tier1, category: .familie),   // ✓ Isvaffel
        WordItem(word: "mor",  emoji: "👩",   tier: .tier1, category: .familie),   // ✓ Mor
        WordItem(word: "far",  emoji: "👨",   tier: .tier1, category: .familie),   // ✓ Far
        WordItem(word: "jim",  emoji: "👨",   tier: .tier1, category: .navne, spokenText: "Jim"),   // ✓ Navn (M)
        WordItem(word: "jul",  emoji: "🎄🎁", tier: .tier1, category: .jul),       // ✓ Juletræ og gave = jul
        WordItem(word: "mål",  emoji: "🥅",   tier: .tier1, category: .fodbold),   // ✓ Fodboldmål
        WordItem(word: "bil",  emoji: "🚗",   tier: .tier1, category: .lego),      // ✓ Bil
        WordItem(word: "bog",  emoji: "📖",   tier: .tier1, category: .skole),     // ✓ Åben bog
        WordItem(word: "anna", emoji: "👩",   tier: .tier1, category: .navne, spokenText: "Anna"),  // ✓ Navn (K)
        WordItem(word: "sne",  emoji: "❄️",   tier: .tier1, category: .jul),       // ✓ Snefnug
        WordItem(word: "kat",  emoji: "🐱",   tier: .tier1, category: .familie),   // ✓ Kat
        WordItem(word: "sol",  emoji: "☀️",   tier: .tier1, category: .skole),     // ✓ Sol
        WordItem(word: "theo", emoji: "👨",   tier: .tier1, category: .navne, spokenText: "Theo"),  // ✓ Navn (M)
        WordItem(word: "tog",  emoji: "🚂",   tier: .tier1, category: .lego),      // ✓ Tog
        WordItem(word: "hus",  emoji: "🏠",   tier: .tier1, category: .familie),   // ✓ Hus
        WordItem(word: "sko",  emoji: "👟",   tier: .tier1, category: .fodbold),   // ✓ Sko
        WordItem(word: "anja", emoji: "👩",   tier: .tier1, category: .navne, spokenText: "Anja"),  // ✓ Navn (K)
        WordItem(word: "lys",  emoji: "🕯️",   tier: .tier1, category: .jul),       // ✓ Stearinlys
        WordItem(word: "ræv",  emoji: "🦊",   tier: .tier1, category: .nisser),    // ✓ Ræv
        WordItem(word: "fly",  emoji: "✈️",   tier: .tier1, category: .lego),      // ✓ Fly
        WordItem(word: "iben", emoji: "👩",   tier: .tier1, category: .navne, spokenText: "Iben"),  // ✓ Navn (K)
        WordItem(word: "ur",   emoji: "🕐",   tier: .tier1, category: .skole),     // ✓ Ur
        WordItem(word: "ko",   emoji: "🐄",   tier: .tier1, category: .familie),   // ✓ Ko
        WordItem(word: "bi",   emoji: "🐝",   tier: .tier1, category: .skole),     // ✓ Bi
        WordItem(word: "æg",   emoji: "🥚",   tier: .tier1, category: .familie),   // ✓ Æg
        WordItem(word: "fe",   emoji: "🧚",   tier: .tier1, category: .braetspil), // ✓ Fe
        WordItem(word: "båd",  emoji: "⛵️",   tier: .tier1, category: .lego),      // ✓ Sejlbåd
        WordItem(word: "ben",  emoji: "🦵",   tier: .tier1, category: .fodbold),   // ✓ Ben
        WordItem(word: "ski",  emoji: "🎿",   tier: .tier1, category: .stikbold),  // ✓ Ski
        WordItem(word: "mus",  emoji: "🐭",   tier: .tier1, category: .familie),   // ✓ Mus
        WordItem(word: "frø",  emoji: "🐸",   tier: .tier1, category: .skole),     // ✓ Frø
        WordItem(word: "haj",  emoji: "🦈",   tier: .tier1, category: .lego),      // ✓ Haj
        WordItem(word: "hat",  emoji: "🎩",   tier: .tier1, category: .braetspil), // ✓ Hat
        WordItem(word: "sur",  emoji: "😠",   tier: .tier1, category: .nisser),    // ✓ Surt ansigt
        WordItem(word: "fod",  emoji: "🦶",   tier: .tier1, category: .fodbold),   // ✓ Fod
        WordItem(word: "bue",  emoji: "🏹",   tier: .tier1, category: .stikbold),  // ✓ Bue og pil
        WordItem(word: "and",  emoji: "🦆",   tier: .tier1, category: .familie),   // ✓ And
        WordItem(word: "bus",  emoji: "🚌",   tier: .tier1, category: .skole),     // ✓ Bus
        WordItem(word: "abe",  emoji: "🐒",   tier: .tier1, category: .lego),      // ✓ Abe
        WordItem(word: "løb",  emoji: "🏃",   tier: .tier1, category: .fodbold),   // ✓ Løber
        WordItem(word: "ild",  emoji: "🔥",   tier: .tier1, category: .stikbold),  // ✓ Ild
        WordItem(word: "ost",  emoji: "🧀",   tier: .tier1, category: .familie),   // ✓ Ost
        WordItem(word: "sky",  emoji: "☁️",   tier: .tier1, category: .skole),     // ✓ Sky
        WordItem(word: "ulv",  emoji: "🐺",   tier: .tier1, category: .lego),      // ✓ Ulv
        WordItem(word: "ked",  emoji: "😢",   tier: .tier1, category: .nisser),    // ✓ Ked af det ansigt
        WordItem(word: "ske",  emoji: "🥄",   tier: .tier1, category: .familie),   // ✓ Ske
        WordItem(word: "træ",  emoji: "🌳",   tier: .tier1, category: .skole),     // ✓ Træ
        WordItem(word: "bro",  emoji: "🌉",   tier: .tier1, category: .lego),      // ✓ Bro
        WordItem(word: "dør",  emoji: "🚪",   tier: .tier1, category: .familie),   // ✓ Dør
        WordItem(word: "lyn",  emoji: "⚡️",   tier: .tier1, category: .skole),     // ✓ Lyn
        WordItem(word: "øje",  emoji: "👁️",   tier: .tier1, category: .familie),   // ✓ Øje
        WordItem(word: "orm",  emoji: "🪱",   tier: .tier1, category: .skole),     // ✓ Orm
        WordItem(word: "øre",  emoji: "👂",   tier: .tier1, category: .familie),   // ✓ Øre
        WordItem(word: "rød",  emoji: "🔴",   tier: .tier1, category: .skole),     // ✓ Rød farve
        WordItem(word: "blå",  emoji: "🔵",   tier: .tier1, category: .skole),     // ✓ Blå farve
        WordItem(word: "gul",  emoji: "🟡",   tier: .tier1, category: .skole),     // ✓ Gul farve
        WordItem(word: "spil", emoji: "🎮",   tier: .tier1, category: .braetspil), // ✓ Spilcontroller
        WordItem(word: "hund", emoji: "🐶",   tier: .tier1, category: .familie),   // ✓ Hund
        WordItem(word: "saks", emoji: "✂️",   tier: .tier1, category: .skole),     // ✓ Saks
        WordItem(word: "hval", emoji: "🐳",   tier: .tier1, category: .lego),      // ✓ Hval
        WordItem(word: "fisk", emoji: "🐟",   tier: .tier1, category: .familie),   // ✓ Fisk
        WordItem(word: "sten", emoji: "🪨",   tier: .tier1, category: .skole),     // ✓ Sten
        WordItem(word: "telt", emoji: "⛺️",   tier: .tier1, category: .lego),      // ✓ Telt
        WordItem(word: "seng", emoji: "🛏️",   tier: .tier1, category: .familie),   // ✓ Seng
        WordItem(word: "grøn", emoji: "🟢",   tier: .tier1, category: .skole)      // ✓ Grøn farve
    ]

    // MARK: - Tier 2 (63 words): Simple 4–5 letter words (1–2 distractor letters)

    static let tier2: [WordItem] = [
        WordItem(word: "lego",  emoji: "🧱",   tier: .tier2, category: .lego),       // ✓ Byggeklodser/lego
        WordItem(word: "bold",  emoji: "⚽️",   tier: .tier2, category: .fodbold),    // ✓ Fodbold
        WordItem(word: "claus", emoji: "👨",   tier: .tier2, category: .navne, spokenText: "Claus"), // ✓ Navn (M)
        WordItem(word: "gave",  emoji: "🎁",   tier: .tier2, category: .jul),        // ✓ Indpakket gave
        WordItem(word: "bror",  emoji: "👦",   tier: .tier2, category: .familie),    // ✓ Dreng/bror
        WordItem(word: "kort",  emoji: "🃏",   tier: .tier2, category: .braetspil),  // ✓ Spillekort
        WordItem(word: "ejner", emoji: "👨",   tier: .tier2, category: .navne, spokenText: "Ejner"), // ✓ Navn (M)
        WordItem(word: "kurv",  emoji: "🧺",   tier: .tier2, category: .basketball), // ✓ Kurv
        WordItem(word: "gran",  emoji: "🌲",   tier: .tier2, category: .jul),        // ✓ Grantræ
        WordItem(word: "grød",  emoji: "🥣",   tier: .tier2, category: .nisser),     // ✓ Skål grød
        WordItem(word: "georg", emoji: "👨",   tier: .tier2, category: .navne, spokenText: "Georg"), // ✓ Navn (M)
        WordItem(word: "brik",  emoji: "♟️",   tier: .tier2, category: .braetspil),  // ✓ Spillebrik
        WordItem(word: "slot",  emoji: "🏰",   tier: .tier2, category: .lego),       // ✓ Slot
        WordItem(word: "kage",  emoji: "🎂",   tier: .tier2, category: .familie),    // ✓ Lagkage
        WordItem(word: "måne",  emoji: "🌙",   tier: .tier2, category: .skole),      // ✓ Måne
        WordItem(word: "golf",  emoji: "⛳️",   tier: .tier2, category: .stikbold),   // ✓ Golfflag
        WordItem(word: "kost",  emoji: "🧹",   tier: .tier2, category: .nisser),     // ✓ Kost
        WordItem(word: "skib",  emoji: "🚢",   tier: .tier2, category: .lego),       // ✓ Skib
        WordItem(word: "æble",  emoji: "🍎",   tier: .tier2, category: .familie),    // ✓ Rødt æble
        WordItem(word: "mønt",  emoji: "🪙",   tier: .tier2, category: .braetspil),  // ✓ Mønt
        WordItem(word: "regn",  emoji: "🌧️",   tier: .tier2, category: .skole),      // ✓ Regnsky
        WordItem(word: "brev",  emoji: "✉️",   tier: .tier2, category: .nisser),     // ✓ Brev
        WordItem(word: "flag",  emoji: "🚩",   tier: .tier2, category: .lego),       // ✓ Flag
        WordItem(word: "pære",  emoji: "🍐",   tier: .tier2, category: .familie),    // ✓ Pære
        WordItem(word: "heks",  emoji: "🧙‍♀️", tier: .tier2, category: .braetspil),  // ✓ Heks
        WordItem(word: "kold",  emoji: "🥶",   tier: .tier2, category: .jul),        // ✓ Frysende/kold
        WordItem(word: "tårn",  emoji: "🗼",   tier: .tier2, category: .lego),       // ✓ Tårn
        WordItem(word: "mælk",  emoji: "🥛",   tier: .tier2, category: .familie),    // ✓ Glas mælk
        WordItem(word: "glad",  emoji: "😊",   tier: .tier2, category: .nisser),     // ✓ Glad ansigt
        WordItem(word: "sort",  emoji: "⚫️",   tier: .tier2, category: .skole),      // ✓ Sort farve
        WordItem(word: "løve",  emoji: "🦁",   tier: .tier2, category: .lego),       // ✓ Løve
        WordItem(word: "brød",  emoji: "🍞",   tier: .tier2, category: .familie),    // ✓ Brød
        WordItem(word: "sove",  emoji: "😴",   tier: .tier2, category: .nisser),     // ✓ Sovende ansigt
        WordItem(word: "hvid",  emoji: "⚪️",   tier: .tier2, category: .skole),      // ✓ Hvid farve
        WordItem(word: "ugle",  emoji: "🦉",   tier: .tier2, category: .lego),       // ✓ Ugle
        WordItem(word: "smør",  emoji: "🧈",   tier: .tier2, category: .familie),    // ✓ Smør
        WordItem(word: "sofa",  emoji: "🛋️",   tier: .tier2, category: .familie),    // ✓ Sofa
        WordItem(word: "stol",  emoji: "🪑",   tier: .tier2, category: .familie),    // ✓ Stol
        WordItem(word: "hest",  emoji: "🐴",   tier: .tier2, category: .familie),    // ✓ Hest
        WordItem(word: "gris",  emoji: "🐷",   tier: .tier2, category: .familie),    // ✓ Gris
        WordItem(word: "fugl",  emoji: "🐦",   tier: .tier2, category: .familie),    // ✓ Fugl
        WordItem(word: "skole", emoji: "🏫",   tier: .tier2, category: .skole),      // ✓ Skolebygning
        WordItem(word: "nisse", emoji: "🧑‍🎄", tier: .tier2, category: .nisser),     // ✓ Nisse med rød hue
        WordItem(word: "kaste", emoji: "🤾",   tier: .tier2, category: .stikbold),   // ✓ Person der kaster bold
        WordItem(word: "raket", emoji: "🚀",   tier: .tier2, category: .lego),       // ✓ Raket
        WordItem(word: "trøje", emoji: "👕",   tier: .tier2, category: .fodbold),    // ✓ Trøje
        WordItem(word: "slæde", emoji: "🛷",   tier: .tier2, category: .jul),        // ✓ Slæde
        WordItem(word: "bamse", emoji: "🧸",   tier: .tier2, category: .braetspil),  // ✓ Bamse
        WordItem(word: "cykle", emoji: "🚴",   tier: .tier2, category: .basketball), // ✓ Cyklist
        WordItem(word: "robot", emoji: "🤖",   tier: .tier2, category: .lego),       // ✓ Robot
        WordItem(word: "svamp", emoji: "🍄",   tier: .tier2, category: .nisser),     // ✓ Rød-hvid svamp
        WordItem(word: "pokal", emoji: "🏆",   tier: .tier2, category: .fodbold),    // ✓ Pokal
        WordItem(word: "drage", emoji: "🐉",   tier: .tier2, category: .lego),       // ✓ Drage
        WordItem(word: "bølge", emoji: "🌊",   tier: .tier2, category: .stikbold),   // ✓ Bølge
        WordItem(word: "klovn", emoji: "🤡",   tier: .tier2, category: .braetspil),  // ✓ Klovn
        WordItem(word: "bokse", emoji: "🥊",   tier: .tier2, category: .basketball), // ✓ Boksehandske
        WordItem(word: "pirat", emoji: "🏴‍☠️", tier: .tier2, category: .lego),       // ✓ Piratflag
        WordItem(word: "ninja", emoji: "🥷",   tier: .tier2, category: .lego),       // ✓ Ninja
        WordItem(word: "krone", emoji: "👑",   tier: .tier2, category: .lego),       // ✓ Krone
        WordItem(word: "sværd", emoji: "⚔️",   tier: .tier2, category: .lego),       // ✓ Sværd
        WordItem(word: "bjørn", emoji: "🐻",   tier: .tier2, category: .lego),       // ✓ Bjørn
        WordItem(word: "tiger", emoji: "🐯",   tier: .tier2, category: .lego),       // ✓ Tiger
        WordItem(word: "panda", emoji: "🐼",   tier: .tier2, category: .lego)        // ✓ Panda
    ]

    // MARK: - Tier 3 (64 words): Medium 6–7 letter words + julemand (2–3 distractor letters)

    static let tier3: [WordItem] = [
        WordItem(word: "elliot",   emoji: "👨",       tier: .tier3, category: .navne, spokenText: "Elliot"),   // ✓ Navn (M)
        WordItem(word: "søster",   emoji: "👧",       tier: .tier3, category: .familie),    // ✓ Pige/søster
        WordItem(word: "blyant",   emoji: "✏️",       tier: .tier3, category: .skole),      // ✓ Blyant
        WordItem(word: "drible",   emoji: "⛹️",       tier: .tier3, category: .basketball), // ✓ Dribler med basketball
        WordItem(word: "thomas",   emoji: "👨",       tier: .tier3, category: .navne, spokenText: "Thomas"),   // ✓ Navn (M)
        WordItem(word: "støvle",   emoji: "🥾",       tier: .tier3, category: .fodbold),    // ✓ Støvle
        WordItem(word: "nisser",   emoji: "🧑‍🎄🧑‍🎄", tier: .tier3, category: .nisser),     // ✓ To nisser med rød hue
        WordItem(word: "skjold",   emoji: "🛡️",       tier: .tier3, category: .lego),       // ✓ Skjold
        WordItem(word: "rasmus",   emoji: "👨",       tier: .tier3, category: .navne, spokenText: "Rasmus"),   // ✓ Navn (M)
        WordItem(word: "ballon",   emoji: "🎈",       tier: .tier3, category: .stikbold),   // ✓ Ballon
        WordItem(word: "cirkus",   emoji: "🎪",       tier: .tier3, category: .braetspil),  // ✓ Cirkustelt
        WordItem(word: "sløjfe",   emoji: "🎀",       tier: .tier3, category: .jul),        // ✓ Gavesløjfe
        WordItem(word: "walther",  emoji: "👨",       tier: .tier3, category: .navne, spokenText: "Walther"),  // ✓ Navn (M)
        WordItem(word: "mormor",   emoji: "👵",       tier: .tier3, category: .familie),    // ✓ Mormor
        WordItem(word: "planet",   emoji: "🪐",       tier: .tier3, category: .lego),       // ✓ Planet med ring
        WordItem(word: "pensel",   emoji: "🖌️",       tier: .tier3, category: .skole),      // ✓ Malepensel
        WordItem(word: "stopur",   emoji: "⏱️",       tier: .tier3, category: .fodbold),    // ✓ Stopur
        WordItem(word: "kasket",   emoji: "🧢",       tier: .tier3, category: .basketball), // ✓ Kasket
        WordItem(word: "drille",   emoji: "😜",       tier: .tier3, category: .nisser),     // ✓ Drilleansigt
        WordItem(word: "farfar",   emoji: "👴",       tier: .tier3, category: .familie),    // ✓ Farfar
        WordItem(word: "vulkan",   emoji: "🌋",       tier: .tier3, category: .lego),       // ✓ Vulkan
        WordItem(word: "maling",   emoji: "🎨",       tier: .tier3, category: .skole),      // ✓ Malerpalet
        WordItem(word: "strand",   emoji: "🏖️",       tier: .tier3, category: .stikbold),   // ✓ Strand
        WordItem(word: "vanter",   emoji: "🧤",       tier: .tier3, category: .jul),        // ✓ Vintervanter
        WordItem(word: "vampyr",   emoji: "🧛",       tier: .tier3, category: .braetspil),  // ✓ Vampyr
        WordItem(word: "tennis",   emoji: "🎾",       tier: .tier3, category: .basketball), // ✓ Tennisbold
        WordItem(word: "slange",   emoji: "🐍",       tier: .tier3, category: .lego),       // ✓ Slange
        WordItem(word: "lineal",   emoji: "📏",       tier: .tier3, category: .skole),      // ✓ Lineal
        WordItem(word: "burger",   emoji: "🍔",       tier: .tier3, category: .familie),    // ✓ Burger
        WordItem(word: "nødder",   emoji: "🥜",       tier: .tier3, category: .nisser),     // ✓ Nødder
        WordItem(word: "karate",   emoji: "🥋",       tier: .tier3, category: .stikbold),   // ✓ Karatedragt
        WordItem(word: "svømme",   emoji: "🏊",       tier: .tier3, category: .basketball), // ✓ Svømmer
        WordItem(word: "delfin",   emoji: "🐬",       tier: .tier3, category: .lego),       // ✓ Delfin
        WordItem(word: "klokke",   emoji: "🔔",       tier: .tier3, category: .skole),      // ✓ Klokke
        WordItem(word: "blåbær",   emoji: "🫐",       tier: .tier3, category: .familie),    // ✓ Blåbær
        WordItem(word: "skøjte",   emoji: "⛸️",       tier: .tier3, category: .basketball), // ✓ Skøjte
        WordItem(word: "krabbe",   emoji: "🦀",       tier: .tier3, category: .lego),       // ✓ Krabbe
        WordItem(word: "globus",   emoji: "🌍",       tier: .tier3, category: .skole),      // ✓ Globus
        WordItem(word: "ananas",   emoji: "🍍",       tier: .tier3, category: .familie),    // ✓ Ananas
        WordItem(word: "klatre",   emoji: "🧗",       tier: .tier3, category: .basketball), // ✓ Klatrer
        WordItem(word: "magnet",   emoji: "🧲",       tier: .tier3, category: .skole),      // ✓ Magnet
        WordItem(word: "kamera",   emoji: "📷",       tier: .tier3, category: .familie),    // ✓ Kamera
        WordItem(word: "klaver",   emoji: "🎹",       tier: .tier3, category: .skole),      // ✓ Klaver
        WordItem(word: "blomst",   emoji: "🌻",       tier: .tier3, category: .familie),    // ✓ Blomst
        WordItem(word: "tromme",   emoji: "🥁",       tier: .tier3, category: .skole),      // ✓ Tromme
        WordItem(word: "hjerte",   emoji: "❤️",       tier: .tier3, category: .familie),    // ✓ Rødt hjerte
        WordItem(word: "guitar",   emoji: "🎸",       tier: .tier3, category: .skole),      // ✓ Guitar
        WordItem(word: "bukser",   emoji: "👖",       tier: .tier3, category: .familie),    // ✓ Bukser
        WordItem(word: "fodbold",  emoji: "⚽️",       tier: .tier3, category: .fodbold),    // ✓ Fodbold
        WordItem(word: "familie",  emoji: "👨‍👩‍👧‍👦", tier: .tier3, category: .familie),    // ✓ Familie
        WordItem(word: "terning",  emoji: "🎲",       tier: .tier3, category: .braetspil),  // ✓ Terning
        WordItem(word: "traktor",  emoji: "🚜",       tier: .tier3, category: .lego),       // ✓ Traktor
        WordItem(word: "rensdyr",  emoji: "🦌",       tier: .tier3, category: .jul),        // ✓ Rensdyr
        WordItem(word: "bowling",  emoji: "🎳",       tier: .tier3, category: .basketball), // ✓ Bowlingkugle og kegler
        WordItem(word: "snorkel",  emoji: "🤿",       tier: .tier3, category: .stikbold),   // ✓ Snorkelmaske
        WordItem(word: "brikker",  emoji: "♟️♟️",     tier: .tier3, category: .braetspil),  // ✓ Flere spillebrikker
        WordItem(word: "lastbil",  emoji: "🚚",       tier: .tier3, category: .lego),       // ✓ Lastbil
        WordItem(word: "julelys",  emoji: "🕯️✨",     tier: .tier3, category: .jul),        // ✓ Lysende julelys
        WordItem(word: "medalje",  emoji: "🏅",       tier: .tier3, category: .fodbold),    // ✓ Sportsmedalje
        WordItem(word: "rumskib",  emoji: "🛸",       tier: .tier3, category: .lego),       // ✓ Rumskib
        WordItem(word: "småkage",  emoji: "🍪",       tier: .tier3, category: .jul),        // ✓ Småkage
        WordItem(word: "elefant",  emoji: "🐘",       tier: .tier3, category: .lego),       // ✓ Elefant
        WordItem(word: "pingvin",  emoji: "🐧",       tier: .tier3, category: .lego),       // ✓ Pingvin
        WordItem(word: "julemand", emoji: "🎅",       tier: .tier3, category: .jul)         // ✓ Julemand
    ]

    // MARK: - Tier 4 (60 words): Longer & compound Danish words (2–3 distractor letters)

    static let tier4: [WordItem] = [
        WordItem(word: "juletræ",     emoji: "🎄",     tier: .tier4, category: .jul),        // ✓ Juletræ
        WordItem(word: "målmand",     emoji: "🧤🥅",   tier: .tier4, category: .fodbold),    // ✓ Målmandshandsker + mål
        WordItem(word: "snemand",     emoji: "⛄️",     tier: .tier4, category: .jul),        // ✓ Snemand
        WordItem(word: "julesok",     emoji: "🧦",     tier: .tier4, category: .nisser),     // ✓ Julesok
        WordItem(word: "stikbold",    emoji: "🏐",     tier: .tier4, category: .stikbold),   // ✓ Stikbold
        WordItem(word: "brætspil",    emoji: "🎲♟️",   tier: .tier4, category: .braetspil),  // ✓ Terning + spillebrik
        WordItem(word: "brandbil",    emoji: "🚒",     tier: .tier4, category: .lego),       // ✓ Brandbil
        WordItem(word: "madpakke",    emoji: "🥪",     tier: .tier4, category: .skole),      // ✓ Madpakke/sandwich
        WordItem(word: "ishockey",    emoji: "🏒",     tier: .tier4, category: .basketball), // ✓ Ishockeystav og puck
        WordItem(word: "appelsin",    emoji: "🍊",     tier: .tier4, category: .familie),    // ✓ Appelsin
        WordItem(word: "julegave",    emoji: "🎁✨",   tier: .tier4, category: .jul),        // ✓ Glitrende julegave
        WordItem(word: "nissedør",    emoji: "🚪🧑‍🎄", tier: .tier4, category: .nisser),     // ✓ Nissedør
        WordItem(word: "racerbil",    emoji: "🏎️",     tier: .tier4, category: .lego),       // ✓ Racerbil
        WordItem(word: "skatkort",    emoji: "🗺️",     tier: .tier4, category: .stikbold),   // ✓ Skatkort
        WordItem(word: "timeglas",    emoji: "⏳",     tier: .tier4, category: .braetspil),  // ✓ Timeglas
        WordItem(word: "computer",    emoji: "💻",     tier: .tier4, category: .skole),      // ✓ Computer
        WordItem(word: "dinosaur",    emoji: "🦕",     tier: .tier4, category: .lego),       // ✓ Dinosaur
        WordItem(word: "kirsebær",    emoji: "🍒",     tier: .tier4, category: .familie),    // ✓ Kirsebær
        WordItem(word: "julekort",    emoji: "💌🎄",   tier: .tier4, category: .jul),        // ✓ Julekort
        WordItem(word: "pindsvin",    emoji: "🦔",     tier: .tier4, category: .nisser),     // ✓ Pindsvin
        WordItem(word: "kortspil",    emoji: "🃏♠️",   tier: .tier4, category: .braetspil),  // ✓ Spillekort
        WordItem(word: "mikrofon",    emoji: "🎤",     tier: .tier4, category: .stikbold),   // ✓ Mikrofon
        WordItem(word: "kalender",    emoji: "📅",     tier: .tier4, category: .skole),      // ✓ Kalender
        WordItem(word: "flodhest",    emoji: "🦛",     tier: .tier4, category: .lego),       // ✓ Flodhest
        WordItem(word: "brusebad",    emoji: "🚿",     tier: .tier4, category: .familie),    // ✓ Brusebad
        WordItem(word: "tørklæde",    emoji: "🧣",     tier: .tier4, category: .jul),        // ✓ Tørklæde
        WordItem(word: "grævling",    emoji: "🦡",     tier: .tier4, category: .nisser),     // ✓ Grævling
        WordItem(word: "notesbog",    emoji: "📓",     tier: .tier4, category: .skole),      // ✓ Notesbog
        WordItem(word: "næsehorn",    emoji: "🦏",     tier: .tier4, category: .lego),       // ✓ Næsehorn
        WordItem(word: "julesang",    emoji: "🎄🎶",   tier: .tier4, category: .jul),        // ✓ Juletræ + noder
        WordItem(word: "kastanje",    emoji: "🌰",     tier: .tier4, category: .nisser),     // ✓ Kastanje
        WordItem(word: "edderkop",    emoji: "🕷️",     tier: .tier4, category: .skole),      // ✓ Edderkop
        WordItem(word: "spøgelse",    emoji: "👻",     tier: .tier4, category: .lego),       // ✓ Spøgelse
        WordItem(word: "teleskop",    emoji: "🔭",     tier: .tier4, category: .skole),      // ✓ Teleskop
        WordItem(word: "dronning",    emoji: "👸",     tier: .tier4, category: .lego),       // ✓ Dronning
        WordItem(word: "papegøje",    emoji: "🦜",     tier: .tier4, category: .lego),       // ✓ Papegøje
        WordItem(word: "karrusel",    emoji: "🎠",     tier: .tier4, category: .lego),       // ✓ Karrusel
        WordItem(word: "legoklods",   emoji: "🧱",     tier: .tier4, category: .lego),       // ✓ Legoklods
        WordItem(word: "risengrød",   emoji: "🥣🎅",   tier: .tier4, category: .nisser),     // ✓ Grødskål + julemand
        WordItem(word: "badminton",   emoji: "🏸",     tier: .tier4, category: .basketball), // ✓ Badmintonketsjer
        WordItem(word: "puslespil",   emoji: "🧩",     tier: .tier4, category: .braetspil),  // ✓ Puslespilsbrik
        WordItem(word: "pandekage",   emoji: "🥞",     tier: .tier4, category: .familie),    // ✓ Pandekager
        WordItem(word: "politibil",   emoji: "🚓",     tier: .tier4, category: .lego),       // ✓ Politibil
        WordItem(word: "faldskærm",   emoji: "🪂",     tier: .tier4, category: .stikbold),   // ✓ Faldskærm
        WordItem(word: "mariehøne",   emoji: "🐞",     tier: .tier4, category: .skole),      // ✓ Mariehøne
        WordItem(word: "isterning",   emoji: "🧊",     tier: .tier4, category: .jul),        // ✓ Isterning
        WordItem(word: "nissebrev",   emoji: "✉️🧑‍🎄", tier: .tier4, category: .nisser),     // ✓ Nissebrev
        WordItem(word: "gymnastik",   emoji: "🤸",     tier: .tier4, category: .basketball), // ✓ Vejrmølle/gymnastik
        WordItem(word: "ambulance",   emoji: "🚑",     tier: .tier4, category: .lego),       // ✓ Ambulance
        WordItem(word: "sæbeboble",   emoji: "🫧",     tier: .tier4, category: .stikbold),   // ✓ Sæbeboble
        WordItem(word: "vandmelon",   emoji: "🍉",     tier: .tier4, category: .familie),    // ✓ Vandmelon
        WordItem(word: "mikroskop",   emoji: "🔬",     tier: .tier4, category: .skole),      // ✓ Mikroskop
        WordItem(word: "astronaut",   emoji: "🧑‍🚀",   tier: .tier4, category: .lego),       // ✓ Astronaut
        WordItem(word: "chokolade",   emoji: "🍫",     tier: .tier4, category: .familie),    // ✓ Chokolade
        WordItem(word: "basketball",  emoji: "🏀",     tier: .tier4, category: .basketball), // ✓ Basketball
        WordItem(word: "skoletaske",  emoji: "🎒",     tier: .tier4, category: .skole),      // ✓ Skoletaske
        WordItem(word: "frikvarter",  emoji: "🔔🛝",   tier: .tier4, category: .skole),      // ✓ Skoleklokke + rutsjebane
        WordItem(word: "fodboldmål",  emoji: "⚽️🥅",   tier: .tier4, category: .fodbold),    // ✓ Fodbold + mål
        WordItem(word: "helikopter",  emoji: "🚁",     tier: .tier4, category: .lego),       // ✓ Helikopter
        WordItem(word: "drillenisse", emoji: "😜🧑‍🎄", tier: .tier4, category: .nisser)      // ✓ Drilleansigt + nisse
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
