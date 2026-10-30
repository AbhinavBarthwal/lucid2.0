import Foundation

struct DailyExerciseRecord: Codable {
    var date: Date
    var completedSeconds: Int
    var goalSeconds: Int
}

@MainActor
class ExerciseDataManager {
    static let shared = ExerciseDataManager()

    func updateDailyGoal(newGoalInSeconds: Int) {
        let user = SwiftDataManager.shared.getOrCreateUser()
        user.dailyExerciseGoal = newGoalInSeconds

        do {
            try SwiftDataManager.shared.context.save()
            NotificationManager.shared.scheduleExerciseReminders()
        } catch {
            print("Failed to update daily goal: \(error)")
        }
    }

    func fetchTodayRecord() -> DailyExerciseRecord {
        let user = SwiftDataManager.shared.getOrCreateUser()
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: Date())
        let end = calendar.date(byAdding: .day, value: 1, to: start)!

        let totalSeconds = SwiftDataManager.shared.fetchExerciseSessions()
            .filter { $0.startingDate >= start && $0.startingDate < end }
            .reduce(0) { $0 + $1.durationSeconds }

        return DailyExerciseRecord(
            date: Date(),
            completedSeconds: totalSeconds,
            goalSeconds: user.dailyExerciseGoal
        )
    }
}
