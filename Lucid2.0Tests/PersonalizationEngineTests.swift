import XCTest
@testable import Lucid2_0

@MainActor
final class PersonalizationEngineTests: XCTestCase {
    private let engine = PersonalizationEngine.shared

    private func profile(
        hours: Double = 6,
        conditions: [String] = [],
        activity: String = "Social & Mobile",
        peak: String = "Midday (1–4)"
    ) -> UserProfile {
        UserProfile(
            previousConditions: conditions,
            estimatedDailyScreenTimeHours: hours,
            primaryActivity: activity,
            peakFatigueTime: peak
        )
    }

    private func ids(_ blueprint: PersonalizedPlanBlueprint) -> [String] {
        blueprint.recommendedExercises.map(\.id)
    }

    func testUIConditionNamesDriveExerciseChoice() {
        // "Headaches / Neck Pain" is the exact label shown in onboarding
        let plan = engine.generateBlueprint(from: profile(hours: 3, conditions: ["Headaches / Neck Pain"]))
        XCTAssertTrue(ids(plan).contains("neck_mobility"))
    }

    func testPlanIsDeterministicAndCapped() {
        let p = profile(hours: 10, conditions: ["Dry Eyes", "Digital Eye Strain", "Blurry Vision", "Eye Fatigue"])
        let first = ids(engine.generateBlueprint(from: p))
        XCTAssertEqual(first, ids(engine.generateBlueprint(from: p)))
        XCTAssertLessThanOrEqual(first.count, PersonalizationEngine.maxDailyExercises)
    }

    func testEveryPlanHasAtLeastTwoExercises() {
        let plan = engine.generateBlueprint(from: profile(hours: 1))
        XCTAssertGreaterThanOrEqual(plan.recommendedExercises.count, 2)
    }

    func testPeakFatigueTimeMovesShieldWindow() {
        let night = engine.generateBlueprint(from: profile(peak: "Night (8+)")).suggestedBlock
        let morning = engine.generateBlueprint(from: profile(peak: "Morning (9–12)")).suggestedBlock
        XCTAssertGreaterThan(night.fromHour, morning.fromHour)
    }

    func testStartingScoreDropsWithScreenTimeAndSymptoms() {
        let light = engine.generateBlueprint(from: profile(hours: 3)).startingRestScore
        let heavy = engine.generateBlueprint(from: profile(hours: 11, conditions: ["Dry Eyes", "Blurry Vision"])).startingRestScore
        XCTAssertLessThan(heavy, light)
    }

    func testNoDiscrepancyWithoutMeasuredValue() {
        XCTAssertNil(engine.generateBlueprint(from: profile()).discrepancy)
    }

    func testScreenTimeGapThreshold() {
        XCTAssertEqual(ScreenTimeGap.classify(estimated: 6, actual: 6.9), .aligned)
        XCTAssertEqual(ScreenTimeGap.classify(estimated: 6, actual: 7.5), .underestimated(by: 1.5))
        XCTAssertEqual(ScreenTimeGap.classify(estimated: 6, actual: 4.0), .overestimated(by: 2.0))
    }
}
