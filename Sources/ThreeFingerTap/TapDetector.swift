import Foundation

public class TapDetector {
    public static let shared = TapDetector()

    public var isEnabled = true
    public var onTapDetected: () -> Void = { MiddleClickEmitter.emit() }

    public init() {}

    // Tunable thresholds
    private let maxFingerArrivalSpread: Double = 0.05  // 50ms — all 3 fingers must appear within this window
    private let maxTapDuration: Double = 0.30           // 300ms — total touch-to-release time
    private let maxMovementThreshold: Float = 0.01      // normalized trackpad units

    private struct TouchInfo {
        let pathIndex: Int32
        let startPosition: MTVector2
        let startTime: Double
    }

    private enum State {
        case idle
        case tracking
    }

    private var state: State = .idle
    private var activeTouches: [Int32: TouchInfo] = [:]
    private var threeFingerTime: Double = 0
    private var maxFingersSeen: Int = 0

    public func processFrame(contacts: [MTContact], timestamp: Double) {
        guard isEnabled else { return }

        // Gather currently touching fingers (state 4=makeTouch, 5=touching)
        let touchingContacts = contacts.filter { $0.state >= 4 && $0.state <= 5 }
        let allContacts = contacts.filter { $0.state >= 4 && $0.state <= 7 }

        // Track max fingers seen in this gesture
        if allContacts.count > maxFingersSeen {
            maxFingersSeen = allContacts.count
        }

        // Cancel if more than 3 fingers
        if maxFingersSeen > 3 {
            reset()
            return
        }

        // Register new fingers
        for contact in touchingContacts {
            if activeTouches[contact.pathIndex] == nil {
                activeTouches[contact.pathIndex] = TouchInfo(
                    pathIndex: contact.pathIndex,
                    startPosition: contact.normalizedPosition,
                    startTime: timestamp
                )
            }
        }

        print("  🔎 state=\(state) active=\(activeTouches.count) touching=\(touchingContacts.count) maxSeen=\(maxFingersSeen)")

        switch state {
        case .idle:
            if activeTouches.count == 3 {
                // Check all 3 appeared within the arrival spread
                let times = activeTouches.values.map(\.startTime)
                let spread = (times.max() ?? 0) - (times.min() ?? 0)
                if spread <= maxFingerArrivalSpread {
                    state = .tracking
                    threeFingerTime = timestamp
                } else {
                    reset()
                }
            }

        case .tracking:
            // Check movement — if any finger moved too much, cancel (it's a swipe)
            for contact in allContacts {
                if let info = activeTouches[contact.pathIndex] {
                    let dx = contact.normalizedPosition.x - info.startPosition.x
                    let dy = contact.normalizedPosition.y - info.startPosition.y
                    let distance = sqrtf(dx * dx + dy * dy)
                    if distance > maxMovementThreshold {
                        reset()
                        return
                    }
                }
            }

            // Check timeout
            if timestamp - threeFingerTime > maxTapDuration {
                reset()
                return
            }

            // Check if all fingers released
            if touchingContacts.isEmpty && activeTouches.count == 3 {
                let firstTouch = activeTouches.values.map(\.startTime).min() ?? 0
                let totalDuration = timestamp - firstTouch
                if totalDuration <= maxTapDuration {
                    print("  ✅ TAP DETECTED! duration=\(totalDuration)")
                    onTapDetected()
                } else {
                    print("  ⏱ too slow: \(totalDuration)")
                }
                reset()
            }
        }

        // Clean up if no contacts at all
        if contacts.isEmpty || allContacts.isEmpty {
            reset()
        }
    }

    private func reset() {
        state = .idle
        activeTouches.removeAll()
        threeFingerTime = 0
        maxFingersSeen = 0
    }
}
