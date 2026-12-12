import Foundation

/// Real platform seam: confidence windows, never audio samples, cross into the lifecycle controller.
public protocol MusicScoreSource: AnyObject {
    var onScore: ((Double, Double) -> Void)? { get set }
    var onFailure: (() -> Void)? { get set }
    func start() throws
    func stop()
}

public enum MusicCaptureError: Error {
    case unavailable
}

public enum MusicDetectionStatus: Equatable, Sendable {
    case off, suspended, monitoring, unavailable
}

/// Times out a stalled classifier only after it has produced at least one result.
struct MusicResultWatchdog {
    private(set) var lastResultAt: TimeInterval?
    let timeout: TimeInterval

    init(timeout: TimeInterval = 5) { self.timeout = timeout }

    mutating func recordResult(at time: TimeInterval) {
        lastResultAt = time
    }

    func hasTimedOut(at time: TimeInterval) -> Bool {
        guard let lastResultAt else { return false }
        return time - lastResultAt > timeout
    }
}
