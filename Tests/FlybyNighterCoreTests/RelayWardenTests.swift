import XCTest
@testable import FlybyNighterCore

final class RelayWardenTests: XCTestCase {
    func testTelegraphOpeningAndDamageRules() {
        var boss = RelayWarden(health: 2)
        XCTAssertEqual(boss.initialEvent, .warning(lane: 0))
        XCTAssertEqual(boss.hit(), [.blocked])
        XCTAssertEqual(boss.advance(1.0), [])
        XCTAssertEqual(boss.phase, .warning)
        XCTAssertEqual(boss.advance(0.2), [.pulse(lane: 0)])
        XCTAssertEqual(boss.hit(), [.blocked])
        XCTAssertEqual(boss.advance(0.5), [.opening])
        XCTAssertEqual(boss.hit(), [.damaged(remaining: 1)])
        XCTAssertEqual(boss.advance(2.5), [.warning(lane: 1)])
        XCTAssertEqual(boss.advance(1.2), [.pulse(lane: 1)])
        XCTAssertEqual(boss.advance(0.5), [])
        XCTAssertEqual(boss.phase, .interval)
        XCTAssertEqual(boss.advance(0.8), [.warning(lane: 0)])
        XCTAssertEqual(boss.advance(1.2), [.pulse(lane: 0)])
        XCTAssertEqual(boss.advance(0.5), [.opening])
        XCTAssertEqual(boss.hit(), [.damaged(remaining: 0), .defeated])
        XCTAssertEqual(boss.hit(), [])
        XCTAssertEqual(boss.advance(10), [])
    }

    func testTimePartitionsPreserveEventsAndState() {
        var whole = RelayWarden()
        var partitioned = RelayWarden()
        let events = whole.advance(12)
        var splitEvents: [RelayWardenEvent] = []
        for _ in 0..<120 { splitEvents += partitioned.advance(0.1) }
        XCTAssertEqual(events, splitEvents)
        XCTAssertEqual(whole.phase, partitioned.phase)
        XCTAssertEqual(whole.lane, partitioned.lane)
        XCTAssertEqual(whole.timeRemaining, partitioned.timeRemaining, accuracy: 1e-9)
    }

    func testInvalidDeltaAndFreshRetry() {
        var boss = RelayWarden()
        let fresh = boss
        XCTAssertEqual(boss.advance(.nan), [])
        XCTAssertEqual(boss.advance(-1), [])
        XCTAssertEqual(boss.advance(RelayWarden.maximumDelta + 1), [])
        XCTAssertEqual(boss, fresh)
        _ = boss.advance(2)
        boss = RelayWarden()
        XCTAssertEqual(boss, fresh)
    }
}
