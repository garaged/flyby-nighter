import Foundation

/// Bounded logical voice allocation. Times are supplied by the adapter.
public struct AudioVoiceBudget: Equatable, Sendable {
    private struct Voice: Equatable, Sendable {
        var until: TimeInterval = 0
        var priority: Int = 0
    }
    private var voices: [Voice]

    public init(capacity: Int) {
        voices = Array(repeating: Voice(), count: max(0, min(capacity, 32)))
    }

    /// Returns a voice to start or replace. Equal-priority busy voices are not
    /// interrupted; important events may replace the least important voice.
    public mutating func reserve(now: TimeInterval, duration: TimeInterval, priority: Int) -> Int? {
        guard now.isFinite, duration.isFinite, duration > 0, (now + duration).isFinite else { return nil }
        let available = voices.indices.first { voices[$0].until <= now }
        let victim = voices.indices.min { voices[$0].priority < voices[$1].priority }
        guard let index = available ?? victim, available != nil || voices[index].priority < priority else { return nil }
        voices[index] = Voice(until: now + duration, priority: priority)
        return index
    }

    public mutating func reset() {
        for index in voices.indices { voices[index] = Voice() }
    }
}
