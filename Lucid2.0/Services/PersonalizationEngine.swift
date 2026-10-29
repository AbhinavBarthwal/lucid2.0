//
//  PersonalizationEngine.swift
//  Lucid2.0
//
//  Created by Antigravity on 21/09/26.
//

import Foundation

/// How a user's self-estimate compares with a measured daily screen-time average.
public enum ScreenTimeGap: Equatable, Sendable {
    case underestimated(by: Double)
    case overestimated(by: Double)
    case aligned

    /// Gaps smaller than this (hours) are treated as normal estimation noise.
    public static let threshold: Double = 1.0

    public static func classify(estimated: Double, actual: Double) -> ScreenTimeGap {
        let delta = actual - estimated
        if delta >= threshold { return .underestimated(by: delta) }
        if delta <= -threshold { return .overestimated(by: -delta) }
        return .aligned
    }
}

public struct ScreenDiscrepancyInsight: Sendable {
    public let userEstimatedHours: Double
    public let actualHours: Double
    public let deltaHours: Double
    public let isSignificant: Bool
    public let message: String
    public let recommendationNote: String
}

/// A suggested daily shield window, stored as clock components so it can pre-fill a real block.
public struct SuggestedBlockSlot: Equatable, Sendable {
    public let fromHour: Int
    public let fromMinute: Int
    public let toHour: Int
    public let toMinute: Int

    public var label: String {
        "\(Self.format(fromHour, fromMinute)) – \(Self.format(toHour, toMinute))"
    }

    private static func format(_ h: Int, _ m: Int) -> String {
        let hour12 = h % 12 == 0 ? 12 : h % 12
        return String(format: "%d:%02d %@", hour12, m, h < 12 ? "AM" : "PM")
    }
}

public struct PersonalizedPlanBlueprint: Sendable {
    public let headline: String
    public let subheadline: String
    public let primaryFocus: String
    public let recommendedExercises: [ExerciseDefinition]
    public let startingRestScore: Int
    public let recommendedBlockSlot: String
    public let suggestedBlock: SuggestedBlockSlot
    /// Why each exercise was chosen, keyed by exercise id (e.g. "Dry Eyes, 7.8 hrs/day").
    public let exerciseReasons: [String: String]
    public let discrepancy: ScreenDiscrepancyInsight?
}

@MainActor
public final class PersonalizationEngine {
    public static let shared = PersonalizationEngine()

    private init() {}

    /// Maximum exercises in the daily plan; keeps the routine short enough to actually finish.
    public static let maxDailyExercises = 3

    /// UserDefaults keys for the suggested shield window (read when creating a new block).
    public static let suggestedBlockKey = "lucid_suggested_block"

    /// Hours of daily screen use the plan is built around: the measured value when the
    /// user supplied one, otherwise their own estimate.
    public static func effectiveScreenHours(for profile: UserProfile) -> Double {
        profile.actualDailyScreenTimeHours ?? profile.estimatedDailyScreenTimeHours
    }

