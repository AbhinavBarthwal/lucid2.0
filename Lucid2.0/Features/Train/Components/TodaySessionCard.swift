//
//  TodaySessionCard.swift
//  Lucid2.0
//
//  Primary card on the Train tab: today's exercise stack as one guided session
//  with progress, a short checklist, and a single call to action.
//

import SwiftUI

public struct TodaySessionCard: View {
    public let stack: DailyExerciseStack
    public let onStart: () -> Void
    public let onSelect: (ExerciseDefinition) -> Void

    public init(
        stack: DailyExerciseStack,
        onStart: @escaping () -> Void,
        onSelect: @escaping (ExerciseDefinition) -> Void
    ) {
        self.stack = stack
        self.onStart = onStart
        self.onSelect = onSelect
    }

    private var title: String {
        if stack.isCompleted { return "Session complete" }
        return stack.hasStarted ? "Keep going" : "Today's session"
    }

    private var subtitle: String {
        if stack.isCompleted { return "Nice work. Your next session unlocks tomorrow." }
        let left = stack.totalCount - stack.completedCount
        return "\(left) left · \(stack.remainingDurationFormatted)"
    }

    private var heading: String {
        if stack.isCompleted { return "Well done today" }
        return stack.hasStarted ? "You're on a roll" : "Ready when you are"
    }

    private var buttonTitle: String {
        if stack.isCompleted { return "All done for today" }
        return stack.hasStarted ? "Continue session" : "Start session"
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(alignment: .center, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(title.uppercased())
                        .font(.caption.weight(.semibold))
                        .tracking(1.4)
                        .foregroundStyle(Palette.amber)
                    Text(heading)
                        .font(.system(.title2, design: .rounded).weight(.bold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Text(subtitle)
                        .font(.footnote)
                        .foregroundStyle(Color.white.opacity(0.6))
                }
                Spacer(minLength: 0)
                ProgressRing(fraction: stack.progressFraction,
                             label: "\(stack.completedCount)/\(stack.totalCount)")
                    .frame(width: 58, height: 58)
            }

            // Timeline of today's exercises
            VStack(spacing: 4) {
                ForEach(Array(stack.items.enumerated()), id: \.element.id) { index, item in
                    SessionRow(
                        item: item,
                        isCurrent: index == stack.currentIndex,
                        onTap: { onSelect(item.exercise) }
                    )
                }
            }
            .padding(6)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.white.opacity(0.04))
            )

            Button(action: onStart) {
                HStack(spacing: 8) {
                    if !stack.isCompleted {
                        Image(systemName: "play.fill").font(.footnote)
                    }
                    Text(buttonTitle).font(.headline)
                }
                .foregroundStyle(stack.isCompleted ? Color.white.opacity(0.5) : Color.black.opacity(0.85))
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(
                    Capsule().fill(
                        stack.isCompleted
                            ? AnyShapeStyle(Color.white.opacity(0.08))
                            : AnyShapeStyle(Palette.warmGradient)
                    )
                )
                .overlay(
                    Capsule().strokeBorder(Color.white.opacity(stack.isCompleted ? 0 : 0.35), lineWidth: 0.8)
                        .blendMode(.overlay)
                )
            }
            .buttonStyle(.plain)
            .disabled(stack.currentExercise == nil)
        }
        .padding(20)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .fill(LinearGradient(colors: [Palette.cardTop, Palette.cardBottom],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .fill(RadialGradient(colors: [Palette.amber.opacity(0.16), .clear],
                                         center: .topTrailing, startRadius: 0, endRadius: 220))
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .strokeBorder(
                    LinearGradient(colors: [Palette.amber.opacity(0.45), Color.white.opacity(0.06)],
                                   startPoint: .topTrailing, endPoint: .bottomLeading),
                    lineWidth: 1
                )
        )
        .shadow(color: Color.black.opacity(0.5), radius: 20, y: 10)
    }
}

// MARK: - Progress Ring

private struct ProgressRing: View {
    let fraction: Double
    let label: String

    var body: some View {
        ZStack {
            Circle().stroke(Color.white.opacity(0.1), lineWidth: 4)
            if fraction > 0 {
                Circle()
                    .trim(from: 0, to: fraction)
                    .stroke(Palette.warmGradient, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .rotationEffect(.degrees(-90))
            }
            Text(label)
                .font(.footnote.weight(.bold).monospacedDigit())
                .foregroundStyle(.white)
        }
        .animation(.easeOut(duration: 0.5), value: fraction)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Progress \(label) exercises")
    }
}

// MARK: - Session Row

private struct SessionRow: View {
    let item: DailyExerciseItem
    let isCurrent: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : (isCurrent ? "circle.inset.filled" : "circle"))
                    .font(.body)
                    .foregroundStyle(item.isCompleted || isCurrent ? Palette.amber : Color.white.opacity(0.28))
                    .frame(width: 22)

                Text(item.exercise.title)
                    .font(.subheadline.weight(isCurrent ? .semibold : .regular))
                    .foregroundStyle(item.isCompleted ? Color.white.opacity(0.45) : .white)

                Spacer(minLength: 0)

                Text(item.exercise.durationMinutesFormatted)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Color.white.opacity(0.5))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 11)
            .background(
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .fill(isCurrent ? Palette.amber.opacity(0.10) : .clear)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        TodaySessionCard(
            stack: DailyExerciseStack(items: [
                DailyExerciseItem(exercise: .smoothPursuits, isCompleted: true),
                DailyExerciseItem(exercise: .blinkTraining),
                DailyExerciseItem(exercise: .figure8)
            ]),
            onStart: {},
            onSelect: { _ in }
        )
        .padding()
    }
}
