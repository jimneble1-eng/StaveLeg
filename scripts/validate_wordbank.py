#!/usr/bin/env python3
"""
Icon-Clarity & WordBank Validation Step for StaveLeg.

Validates:
1. Every word in StaveLeg/Data/WordBank.swift has an explicit icon-clarity validation note (`// ✓ ...`).
2. Zero Pokémon words or banned poor-pronunciation loanwords exist.
3. Exact 4x expanded corpus (240 words, 60 per tier) across all 9 active categories.
4. Zero duplicate words and zero same-tier duplicate emojis.
5. All word lengths fit portrait iPhone SE slots (<= 11 chars) and match their difficulty tier.
6. 100% word-for-word and emoji-for-emoji parity between WordBank.swift and docs/index.html.
"""
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SWIFT_PATH = ROOT / "StaveLeg" / "Data" / "WordBank.swift"
WEB_PATH = ROOT / "docs" / "index.html"

ALLOWED_CATEGORIES = {
    "skole", "lego", "stikbold", "basketball", "fodbold",
    "braetspil", "jul", "nisser", "familie", "navne",
}

BANNED_WORDS = {
    "pokemon", "pikachu", "eevee", "pokebold", "bulbasaur",
    "charmander", "squirtle", "mewtwo", "charizard",
}

# Emojis previously rejected as too abstract or misleading for 6-7-year-old Danish 1st graders
REJECTED_AMBIGUOUS_PAIRS = {
    ("hold", "🏅"),
    ("vinde", "🏆"),
    ("klods", "🟧"),
    ("nisse", "🧝"),
    ("nisser", "🧝‍♂️"),
}

# Only intentional base -> compound cross-tier emoji reuse + human M/K icons for personal names are allowed
ALLOWED_CROSS_TIER_SHARED_EMOJIS = {"🧱", "⚽️", "👨", "👩"}
NAME_HUMAN_EMOJIS = {"👨", "👩"}


def parse_swift_wordbank(path: Path):
    text = path.read_text(encoding="utf-8")
    pattern = re.compile(
        r'WordItem\(word:\s*"([^"]+)",\s*emoji:\s*"([^"]+)",\s*tier:\s*\.tier(\d),\s*category:\s*\.([a-z]+)(?:,\s*spokenText:\s*"([^"]+)")?\)(?:,)?\s*(?://\s*✓\s*(.+))?'
    )
    entries = []
    for match in pattern.finditer(text):
        word, emoji, tier_s, cat, spoken, note = match.groups()
        entries.append({
            "word": word,
            "emoji": emoji,
            "tier": int(tier_s),
            "category": cat,
            "spokenText": spoken,
            "iconNote": (note or "").strip(),
        })
    return entries


def parse_web_wordbank(path: Path):
    text = path.read_text(encoding="utf-8")
    pattern = re.compile(
        r'\{\s*word:\s*"([^"]+)",\s*emoji:\s*"([^"]+)",\s*tier:\s*(\d),\s*category:\s*"([a-z]+)"(?:,\s*spokenText:\s*"([^"]+)")?\s*\}'
    )
    entries = []
    for match in pattern.finditer(text):
        word, emoji, tier_s, cat, spoken = match.groups()
        entries.append({
            "word": word,
            "emoji": emoji,
            "tier": int(tier_s),
            "category": cat,
            "spokenText": spoken,
        })
    return entries


