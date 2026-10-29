import XCTest
@testable import Lucid2_0

final class ScreenTimeServiceTests: XCTestCase {
    private let service = ScreenTimeService.shared

    private func block(from: (Int, Int), to: (Int, Int), enabled: Bool = true) -> ScheduledBlock {
        ScheduledBlock(
            fromHour: from.0, fromMinute: from.1,
            toHour: to.0, toMinute: to.1,
            days: Set(Weekday.allCases),
            isEnabled: enabled
        )
    }

    private func minutesSinceMidnight() -> Int {
        let c = Calendar.current.dateComponents([.hour, .minute], from: Date())
        return (c.hour ?? 0) * 60 + (c.minute ?? 0)
    }

    func testDisabledBlockIsNeverActive() {
        XCTAssertFalse(service.isBlockActiveNow(block(from: (0, 0), to: (23, 59), enabled: false)))
    }

    func testSameDayRangeContainingNowIsActive() {
        let now = minutesSinceMidnight()
        guard now >= 1, now < 23 * 60 + 58 else { return } // avoid midnight-edge flakiness
        let from = now - 1, to = now + 1
        XCTAssertTrue(service.isBlockActiveNow(block(from: (from / 60, from % 60), to: (to / 60, to % 60))))
    }

    func testDefaultDurationIsFortyFiveMinutes() {
        XCTAssertEqual(AppBlockingViewModel.defaultBlockDuration, 45 * 60)
    }
}
