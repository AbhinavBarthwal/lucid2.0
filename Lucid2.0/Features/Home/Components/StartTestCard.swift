//
//  StartTestCard.swift
//  Lucid2.0
//
//  Created by Antigravity on 20/09/26.
//

import SwiftUI

public struct StartTestCard: View {
    public let tests: [TestDefinition]
    public let completedIDs: Set<String>
    public var onStartTest: () -> Void

    public init(
        tests: [TestDefinition] = TestDefinition.sequence,
        completedIDs: Set<String> = [],
        onStartTest: @escaping () -> Void
    ) {
        self.tests = tests
        self.completedIDs = completedIDs
        self.onStartTest = onStartTest
    }

    private var doneCount: Int { tests.filter { completedIDs.contains($0.id) }.count }
    private var nextTest: TestDefinition? { tests.first { !completedIDs.contains($0.id) } }
    private var remainingMinutes: Int {
        tests.filter { !completedIDs.contains($0.id) }.reduce(0) { $0 + $1.estimatedMinutes }
    }

    private var buttonTitle: String {
        guard let nextTest else { return "Eye tests done" }
        return doneCount == 0 ? "Start Test" : "Continue · \(nextTest.title)"
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Header Row: Section Label + Progress / Time Badge
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "waveform.path.ecg")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Palette.amber)

                    Text("Eye Tests")
                        .font(.headline)
                        .foregroundStyle(.white)
                }

                Spacer()

                HStack(spacing: 5) {
                    Image(systemName: doneCount > 0 ? "checkmark.circle.fill" : "clock")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(Palette.amber)

                    Text(doneCount > 0 ? "\(doneCount) of \(tests.count) done" : "~\(remainingMinutes) mins")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(Color.white.opacity(0.85))
                        .contentTransition(.numericText())
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(Color.white.opacity(0.06))
                        .overlay(Capsule().strokeBorder(Color.white.opacity(0.12), lineWidth: 0.8))
                )
            }

            // The tests, in the order they are taken
            VStack(spacing: 4) {
                ForEach(Array(tests.enumerated()), id: \.element.id) { index, test in
                    TestStepRow(
                        number: index + 1,
                        test: test,
                        isCompleted: completedIDs.contains(test.id),
                        isCurrent: test.id == nextTest?.id
                    )
                }
            }
            .padding(6)
            .glassEffect(.clear, in: RoundedRectangle(cornerRadius: 18, style: .continuous))

            // Primary Call to Action Button
            Button(action: onStartTest) {
                HStack(spacing: 8) {
                    Text(buttonTitle)
                        .font(.headline.weight(.bold))
                        .foregroundStyle(Color.black)

                    Image(systemName: "arrow.right")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(Color.black)
                }
                .frame(maxWidth: .infinity)
                .frame(minHeight: 44)
                .padding(.vertical, 10)
                .background {
                    RoundedRectangle(cornerRadius: 44, style: .continuous)
                        .fill(Palette.warmGradient)
                        .shadow(color: Palette.ember.opacity(0.45), radius: 14, x: 0, y: 5)
                }
            }
            .buttonStyle(PressEffectStyle(.ripple))
            .disabled(nextTest == nil)
            .padding(.top, 2)
        }
        .padding(18)
        .frame(maxWidth: .infinity)
        .cardBackground(top: Palette.cardTop, bottom: Palette.cardBottom, corner: 24)
    }
}

// MARK: - Step Row

private struct TestStepRow: View {
    let number: Int
    let test: TestDefinition
    let isCompleted: Bool
    let isCurrent: Bool

    private var symbol: String {
        if isCompleted { return "checkmark.circle.fill" }
        return isCurrent ? "\(number).circle.fill" : "\(number).circle"
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.body)
                .foregroundStyle(isCompleted || isCurrent ? Palette.amber : Color.white.opacity(0.28))
                .symbolEffect(.bounce, value: isCompleted)
                .frame(width: 22)

            VStack(alignment: .leading, spacing: 1) {
                Text(test.title)
                    .font(.subheadline.weight(isCurrent ? .semibold : .regular))
                    .foregroundStyle(isCompleted ? Color.white.opacity(0.45) : .white)
                Text(test.methodName)
                    .font(.caption)
                    .foregroundStyle(Color.white.opacity(0.45))
            }

            Spacer(minLength: 0)

            if isCompleted {
                Text("Done")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Palette.amber)
            } else {
                Text(test.durationFormatted)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Color.white.opacity(0.5))
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .background(
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .fill(isCurrent ? Palette.amber.opacity(0.10) : .clear)
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(number). \(test.title), \(test.methodName)")
        .accessibilityValue(isCompleted ? "Done" : (isCurrent ? "Up next" : "Not started"))
    }
}

#Preview("Not started") {
    ZStack {
        Color.black.ignoresSafeArea()
        StartTestCard(onStartTest: {})
            .padding()
    }
}

#Preview("One done") {
    ZStack {
        Color.black.ignoresSafeArea()
        StartTestCard(completedIDs: [TestDefinition.osdi.id], onStartTest: {})
            .padding()
    }
}
