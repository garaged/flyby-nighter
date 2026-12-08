import Foundation

/// Owner-thread state for serialized asynchronous audio session requests.
struct AudioSessionGate {
    struct Request: Equatable {
        let generation: UInt64
        let active: Bool
    }
    private var generation: UInt64 = 0
    private var desired: Bool?
    private(set) var ready = false

    mutating func request(active: Bool) -> Request? {
        guard desired != active else { return nil }
        generation &+= 1
        desired = active
        ready = false
        return Request(generation: generation, active: active)
    }

    mutating func complete(_ request: Request, success: Bool) {
        guard request.generation == generation, desired == request.active else { return }
        ready = request.active && success
        if !success { desired = nil }
    }

    mutating func invalidate() {
        generation &+= 1
        desired = nil
        ready = false
    }
}
