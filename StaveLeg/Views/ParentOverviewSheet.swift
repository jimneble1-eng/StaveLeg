import SwiftUI

/// Clean Danish parent dashboard showing saved progress, tier mastery, warm-up queue,
/// and words needing extra hint-based repetition.
struct ParentOverviewSheet: View {
    let viewModel: GameViewModel

    @Environment(\.dismiss) private var dismiss
    @State private var showResetConfirmation = false

    private var store: ProgressStore {
        viewModel.progressStore
    }

    var body: some View {
        NavigationStack {
            List {
                summarySection
                tiersSection
                warmUpPreviewSection
                reviewWordsSection
                resetSection
            }
            .navigationTitle("Forældreoversigt")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Luk") {
                        dismiss()
                    }
                }
            }
            .alert("Nulstil alt fremskridt?", isPresented: $showResetConfirmation) {
                Button("Annuller", role: .cancel) {}
                Button("Nulstil", role: .destructive) {
                    viewModel.parentResetProgress()
                    dismiss()
                }
            } message: {
                Text("Alle mestrede ord, øveord og nuværende niveau nulstilles til Niveau 1.")
            }
        }
    }

    // MARK: - Sections

    private var summarySection: some View {
        Section("Overblik") {
            LabeledContent("Nuværende niveau", value: store.progress.currentTier.title)
            LabeledContent(
                "Mestrede ord",
                value: "\(store.progress.masteredWordCount) af \(WordBank.allWords.count)"
            )
            LabeledContent("Ord til ekstra øvelse", value: "\(store.reviewWords.count)")
            LabeledContent("Gennemførte runder", value: "\(store.progress.completedSessions)")
        }
    }

    private var tiersSection: some View {
        Section {
            ForEach(DifficultyTier.allCases) { tier in
                let total = WordBank.words(for: tier).count
                let mastered = store.masteredCount(in: tier)
                let threshold = store.masteryThreshold(for: tier)
                let isCurrent = store.progress.currentTier == tier

                Button {
                    viewModel.parentSetTier(tier)
                } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(tier.title)
                                .font(.headline)
                                .foregroundStyle(.primary)

                            if isCurrent {
                                Text("Aktiv")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 2)
                                    .background(Capsule().fill(tier.accentColor))
                            }

                            Spacer()

                            Text("\(mastered)/\(total)")
                                .font(.subheadline.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }

                        Text(tier.subtitle)
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        ProgressView(value: Double(mastered), total: Double(max(1, total)))
                            .tint(tier.accentColor)

                        if tier.next != nil {
                            Text("Næste niveau låses op ved \(threshold) mestrede ord")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
                .buttonStyle(.plain)
            }
        } header: {
            Text("Niveauer (tryk for at skifte)")
        }
    }

    private var warmUpPreviewSection: some View {
        let warmUpWords = Array(store.warmUpCandidates.prefix(SessionPlanner.warmUpWordCount))

        return Section("Næste opvarmning (2 ord)") {
            if warmUpWords.isEmpty {
                Text("Ingen opvarmningsord endnu — de første mestrede ord bruges automatisk ved næste session.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(warmUpWords) { word in
                    HStack(spacing: 12) {
                        wordIcon(word)
                        Text(word.word.uppercased(with: Locale(identifier: "da_DK")))
                            .font(.headline.monospaced())
                        Spacer()
                        Text(word.tier.title)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }

    private var reviewWordsSection: some View {
        let reviewWords = store.reviewWords

        return Section("Ord med hint (blandes naturligt ind)") {
            if reviewWords.isEmpty {
                Text("Ingen ord venter på ekstra øvelse lige nu.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(reviewWords) { word in
                    let hints = store.progress.record(for: word.id)?.hintCount ?? 1
                    HStack(spacing: 12) {
                        wordIcon(word)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(word.word.uppercased(with: Locale(identifier: "da_DK")))
                                .font(.headline.monospaced())
                            Text(word.category.displayName)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Label("\(hints)", systemImage: "lightbulb.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AppTheme.hintGoldShadow)
                    }
                }
            }
        }
    }

    private var resetSection: some View {
        Section {
            Button(role: .destructive) {
                showResetConfirmation = true
            } label: {
                Label("Nulstil alt fremskridt", systemImage: "arrow.counterclockwise")
            }
        }
    }

    @ViewBuilder
    private func wordIcon(_ word: WordItem) -> some View {
        switch word.visual {
        case .emoji(let emoji):
            Text(emoji)
                .font(.title3)
        case .sfSymbol(let name, let tint):
            Image(systemName: name)
                .foregroundStyle(tint)
        }
    }
}
