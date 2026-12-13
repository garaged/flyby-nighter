import XCTest
import FlybyNighterCore
@testable import FlybyNighterSpriteKit

final class LocalHighScoreStoreTests: XCTestCase {
    private var suiteName: String!
    private var userDefaults: UserDefaults!
    private var store: UserDefaultsHighScoreStore!

    override func setUp() {
        super.setUp()
        suiteName = "LocalHighScoreStoreTests.\(UUID().uuidString)"
        userDefaults = UserDefaults(suiteName: suiteName)
        userDefaults.removePersistentDomain(forName: suiteName)
        store = UserDefaultsHighScoreStore(
            userDefaults: userDefaults,
            keyPrefix: "test.best-score"
        )
    }

    override func tearDown() {
        userDefaults.removePersistentDomain(forName: suiteName)
        store = nil
        userDefaults = nil
        suiteName = nil
        super.tearDown()
    }

    func testScoresAreStoredSeparatelyPerRoute() {
        XCTAssertTrue(store.record(score: 1_200, for: .neonRift))
        XCTAssertTrue(store.record(score: 1_650, for: .glassTide))

        XCTAssertEqual(store.bestScore(for: .neonRift), 1_200)
        XCTAssertEqual(store.bestScore(for: .glassTide), 1_650)
    }

    func testExpansionRecordsAreIsolatedByRouteAndWidth() {
        let compact = UserDefaultsHighScoreStore(userDefaults: userDefaults,
            keyPrefix: "test.best-score", scoringVersion: FlightSpace.compact.scoringVersion)
        let wide = UserDefaultsHighScoreStore(userDefaults: userDefaults,
            keyPrefix: "test.best-score", scoringVersion: FlightSpace.wide.scoringVersion)
        XCTAssertTrue(compact.record(score: 900, for: .emberRelay))
        for (i, route) in RouteID.flightExpansion.enumerated() {
            XCTAssertTrue(compact.record(score: 2_000 + i, for: route))
            XCTAssertEqual(wide.bestScore(for: route), 0)
            XCTAssertTrue(wide.record(score: 3_000 + i, for: route))
        }
        let reopened = UserDefaultsHighScoreStore(userDefaults: userDefaults,
            keyPrefix: "test.best-score", scoringVersion: FlightSpace.compact.scoringVersion)
        for (i, route) in RouteID.flightExpansion.enumerated() {
            XCTAssertEqual(reopened.bestScore(for: route), 2_000 + i)
            XCTAssertEqual(wide.bestScore(for: route), 3_000 + i)
        }
        XCTAssertEqual(reopened.bestScore(for: .emberRelay), 900)
    }

    func testLowerOrEqualScoreDoesNotReplaceBest() {
        XCTAssertTrue(store.record(score: 1_400, for: .neonRift))
        XCTAssertFalse(store.record(score: 1_399, for: .neonRift))
        XCTAssertFalse(store.record(score: 1_400, for: .neonRift))

        XCTAssertEqual(store.bestScore(for: .neonRift), 1_400)
    }

    func testScorePersistsAcrossStoreInstances() {
        XCTAssertTrue(store.record(score: 2_100, for: .glassTide))

        let secondStore = UserDefaultsHighScoreStore(
            userDefaults: userDefaults,
            keyPrefix: "test.best-score"
        )

        XCTAssertEqual(secondStore.bestScore(for: .glassTide), 2_100)
    }

    func testResetClearsEveryRoute() {
        _ = store.record(score: 900, for: .neonRift)
        _ = store.record(score: 1_100, for: .glassTide)

        store.resetAll()

        XCTAssertEqual(store.bestScore(for: .neonRift), 0)
        XCTAssertEqual(store.bestScore(for: .glassTide), 0)
    }

    func testNegativeScoresAreSafeAndDoNotCreateABest() {
        XCTAssertFalse(store.record(score: -100, for: .neonRift))
        XCTAssertEqual(store.bestScore(for: .neonRift), 0)
    }
    func testVersionedRecordsPreserveLegacyAndResetBothNamespaces() {
        XCTAssertTrue(store.record(score: 1800, for: .neonRift))
        let advanced = UserDefaultsHighScoreStore(userDefaults: userDefaults,
            keyPrefix: "test.best-score", scoringVersion: "m9")
        XCTAssertEqual(advanced.bestScore(for: .neonRift), 0)
        XCTAssertEqual(advanced.legacyBestScore(for: .neonRift), 1800)
        XCTAssertTrue(advanced.record(score: 900, for: .neonRift))
        XCTAssertEqual(store.bestScore(for: .neonRift), 1800)
        XCTAssertEqual(advanced.bestScore(for: .neonRift), 900)
        let reopened = UserDefaultsHighScoreStore(userDefaults: userDefaults,
            keyPrefix: "test.best-score", scoringVersion: "m9")
        XCTAssertEqual(reopened.bestScore(for: .neonRift), 900)
        reopened.resetAll()
        XCTAssertEqual(store.bestScore(for: .neonRift), 0)
        XCTAssertEqual(advanced.bestScore(for: .neonRift), 0)
    }
    func testRevisedAndAdaptiveRecordsPreserveOriginalM11Scores() {
        let old = UserDefaultsHighScoreStore(userDefaults: userDefaults,
            keyPrefix: "test.best-score", scoringVersion: "m11-flight-400")
        let revised = UserDefaultsHighScoreStore(userDefaults: userDefaults,
            keyPrefix: "test.best-score", scoringVersion: FlightSpace.compact.scoringVersion)
        let adaptive = UserDefaultsHighScoreStore(userDefaults: userDefaults,
            keyPrefix: "test.best-score", scoringVersion: FlightSpace.mixedScoringVersion)
        XCTAssertTrue(old.record(score: 1000, for: .neonRift))
        XCTAssertTrue(revised.record(score: 1500, for: .neonRift))
        XCTAssertTrue(adaptive.record(score: 2000, for: .neonRift))
        XCTAssertEqual(old.bestScore(for: .neonRift), 1000)
        XCTAssertEqual(revised.bestScore(for: .neonRift), 1500)
        XCTAssertEqual(adaptive.bestScore(for: .neonRift), 2000)
        XCTAssertEqual(adaptive.bestScore(for: .glassTide), 0)
    }

    func testM11WidthRecordsDoNotOverwriteM9OrEachOther() {
        let m9 = UserDefaultsHighScoreStore(userDefaults: userDefaults,
            keyPrefix: "test.best-score", scoringVersion: "m9")
        let compact = UserDefaultsHighScoreStore(userDefaults: userDefaults,
            keyPrefix: "test.best-score", scoringVersion: "m11-flight-400")
        let wide = UserDefaultsHighScoreStore(userDefaults: userDefaults,
            keyPrefix: "test.best-score", scoringVersion: "m11-flight-1600")
        XCTAssertTrue(m9.record(score: 2000, for: .neonRift))
        XCTAssertTrue(compact.record(score: 1100, for: .neonRift))
        XCTAssertTrue(wide.record(score: 1500, for: .neonRift))
        XCTAssertEqual(m9.bestScore(for: .neonRift), 2000)
        XCTAssertEqual(compact.bestScore(for: .neonRift), 1100)
        XCTAssertEqual(wide.bestScore(for: .neonRift), 1500)
        XCTAssertEqual(wide.bestScore(for: .glassTide), 0)
        wide.resetAll()
        XCTAssertEqual(compact.bestScore(for: .neonRift), 1100)
        XCTAssertEqual(m9.bestScore(for: .neonRift), 2000)
        XCTAssertEqual(wide.bestScore(for: .neonRift), 0)
    }
}
