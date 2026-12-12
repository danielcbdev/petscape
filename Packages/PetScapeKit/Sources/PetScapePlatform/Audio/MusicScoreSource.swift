import Foundation

/// Real platform seam: confidence windows, never audio samples, cross into the lifecycle controller.
public protocol MusicScoreSource: AnyObject {
    var onScore: ((Double, Double) -> Void)? { get set }
    var onFailure: ((MusicCaptureFailure) -> Void)? { get set }
    func start() throws
    func stop()
}

public enum MusicCaptureError: Error {
    case unavailable
}

/// Why a running capture stopped. Controls whether the controller may restart it automatically.
public enum MusicCaptureFailure: Equatable, Sendable {
    /// The default output device or tap format changed; a fresh capture is needed.
    case outputChanged
    /// The classifier produced results, then stopped for longer than the watchdog allows.
    case stalled
    /// Sound analysis or buffer conversion failed.
    case analysisFailed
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
