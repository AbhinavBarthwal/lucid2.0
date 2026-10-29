import XCTest
@testable import Lucid2_0

final class LucidScoreEngineTests: XCTestCase {
    private var engine: LucidScoreEngine!

    override func setUp() {
        super.setUp()
        engine = LucidScoreEngine()
        engine.resetCalibration()
    }

    func testOverallScoreIsRoundedMeanOfThreeComponents() {
        engine.restScore = 70
        engine.exerciseScore = 80
        engine.testScore = 91
        XCTAssertEqual(engine.overallScore, 80) // 241 / 3 = 80.33
    }

    func testRestScoreIsClamped() {
        engine.updateRestScore(150)
        XCTAssertEqual(engine.restScore, 100)
        engine.updateRestScore(-5)
        XCTAssertEqual(engine.restScore, 0)
    }

    func testCalibrationRequiresBothExerciseAndTest() {
        XCTAssertNil(engine.calibratedOverallScore)
        engine.markFirstExerciseCompleted()
        XCTAssertNil(engine.calibratedOverallScore)
        engine.markFirstTestCompleted()
        XCTAssertNotNil(engine.calibratedOverallScore)
    }

    func testTierBoundaries() {
        engine.markFirstExerciseCompleted()
        engine.markFirstTestCompleted()
        for (score, tier) in [(85, "Optimal Balance"), (70, "Healthy Focus"), (50, "Mild Strain"), (49, "Fatigue Alert")] {
            engine.restScore = score
            engine.exerciseScore = score
            engine.testScore = score
            XCTAssertEqual(engine.scoreTierDescription, tier, "score \(score)")
        }
    }

    func testTestResultsStayWithinBounds() {
        engine.recordTestResults(cTestAcuity: 12, osdiScore: 0)
        XCTAssertEqual(engine.testScore, 100)
        engine.recordTestResults(cTestAcuity: 0, osdiScore: 100)
        XCTAssertEqual(engine.testScore, 0)
    }
}