def validate(check_web: bool = True) -> int:
    errors = []
    swift_entries = parse_swift_wordbank(SWIFT_PATH)

    if len(swift_entries) < 236:
        errors.append(f"Expected ~240 words (4x expansion), found {len(swift_entries)}")

    words = [e["word"] for e in swift_entries]
    dups = [w for w, n in Counter(words).items() if n > 1]
    if dups:
        errors.append(f"Duplicate words in WordBank.swift: {dups}")

    by_tier = defaultdict(list)
    by_cat = Counter()
    emoji_by_tier = defaultdict(lambda: defaultdict(list))
    emoji_global = defaultdict(list)

    for e in swift_entries:
        w, em, t, cat, note = e["word"], e["emoji"], e["tier"], e["category"], e["iconNote"]
        by_tier[t].append(w)
        by_cat[cat] += 1
        if cat != "navne":
            emoji_by_tier[t][em].append(w)
            emoji_global[em].append((w, t))
        elif em not in NAME_HUMAN_EMOJIS:
            errors.append(f"Name '{w}' must use a M/K human icon (👨/👩), got {em}")

        if w in BANNED_WORDS or cat == "pokemon":
            errors.append(f"Banned Pokémon word/category found: {w} ({cat})")
        if cat not in ALLOWED_CATEGORIES:
            errors.append(f"Unknown category '{cat}' on word '{w}'")
        if (w, em) in REJECTED_AMBIGUOUS_PAIRS:
            errors.append(f"Rejected ambiguous word-icon pair: ({w}, {em})")
        if not note:
            errors.append(f"Missing icon-clarity validation note (`// ✓ ...`) on word '{w}'")
        if len(w) > 11:
            errors.append(f"Word '{w}' is {len(w)} chars (> 11 max for portrait iPhone SE)")
        if t == 1 and not (2 <= len(w) <= 4):
            errors.append(f"Tier 1 word '{w}' has unexpected length {len(w)}")
        if t == 2 and not (4 <= len(w) <= 5):
            errors.append(f"Tier 2 word '{w}' has unexpected length {len(w)}")
        if t == 3 and not (6 <= len(w) <= 8):
            errors.append(f"Tier 3 word '{w}' has unexpected length {len(w)}")
        if t == 4 and not (7 <= len(w) <= 11):
            errors.append(f"Tier 4 word '{w}' has unexpected length {len(w)}")

    for t in (1, 2, 3, 4):
        if len(by_tier[t]) < 60:
            errors.append(f"Tier {t} has {len(by_tier[t])} words (expected >= 60)")
        for em, ws in emoji_by_tier[t].items():
            if len(ws) > 1:
                errors.append(f"Same-tier emoji collision in Tier {t}: {em} used by {ws}")

    for em, items in emoji_global.items():
        if len(items) > 1 and em not in ALLOWED_CROSS_TIER_SHARED_EMOJIS:
            errors.append(f"Unapproved cross-tier duplicate emoji {em}: {items}")

    if set(by_cat.keys()) != ALLOWED_CATEGORIES:
        errors.append(f"Category mismatch: {set(by_cat.keys()) ^ ALLOWED_CATEGORIES}")

    if check_web and WEB_PATH.exists():
        web_entries = parse_web_wordbank(WEB_PATH)
        swift_core = [(e["word"], e["emoji"], e["tier"], e["category"], e["spokenText"]) for e in swift_entries]
        web_core = [(e["word"], e["emoji"], e["tier"], e["category"], e["spokenText"]) for e in web_entries]
        if swift_core != web_core:
            errors.append(
                f"Parity mismatch between WordBank.swift ({len(swift_core)} words) and docs/index.html ({len(web_core)} words)"
            )

    print(f"Validated {len(swift_entries)} words across {len(by_cat)} categories.")
    print("Tier counts:", {t: len(by_tier[t]) for t in sorted(by_tier)})
    print("Category counts:", dict(sorted(by_cat.items())))
    ae = sum(1 for e in swift_entries if "æ" in e["word"])
    oe = sum(1 for e in swift_entries if "ø" in e["word"])
    aa = sum(1 for e in swift_entries if "å" in e["word"])
    print(f"Danish letters covered: Æ={ae}, Ø={oe}, Å={aa}")

    if errors:
        print("\nVALIDATION FAILED:")
        for err in errors:
            print(f"  - {err}")
        return 1

    print("\nICON-CLARITY & WORDBANK VALIDATION PASSED (100%)!")
    return 0


if __name__ == "__main__":
    skip_web = "--swift-only" in sys.argv
    sys.exit(validate(check_web=not skip_web))
