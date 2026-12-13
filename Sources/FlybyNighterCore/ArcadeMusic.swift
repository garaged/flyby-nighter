import Foundation

/// Original note-level scores. Musical time uses sixteenth-note ticks, not
/// the game clock. The renderer is pure, deterministic and used only off-thread.
public struct ArcadeMusic: Equatable, Sendable {
    public enum Voice: Equatable, Sendable { case lead, bass, chord, kick, tick }
    public struct Note: Equatable, Sendable {
        public let start: Int
        public let length: Int
        public let pitch: Int
        public let voice: Voice
        public let gain: Double
    }

    public static let peakLimit: Double = 0.105
    public let bpm: Int
    public let ticks: Int
    public let notes: [Note]

    public static func score(for bed: AmbientBed) -> ArcadeMusic {
        let title = bed == .title
        let result = bed == .result
        let ember = bed == .emberRelay
        let glass = bed == .glassTide
        let expansion: (tempo: Int, roots: [Int])?
        switch bed {
        case .signalQuarry: expansion = (103, [48, 43, 46, 43])
        case .floodlockBasin: expansion = (96, [50, 48, 45, 43])
        case .copperSwitchback: expansion = (110, [45, 48, 50, 47])
        case .prismFoundry: expansion = (116, [52, 50, 48, 45])
        case .nightglassCrown: expansion = (108, [47, 43, 45, 42])
        default: expansion = nil
        }
        let defaultBPM = title ? 120 : (result ? 90 : (glass ? 100 : (ember ? 106 : 112)))
        let defaultRoots = title ? [45, 41, 48, 43, 45, 41, 43, 40] :
            (glass ? [50, 46, 53, 48] : (result ? [45, 41, 43, 45] : (ember ? [52, 48, 45, 47] : [45, 45, 41, 43])))
        let bpm = expansion?.tempo ?? defaultBPM
        let roots = expansion?.roots ?? defaultRoots
        var notes: [Note] = []
        func add(_ start: Int, _ length: Int, _ pitch: Int, _ voice: Voice, _ gain: Double) {
            notes.append(Note(start: start, length: length, pitch: pitch, voice: voice, gain: gain))
        }
        // Signature motif, arranged with a different answer in the second phrase.
        let motifs = [[69, 72, 76, 74, 72, 67], [65, 69, 72, 76, 72, 69],
                      [67, 72, 76, 79, 76, 72], [67, 71, 74, 76, 74, 71],
                      [69, 72, 76, 81, 79, 76], [65, 69, 72, 77, 76, 72],
                      [67, 71, 74, 79, 74, 71], [64, 68, 71, 76, 71, 68]]
        for (bar, root) in roots.enumerated() {
            let base = bar * 16
            let minor = [45, 50, 52].contains(root)
            let intervals = [0, minor ? 3 : 4, 7]
            let chordGain = title ? 0.16 : (glass ? 0.18 : 0.10)
            for interval in intervals {
                add(base, 15, root + 12 + interval, .chord, chordGain)
            }
            if result {
                add(base, 7, root, .bass, 0.18)
                add(base + 8, 7, root + 12 + intervals[2], .lead, 0.16)
                continue
            }
            for beat in 0..<4 {
                add(base + beat * 4, title ? 3 : 2, root + (beat == 3 ? 12 : 0), .bass, title ? 0.48 : 0.42)
                if !glass || beat.isMultiple(of: 2) {
                    add(base + beat * 4, 2, 36, .kick, title ? 0.31 : 0.20)
                }
                add(base + beat * 4 + 2, 1, 84, .tick, glass ? 0.07 : 0.11)
            }
            if title {
                let offsets = [0, 3, 6, 8, 11, 14]
                for i in offsets.indices {
                    add(base + offsets[i], i == 5 ? 2 : 3, motifs[bar][i], .lead, 0.44)
                }
            } else if glass {
                for (index, interval) in [0, 7, minor ? 3 : 4, 12].enumerated() {
                    add(base + index * 4, 3, root + 24 + interval, .lead, 0.19)
                }
            } else {
                add(base + 4, 2, root + 19, .lead, 0.16)
                add(base + 12, 2, root + 24, .lead, 0.12)
            }
        }
        return ArcadeMusic(bpm: bpm, ticks: roots.count * 16, notes: notes)
    }

    public func framesPerTick(sampleRate: Int) -> Int {
        max(1, Int((Double(sampleRate) * 15 / Double(bpm)).rounded()))
    }

    public func render(sampleRate: Int = 44_100) -> [Float] {
        guard (8_000...48_000).contains(sampleRate) else { return [] }
        let step = framesPerTick(sampleRate: sampleRate)
        var samples = [Float](repeating: 0, count: step * ticks)
        let tau = 2 * Double.pi
        for note in notes {
            let start = note.start * step
            let count = min(note.length * step, samples.count - start)
            guard count > 1 else { continue }
            let attack = max(1, min(count / 4, sampleRate / 100))
            let release = max(1, min(count / 2, sampleRate / 15))
            let frequency = 440 * pow(2, Double(note.pitch - 69) / 12)
            let increment = tau * frequency / Double(sampleRate)
            for frame in 0..<count {
                let t = Double(frame) / Double(sampleRate)
                let phase = increment * Double(frame)
                let envelope = min(1, Double(frame) / Double(attack), Double(count - 1 - frame) / Double(release))
                let wave: Double
                switch note.voice {
                case .lead: wave = sin(phase) + 0.24 * sin(2 * phase) + 0.10 * sin(3 * phase)
                case .bass: wave = sin(phase) + 0.32 * sin(2 * phase)
                case .chord: wave = sin(phase) + 0.12 * sin(2 * phase)
                case .kick: wave = sin(tau * (48 * t + 1.8 * (1 - exp(-35 * t)))) * exp(-16 * t)
                case .tick: wave = (sin(phase * 2.41) + 0.5 * sin(phase * 3.17)) * exp(-65 * t)
                }
                samples[start + frame] += Float(note.gain * envelope * wave)
            }
        }
        let peak = samples.reduce(Float(0)) { max($0, abs($1)) }
        guard peak > 0 else { return samples }
        // Leave headroom for eight maximum-gain effect voices, even at 100%.
        let target = Float(Self.peakLimit * (bpm == 120 ? 1 : 0.85))
        let scale = target / peak
        for i in samples.indices { samples[i] *= scale }
        return samples
    }
}
