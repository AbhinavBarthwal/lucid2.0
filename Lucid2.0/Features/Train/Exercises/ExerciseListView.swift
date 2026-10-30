//
//  ExerciseListView.swift
//  Lucid2.0
//
//  Main scrollable view for the Train tab.
//  Layout: Today's session → filter chips → library (exercises + vision tests)
//

import SwiftUI

public struct ExerciseListView: View {
    @State private var scoreEngine = LucidScoreEngine.shared
    @State private var scheduler = DailyExerciseScheduler.shared

    // Sheet state
    @State private var selectedExercise: ExerciseDefinition?
    @State private var selectedTest: TestDefinition?
    @State private var activeExercise: ExerciseDefinition?
    @State private var filter: TrainFilter = .all

    public init() {}

    // MARK: - Computed

    private var recommendedExercises: [ExerciseDefinition] {
        let score = scoreEngine.overallScore
        let slot = scheduler.currentSlot
        var ids: [String] = []

        if score < 60 {
            ids = ["smooth_pursuits", "saccadic_jumps"]
        } else if scoreEngine.testScore < 65 {
            ids = ["blink_training", "near_far_focus"]
        } else {
            switch slot {
            case .morning:
                ids = ["smooth_pursuits", "blink_training"]
            case .midday:
                ids = ["neck_mobility", "near_far_focus"]
            case .evening, .anytime:
                ids = ["figure_8", "pencil_pushup"]
            }
        }

        return ids.compactMap { id in
            ExerciseDefinition.catalog.first { $0.id == id }
        }
    }

    private var visibleExercises: [ExerciseDefinition] {
        let recommendedIDs = Set(recommendedExercises.map(\.id))
        let base: [ExerciseDefinition]
        switch filter {
        case .all: base = ExerciseDefinition.catalog
        case .eye: base = ExerciseDefinition.eyeExercises
        case .neck: base = ExerciseDefinition.neckExercises
        case .tests: base = []
        }
        // Recommended first, otherwise keep catalog order
        return base.filter { recommendedIDs.contains($0.id) } + base.filter { !recommendedIDs.contains($0.id) }
    }

    private var showsTests: Bool { filter == .all || filter == .tests }

    public var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            // MARK: - Today's Session
            if !scheduler.currentStack.items.isEmpty {
                TodaySessionCard(
                    stack: scheduler.currentStack,
                    onStart: {
                        if let next = scheduler.currentStack.currentExercise {
                            selectedExercise = next
                        }
                    },
                    onSelect: { selectedExercise = $0 }
                )
                .padding(.horizontal, 20)
                .staggeredEntrance(index: 0)
            }

            // MARK: - Library
            VStack(alignment: .leading, spacing: 14) {
                Text("Library")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 22)

                FilterChips(selection: $filter)

                VStack(spacing: 10) {
                    let recommendedIDs = Set(recommendedExercises.map(\.id))
                    ForEach(Array(visibleExercises.enumerated()), id: \.element.id) { index, exercise in
                        LibraryRow(
                            imageName: exercise.imageName,
                            title: exercise.title,
                            subtitle: exercise.subtitle,
                            duration: exercise.durationMinutesFormatted,
                            badge: recommendedIDs.contains(exercise.id) ? "For you" : nil,
                            needsCamera: exercise.requiresCamera
                        ) {
                            selectedExercise = exercise
                        }
                        .staggeredEntrance(index: min(index, 5))
                    }

                    if showsTests {
                        if filter == .all {
                            Text("Vision tests")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(Color.white.opacity(0.6))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.top, 10)
                        }
                        ForEach(TestDefinition.catalog) { test in
                            LibraryRow(
                                imageName: test.imageName,
                                title: test.title,
                                subtitle: test.subtitle,
                                duration: test.durationFormatted
                            ) {
                                selectedTest = test
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .animation(.easeInOut(duration: 0.2), value: filter)
            }

            // Bottom safe-area padding for tab bar
            Color.clear.frame(height: 110)
        }
        // Exercise detail sheet
        .sheet(item: $selectedExercise) { exercise in
            ExerciseDetailSheet(
                exercise: exercise,
                onStart: {
                    selectedExercise = nil
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                        activeExercise = exercise
                    }
                },
                onDismiss: {
                    selectedExercise = nil
                }
            )
            .presentationDetents([.large])
            .presentationDragIndicator(.hidden)
            .presentationBackground(Color(red: 0.05, green: 0.06, blue: 0.12))
        }
        .fullScreenCover(item: $activeExercise) { exercise in
            ExerciseSessionView(
                exercise: exercise,
                onCompleted: {
                    completeExerciseIfItIsToday(exercise)
                    activeExercise = nil
                },
                onDismiss: {
                    activeExercise = nil
                }
            )
        }
        // Test detail sheet
        .sheet(item: $selectedTest) { test in
            TestDetailSheet(
                test: test,
                onStart: {
                    selectedTest = nil
                    // Future: navigate into test session
                },
                onDismiss: {
                    selectedTest = nil
                }
            )
            .presentationDetents([.large])
            .presentationDragIndicator(.hidden)
            .presentationBackground(Color(red: 0.05, green: 0.06, blue: 0.12))
        }
    }

    private func completeExerciseIfItIsToday(_ exercise: ExerciseDefinition) {
        if scheduler.currentStack.currentExercise?.id == exercise.id {
            scheduler.completeCurrentExercise(score: 0.95)
            scoreEngine.updateExerciseProgress(stack: scheduler.currentStack)
        } else {
            scoreEngine.updateExerciseProgress(stack: scheduler.currentStack)
        }
    }
}

// MARK: - Filter Chips

private enum TrainFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case eye = "Eye"
    case neck = "Neck"
    case tests = "Tests"

    var id: String { rawValue }
}

private struct FilterChips: View {
    @Binding var selection: TrainFilter
    @Namespace private var chipNamespace

    var body: some View {
        HStack(spacing: 8) {
            ForEach(TrainFilter.allCases) { item in
                let isOn = item == selection
                Button {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                        selection = item
                    }
                } label: {
                    Text(item.rawValue)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(isOn ? Color.black : Color.white.opacity(0.85))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 9)
                        .background {
                            // One amber pill slides between chips
                            if isOn {
                                Capsule()
                                    .fill(Palette.warmGradient)
                                    .matchedGeometryEffect(id: "selectedChip", in: chipNamespace)
                            }
                        }
                        .glassEffect(.regular.interactive(), in: .capsule)
                }
                .buttonStyle(.plain)
                .sensoryFeedback(.selection, trigger: selection)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
    }
}

#Preview {
    TrainView()
}
