import XCTest
@testable import FlybyNighterSpriteKit

final class AudioSessionGateTests: XCTestCase {
    func testLateActivationCannotOverrideMuteOrPause() throws {
        var gate = AudioSessionGate()
        let start = try XCTUnwrap(gate.request(active: true))
        XCTAssertFalse(gate.ready)
        XCTAssertNil(gate.request(active: true))
        let stop = try XCTUnwrap(gate.request(active: false))
        gate.complete(start, success: true)
        XCTAssertFalse(gate.ready)
        gate.complete(stop, success: true)
        XCTAssertFalse(gate.ready)
        let resume = try XCTUnwrap(gate.request(active: true))
        gate.complete(resume, success: true)
        XCTAssertTrue(gate.ready)
    }

    func testInterruptionAndFailureInvalidateOldWork() throws {
        var gate = AudioSessionGate()
        let pending = try XCTUnwrap(gate.request(active: true))
        gate.invalidate()
        gate.complete(pending, success: true)
        XCTAssertFalse(gate.ready)
        let failed = try XCTUnwrap(gate.request(active: true))
        gate.complete(failed, success: false)
        XCTAssertFalse(gate.ready)
        let retry = try XCTUnwrap(gate.request(active: true))
        gate.complete(retry, success: true)
        XCTAssertTrue(gate.ready)
    }
}
