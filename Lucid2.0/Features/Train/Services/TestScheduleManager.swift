//
//  TestScheduleManager.swift
//  Lucid2.0
//
//  Tracks the two-part eye test battery: the OSDI questionnaire, then the
//  Landolt C acuity test. Each test is considered done for 14 days.
//

import Foundation
import SwiftUI

@Observable
public final class TestScheduleManager {
    public static let shared = TestScheduleManager()

    /// IDs of the tests completed within the current interval.
    public private(set) var completedIDs: Set<String> = []

    public private(set) var osdiScore: Double?
    public private(set) var osdiSeverity: String?
    /// Average points (0-6) across both eyes. 6 is 20/20.
    public private(set) var landoltAcuity: Double?

    private var completionDates: [String: Date] = [:]
    private let defaults: UserDefaults
    private let intervalDays: Int = 14

    private enum Key {
        static func completed(_ id: String) -> String { "lucid_test_completed_\(id)" }
        static let osdiScore = "lucid_test_osdi_score"
        static let osdiSeverity = "lucid_test_osdi_severity"
        static let landoltAcuity = "lucid_test_landolt_acuity"
    }

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        for test in TestDefinition.sequence {
            if let timestamp = defaults.object(forKey: Key.completed(test.id)) as? Double {
                completionDates[test.id] = Date(timeIntervalSince1970: timestamp)
            }
        }
        osdiScore = defaults.object(forKey: Key.osdiScore) as? Double
        osdiSeverity = defaults.string(forKey: Key.osdiSeverity)
        landoltAcuity = defaults.object(forKey: Key.landoltAcuity) as? Double
        checkDueStatus()
    }

    // MARK: - State

    public var testsCount: Int { TestDefinition.sequence.count }
    public var completedCount: Int { completedIDs.count }

    /// The next test to take, always in `TestDefinition.sequence` order.
    public var nextTest: TestDefinition? {
        TestDefinition.sequence.first { !isCompleted($0) }
    }

    public var isTestDue: Bool { nextTest != nil }

    public var remainingMinutes: Int {
        TestDefinition.sequence.filter { !isCompleted($0) }.reduce(0) { $0 + $1.estimatedMinutes }
    }

    public func isCompleted(_ test: TestDefinition) -> Bool {
        completedIDs.contains(test.id)
    }

    public func completionDate(for test: TestDefinition) -> Date? {
        completionDates[test.id]
    }

    /// Re-evaluates which tests are still fresh. Call when the app returns to the foreground.
    public func checkDueStatus() {
        let now = Date()
        completedIDs = Set(completionDates.compactMap { id, date in
            guard let expiry = Calendar.current.date(byAdding: .day, value: intervalDays, to: date) else { return nil }
            return now < expiry ? id : nil
        })
    }

    // MARK: - Completion

    public func completeOSDI(score: Double, severity: String) {
        osdiScore = score
        osdiSeverity = severity
        defaults.set(score, forKey: Key.osdiScore)
        defaults.set(severity, forKey: Key.osdiSeverity)
        markCompleted(.osdi)
    }

    public func completeLandolt(leftPoints: Int, rightPoints: Int) {
        let acuity = Double(leftPoints + rightPoints) / 2.0
        landoltAcuity = acuity
        defaults.set(acuity, forKey: Key.landoltAcuity)
        markCompleted(.landoltC)
    }

    public func resetTestDue() {
        for test in TestDefinition.sequence {
            defaults.removeObject(forKey: Key.completed(test.id))
        }
        completionDates = [:]
        checkDueStatus()
    }

    private func markCompleted(_ test: TestDefinition) {
        let now = Date()
        completionDates[test.id] = now
        defaults.set(now.timeIntervalSince1970, forKey: Key.completed(test.id))
        checkDueStatus()

        // The Lucid Score blends both results, so it only updates once both are fresh.
        if !isTestDue, let osdiScore, let landoltAcuity {
            LucidScoreEngine.shared.recordTestResults(cTestAcuity: landoltAcuity, osdiScore: osdiScore)
        }
    }
}
