import XCTest
import FlybyNighterCore
@testable import FlybyNighterSpriteKit

final class TouchCombatInputTests: XCTestCase {
    func testSecondContactAimsWithoutStoppingMovementOrFire() {
        var input = TouchCombatInput<Int>()
        input.begin(1, at: Vector2(x: 120))
        input.begin(2, at: Vector2())
        input.move(2, to: Vector2(y: 80))
        let sample = input.sample(player: Vector2())
        XCTAssertEqual(sample, GameInput(movement: Vector2(x: 1), isFiring: true, aim: .up))
        XCTAssertEqual(input.sample(player: Vector2(x: 60)).movement.x, 0.5)
        input.end(2)
        XCTAssertEqual(input.sample(player: Vector2()).aim, .forward)
        XCTAssertTrue(input.sample(player: Vector2()).isFiring)
        input.end(1)
        XCTAssertEqual(input.sample(player: Vector2()), GameInput())
    }

    func testPrimaryReleaseClearsSecondaryAndUnownedContacts() {
        var input = TouchCombatInput<Int>()
        input.begin(1, at: Vector2())
        input.begin(2, at: Vector2())
        input.begin(3, at: Vector2())
        input.end(3)
        XCTAssertTrue(input.sample(player: Vector2()).isFiring)
        input.end(1)
        input.move(2, to: Vector2(x: -100))
        XCTAssertEqual(input.sample(player: Vector2()), GameInput())
        input.begin(4, at: Vector2(y: 60))
        input.reset()
        XCTAssertEqual(input.sample(player: Vector2()), GameInput())
    }
}
