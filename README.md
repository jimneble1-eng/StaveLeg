# StaveLeg

Native SwiftUI iPhone portrait spelling game built for a 6–7-year-old Danish 1st grader.

## Running in Xcode Simulator
1. Open `StaveLeg.xcodeproj` in **Xcode 15 or newer** (deployment target: **iOS 17.0**, portrait iPhone).
2. Select any iPhone Simulator (e.g. **iPhone 16** or **iPhone SE**) and press **Run (`⌘R`)**.
3. Make sure your Mac's audio is turned on to hear native Danish (`da-DK`) `AVSpeechSynthesizer` pronunciation.
   - *Tip for Simulator voice quality:* On a real iPhone (or in Simulator under *Settings → Accessibility → Spoken Content → Voices → Danish*), installing an Enhanced Danish voice makes pronunciation even warmer and clearer.

## Editing or Adding Words
All 59 curated Danish words live in a single clearly commented file:
- `StaveLeg/Data/WordBank.swift`

Add new entries to `tier1`, `tier2`, `tier3`, or `tier4` using either an emoji or an SF Symbol, plus an optional `spokenText` pronunciation override if needed for loanwords or character names.

## How Session Continuity Works
- Progress (current tier, mastered words, recently mastered warm-up queue, and words needing hints) is automatically saved to `UserDefaults` after every word.
- Each new session starts with a **2-word confidence warm-up** using recently mastered words, then continues seamlessly where the child left off.
- Words where the child tapped the lightbulb hint button are automatically mixed back into future rounds until spelled without a hint.
- Tap the discreet top-right slider icon on the home screen to open **Forældreoversigt** (Parent Overview) to inspect mastery, review words, adjust tier, or reset progress.
