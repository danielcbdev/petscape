import PetScapeCore

/// Opt-in lifecycle, generation fence and session hysteresis. No hardware is touched by initialization.
@MainActor
public final class MusicDetectionController {
    public private(set) var status: MusicDetectionStatus = .off
    public var onStatusChange: ((MusicDetectionStatus) -> Void)?
    public var onMusicChange: ((Bool) -> Void)?
    private let source: any MusicScoreSource
    private var detector = MusicSessionDetector()
    private var generation = 0
    private var isRunning = false
    private var requiresSilenceOnStart = false
    private var failed = false
    private var didLogFirstClassification = false
    /// True once the current capture delivered a classifier result. A failure without one is not
    /// retried automatically, so a capture that can never work cannot restart in a loop.
    private var receivedResultSinceStart = false
    private var lastRequest = (enabled: false, canRun: false)

    public init(source: any MusicScoreSource = SystemMusicScoreSource()) { self.source = source }

    public func update(enabled: Bool, canRun: Bool) {
        lastRequest = (enabled, canRun)
        if enabled, failed {
            setStatus(.unavailable)
            return
        }
        guard enabled, canRun else {
            if isRunning { stop() }
            if !enabled { failed = false }
            setStatus(enabled ? .suspended : .off)
            return
        }
        guard !isRunning, !failed else { return }
        generation += 1
        let token = generation
        detector.reset(requireSilence: requiresSilenceOnStart)
        didLogFirstClassification = false
        receivedResultSinceStart = false
        isRunning = true
        source.onScore = { [weak self] confidence, duration in
            guard let self, self.isRunning, self.generation == token else { return }
            self.receivedResultSinceStart = true
            if !self.didLogFirstClassification {
                self.didLogFirstClassification = true
                Log.permissions.notice("System audio classifier produced its first result")
            }
            let edge = self.detector.observe(confidence: confidence, duration: duration)
            self.requiresSilenceOnStart = self.detector.isPlaying || self.detector.isAwaitingSilence
            if let edge { self.onMusicChange?(edge) }
        }
        source.onFailure = { [weak self] failure in
            guard let self, self.isRunning, self.generation == token else { return }
            self.handle(failure)
        }
        do {
            try source.start()
            guard isRunning, generation == token else { return }
            Log.permissions.notice("System audio capture source started")
            setStatus(.monitoring)
        } catch {
            Log.permissions.error("System audio capture source failed to start")
            failed = true
            stop()
            setStatus(.unavailable)
        }
    }

    /// Retries a failed or silent capture after an explicit lifecycle/user recovery action.
    /// The persisted opt-in stays unchanged. Music that is already playing counts as a new session,
    /// because the user asked to detect again; only suspension keeps the require-silence latch.
    public func retry(enabled: Bool, canRun: Bool) {
        failed = false
        if isRunning { stop() }
        requiresSilenceOnStart = false
        update(enabled: enabled, canRun: canRun)
    }

    private func handle(_ failure: MusicCaptureFailure) {
        let recoverable = failure == .outputChanged || receivedResultSinceStart
        // Mark failure before notifying Runtime: its render refresh may reenter update().
        failed = true
        stop()
        guard recoverable else {
            Log.permissions.error("System audio capture failed before producing a result")
            setStatus(.unavailable)
            return
        }
        Log.permissions.notice("System audio capture is restarting after an interruption")
        failed = false
        requiresSilenceOnStart = false
        update(enabled: lastRequest.enabled, canRun: lastRequest.canRun)
    }

    public func stop() {
        generation += 1
        source.onScore = nil
        source.onFailure = nil
        if isRunning { source.stop() }
        isRunning = false
        let wasPlaying = detector.isPlaying
        detector.reset(requireSilence: requiresSilenceOnStart)
        setStatus(.off)
        if wasPlaying { onMusicChange?(false) }
    }

    private func setStatus(_ value: MusicDetectionStatus) {
        guard status != value else { return }
        status = value
        onStatusChange?(value)
    }

    isolated deinit { source.stop() }
}