    /// Calculates a complete tailored plan from the user's survey responses
    public func generateBlueprint(from profile: UserProfile) -> PersonalizedPlanBlueprint {
        let screenHours = Self.effectiveScreenHours(for: profile)
        let hoursLabel = String(format: "%.0f hrs/day of screens", screenHours)
        // Symptom names come from the onboarding grid (e.g. "Headaches / Neck Pain"),
        // so match on keywords rather than exact strings.
        let conditions = profile.previousConditions.map { $0.lowercased() }
        func has(_ keyword: String) -> Bool { conditions.contains { $0.contains(keyword) } }

        let activity = profile.primaryActivity
        let isReadingWork = activity.contains("Coding") || activity.contains("Reading")
        let hasMyopia = profile.leftEyePower < -0.75 || profile.rightEyePower < -0.75
        let hasHyperopia = profile.leftEyePower > 0.75 || profile.rightEyePower > 0.75
        let peak = profile.peakFatigueTime
        let tiredLate = peak.contains("Late Day") || peak.contains("Night")

        // 1. Score every exercise from the user's inputs and remember why.
        var scores: [String: (points: Int, reasons: [String])] = [:]
        func add(_ id: String, _ points: Int, _ reason: String) {
            var entry = scores[id] ?? (0, [])
            entry.points += points
            if !entry.reasons.contains(reason) { entry.reasons.append(reason) }
            scores[id] = entry
        }

        if has("dry") { add("blink_training", 3, "Dry eyes") }
        if has("fatigue") { add("blink_training", 1, "Eye fatigue") }
        if screenHours >= 7 { add("blink_training", 2, hoursLabel) } else if screenHours >= 5 { add("blink_training", 1, hoursLabel) }

        if has("strain") { add("near_far_focus", 3, "Digital eye strain") }
        if has("blurry") { add("near_far_focus", 1, "Blurry vision") }
        if hasMyopia { add("near_far_focus", 2, "Near-sighted prescription") }
        if isReadingWork { add("near_far_focus", 2, "Close-up work") }

        if has("headache") || has("neck") { add("neck_mobility", 3, "Headaches / neck pain") }
        if screenHours >= 8 { add("neck_mobility", 2, hoursLabel) }

        if has("blurry") { add("smooth_pursuits", 3, "Blurry vision") }
        if has("fatigue") { add("smooth_pursuits", 2, "Eye fatigue") }
        if screenHours >= 6 { add("smooth_pursuits", 1, hoursLabel) }

        if has("astigmatism") { add("saccadic_jumps", 3, "Astigmatism") }
        if isReadingWork { add("saccadic_jumps", 1, "Heavy reading") }

        if has("convergence") { add("pencil_pushup", 3, "Convergence issues") }
        if has("presbyopia") { add("pencil_pushup", 2, "Presbyopia") }
        if hasHyperopia { add("pencil_pushup", 2, "Far-sighted prescription") }

        if has("fatigue") { add("figure_8", 2, "Eye fatigue") }
        if tiredLate { add("figure_8", 2, "Eyes tire late in the day") }
        if screenHours >= 9 { add("figure_8", 1, hoursLabel) }

        // 2. Pick the top exercises (ties follow catalog order, so the plan is stable).
        let ranked = ExerciseDefinition.catalog.enumerated()
            .compactMap { index, exercise -> (ExerciseDefinition, Int, Int)? in
                guard let entry = scores[exercise.id], entry.points > 0 else { return nil }
                return (exercise, entry.points, index)
            }
            .sorted { $0.1 != $1.1 ? $0.1 > $1.1 : $0.2 < $1.2 }

        var picked = ranked.prefix(Self.maxDailyExercises).map(\.0)
        var reasons: [String: String] = [:]
        for exercise in picked {
            reasons[exercise.id] = scores[exercise.id]?.reasons.joined(separator: " · ")
        }

        // Everyone gets at least two exercises; general-care fallbacks say so honestly.
        for fallbackId in ["smooth_pursuits", "blink_training"] where picked.count < 2 {
            if let exercise = ExerciseDefinition.catalog.first(where: { $0.id == fallbackId }),
               !picked.contains(where: { $0.id == exercise.id }) {
                picked.append(exercise)
                reasons[exercise.id] = "General screen-time eye care"
            }
        }

        // 3. Starting rest score (0-100): more screen time and more symptoms leave more room to improve.
        var baseScore = 80
        if screenHours >= 10 {
            baseScore -= 18
        } else if screenHours >= 7 {
            baseScore -= 12
        } else if screenHours >= 5 {
            baseScore -= 6
        }
        baseScore -= min(profile.previousConditions.count * 3, 15)
        let startingRest = max(45, min(85, baseScore))

        // 4. Compare the user's estimate with the value they entered (never an invented one).
        var discrepancy: ScreenDiscrepancyInsight? = nil
        if let actual = profile.actualDailyScreenTimeHours {
            let estimate = profile.estimatedDailyScreenTimeHours
            let gap = ScreenTimeGap.classify(estimated: estimate, actual: actual)
            if gap != .aligned {
                let delta = actual - estimate
                let diff = String(format: "%.1f", abs(delta))
                let actualText = String(format: "%.1f", actual)
                let isOver = delta > 0
                discrepancy = ScreenDiscrepancyInsight(
                    userEstimatedHours: estimate,
                    actualHours: actual,
                    deltaHours: delta,
                    isSignificant: true,
                    message: isOver
                        ? "Your measured screen time averages ~\(actualText) hrs/day, \(diff) hrs more than you estimated. Long uninterrupted viewing reduces blinking and keeps your focusing muscles tense."
                        : "Your measured screen time averages ~\(actualText) hrs/day, \(diff) hrs less than you estimated.",
                    recommendationNote: "Luc built this plan around your measured \(actualText) hrs/day, not your estimate."
                )
            }
        }

        // 5. Headline & primary focus
        let headline: String
        let subheadline: String
        let primaryFocus: String

        if screenHours >= 8 || has("strain") {
            headline = "Screen Fatigue & Strain Recovery"
            subheadline = "Engineered for high daily screen exposure"
            primaryFocus = "Blink Rate & Ciliary Muscle Relief"
        } else if has("dry") {
            headline = "Tear Film & Blink Calibration"
            subheadline = "Focused on reducing irritation & dryness"
            primaryFocus = "Hydration & Natural Blink Pulses"
        } else {
            headline = "Visual Sharpness & Posture Balance"
            subheadline = "Customized daily care routine"
            primaryFocus = "Accommodation & Depth Focus"
        }

        // 6. Shield window placed just ahead of when the user's eyes tire.
        let slot: SuggestedBlockSlot
        if peak.contains("Morning") {
            slot = SuggestedBlockSlot(fromHour: 11, fromMinute: 0, toHour: 11, toMinute: 45)
        } else if peak.contains("Midday") {
            slot = SuggestedBlockSlot(fromHour: 14, fromMinute: 0, toHour: 14, toMinute: 45)
        } else if peak.contains("Late Day") {
            slot = SuggestedBlockSlot(fromHour: 17, fromMinute: 30, toHour: 18, toMinute: 15)
        } else {
            slot = SuggestedBlockSlot(fromHour: 21, fromMinute: 0, toHour: 22, toMinute: 0)
        }

        return PersonalizedPlanBlueprint(
            headline: headline,
            subheadline: subheadline,
            primaryFocus: primaryFocus,
            recommendedExercises: picked,
            startingRestScore: startingRest,
            recommendedBlockSlot: slot.label,
            suggestedBlock: slot,
            exerciseReasons: reasons,
            discrepancy: discrepancy
        )
    }

    /// Applies the blueprint to the active app engines
    public func applyBlueprint(_ blueprint: PersonalizedPlanBlueprint, to profile: inout UserProfile) {
        profile.recommendedExerciseIds = blueprint.recommendedExercises.map(\.id)
        profile.baselineRestScore = blueprint.startingRestScore

        // Update score engine
        LucidScoreEngine.shared.updateRestScore(blueprint.startingRestScore)

        // Update daily exercise scheduler with their personalized stack
        // Use the same exercises the plan screen showed the user.
        let items = blueprint.recommendedExercises.map { DailyExerciseItem(exercise: $0) }
        DailyExerciseScheduler.shared.currentStack = DailyExerciseStack(date: Date(), items: items)

        // Remember the suggested shield window so "New block" starts from it.
        let slot = blueprint.suggestedBlock
        UserDefaults.standard.set(
            [slot.fromHour, slot.fromMinute, slot.toHour, slot.toMinute],
            forKey: Self.suggestedBlockKey
        )

        // Save profile
        SupabaseService.shared.saveLocalProfile(profile)
    }
}
