import XCTest
@testable import FlybyNighterCore

final class ArcadeMusicTests: XCTestCase {
    func testEveryScoreHasDistinctMusicalStructureAndBoundedNotes() {
        let scores = AmbientBed.allCases.map(ArcadeMusic.score(for:))
        for (index, score) in scores.enumerated() {
            XCTAssertGreaterThanOrEqual(score.ticks, 64)
            XCTAssertTrue(score.notes.contains { $0.voice == .lead })
            XCTAssertTrue(score.notes.contains { $0.voice == .bass })
            XCTAssertTrue(score.notes.contains { $0.voice == .chord })
            XCTAssertGreaterThan(Set(score.notes.map(\.pitch)).count, 4)
            for note in score.notes {
                XCTAssertGreaterThanOrEqual(note.start, 0)
                XCTAssertGreaterThan(note.length, 0)
                XCTAssertLessThanOrEqual(note.start + note.length, score.ticks)
            }
            for other in scores.dropFirst(index + 1) { XCTAssertNotEqual(score, other) }
        }
        let title = ArcadeMusic.score(for: .title)
        XCTAssertGreaterThan(title.notes.filter { $0.voice == .lead }.count,
                             ArcadeMusic.score(for: .neonRift).notes.filter { $0.voice == .lead }.count)
    }

    func testRenderedLoopsAreDeterministicAudibleAndLeaveMixerHeadroom() {
        for bed in AmbientBed.allCases {
            let score = ArcadeMusic.score(for: bed)
            let pcm = score.render(sampleRate: 8_000)
            XCTAssertEqual(pcm.count, score.framesPerTick(sampleRate: 8_000) * score.ticks)
            XCTAssertEqual(pcm, score.render(sampleRate: 8_000))
            XCTAssertEqual(pcm.first, 0)
            XCTAssertEqual(pcm.last, 0)
            XCTAssertTrue(pcm.allSatisfy { $0.isFinite })
            let peak = pcm.map { abs($0) }.max() ?? 0
            XCTAssertGreaterThan(peak, 0.06)
            XCTAssertLessThanOrEqual(peak, Float(ArcadeMusic.peakLimit) + 0.000001)
            XCTAssertGreaterThan(pcm.filter { abs($0) > 0.005 }.count, pcm.count / 4)
        }
        XCTAssertLessThan(8 * 0.24 * 1.35 * 0.34 + ArcadeMusic.peakLimit, 1)
    }
}
