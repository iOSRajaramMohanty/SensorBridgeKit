import CoreMotion
import Foundation

public struct MotionSample: Sendable, Equatable {
    public let timestamp: TimeInterval
    public let roll: Double
    public let pitch: Double
    public let yaw: Double

    public init(timestamp: TimeInterval, roll: Double, pitch: Double, yaw: Double) {
        self.timestamp = timestamp
        self.roll = roll
        self.pitch = pitch
        self.yaw = yaw
    }
}

public final class MotionStreamer: @unchecked Sendable {
    private let manager: CMMotionManager
    private let queue: OperationQueue

    public init(manager: CMMotionManager = CMMotionManager()) {
        self.manager = manager
        self.queue = OperationQueue()
        self.queue.name = "com.sensorbridge.motion"
        self.queue.qualityOfService = .userInitiated
    }

    public var isAvailable: Bool {
        manager.isDeviceMotionAvailable
    }

    public func streamDeviceMotion(
        updateInterval: TimeInterval = 1.0 / 50.0
    ) -> AsyncStream<MotionSample> {
        AsyncStream { continuation in
            guard manager.isDeviceMotionAvailable else {
                continuation.finish()
                return
            }

            manager.deviceMotionUpdateInterval = updateInterval

            manager.startDeviceMotionUpdates(to: queue) { motion, _ in
                guard let motion else { return }
                let attitude = motion.attitude
                continuation.yield(
                    MotionSample(
                        timestamp: motion.timestamp,
                        roll: attitude.roll,
                        pitch: attitude.pitch,
                        yaw: attitude.yaw
                    )
                )
            }

            continuation.onTermination = { [weak manager] _ in
                manager?.stopDeviceMotionUpdates()
            }
        }
    }
}

