import Foundation

/// Public facade used by host apps / the sample app.
public final class SensorBridge: Sendable {
    public let motion: MotionStreamer
    public let bluetooth: BLECentral
    public let accessory: AccessorySessionManager

    public init(
        motion: MotionStreamer = MotionStreamer(),
        bluetooth: BLECentral = BLECentral(),
        accessory: AccessorySessionManager = AccessorySessionManager()
    ) {
        self.motion = motion
        self.bluetooth = bluetooth
        self.accessory = accessory
    }
}

