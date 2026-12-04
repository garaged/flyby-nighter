import XCTest
@testable import FlybyNighterCore

final class AudioVoiceBudgetTests: XCTestCase {
    func testPriorityAndBoundedPolyphony() {
        var budget = AudioVoiceBudget(capacity: 2)
        XCTAssertEqual(budget.reserve(now: 1, duration: 1, priority: 1), 0)
        XCTAssertEqual(budget.reserve(now: 1, duration: 2, priority: 1), 1)
        XCTAssertNil(budget.reserve(now: 1.1, duration: 1, priority: 1))
        XCTAssertEqual(budget.reserve(now: 1.1, duration: 1, priority: 3), 0)
        XCTAssertNil(budget.reserve(now: 1.2, duration: 1, priority: 0))
        XCTAssertEqual(budget.reserve(now: 3, duration: 1, priority: 1), 0)
    }
    func testResetAndInvalidTime() {
        var budget = AudioVoiceBudget(capacity: 1)
        XCTAssertNil(budget.reserve(now: .nan, duration: 1, priority: 1))
        XCTAssertNil(budget.reserve(now: 1, duration: 0, priority: 1))
        XCTAssertEqual(budget.reserve(now: 1, duration: 3, priority: 1), 0)
        budget.reset()
        XCTAssertEqual(budget.reserve(now: 1, duration: 1, priority: 1), 0)
        var empty = AudioVoiceBudget(capacity: 0)
        XCTAssertNil(empty.reserve(now: 1, duration: 1, priority: 1))
    }
}
