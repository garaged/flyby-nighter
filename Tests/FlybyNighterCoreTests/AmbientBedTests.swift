import XCTest
@testable import FlybyNighterCore

final class AmbientBedTests: XCTestCase {
    func testStateAndRouteSelectDistinctBeds() {
        XCTAssertEqual(AmbientBed.select(runState: .title, route: .glassTide), .title)
        XCTAssertEqual(AmbientBed.select(runState: .playing, route: .glassTide), .glassTide)
        XCTAssertEqual(AmbientBed.select(runState: .playing, route: .neonRift), .neonRift)
        XCTAssertEqual(AmbientBed.select(runState: .failed, route: .neonRift), .result)
        XCTAssertEqual(AmbientBed.select(runState: .completed, route: .glassTide), .result)
    }

    func testSamplesArePeriodicBoundedAndHandleInvalidInput() {
        for bed in AmbientBed.allCases {
            XCTAssertEqual(bed.sample(at: 0), bed.sample(at: 4), accuracy: 1e-12)
            XCTAssertEqual(bed.sample(at: .nan), 0)
            for i in 0..<400 {
                XCTAssertLessThanOrEqual(abs(bed.sample(at: Double(i) / 100)), 0.061)
            }
        }
    }
}
