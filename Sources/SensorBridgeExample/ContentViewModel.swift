import Foundation
import SensorBridgeKit

@MainActor
final class ContentViewModel: ObservableObject {
    private let bridge: SensorBridge

    @Published var discoveries: [BLEDiscovery] = []
    @Published var bleStateText: String = "unknown"
    @Published var latestMotionText: String = "—"
    @Published var motionAvailable: Bool = false
    @Published var isScanning: Bool = false
    @Published var isMotionRunning: Bool = false

    private var stateTask: Task<Void, Never>?
    private var scanTask: Task<Void, Never>?
    private var motionTask: Task<Void, Never>?

    init(bridge: SensorBridge) {
        self.bridge = bridge
    }

    func start() async {
        motionAvailable = bridge.motion.isAvailable

        stateTask?.cancel()
        stateTask = Task { [bridge] in
            for await state in bridge.bluetooth.stateStream() {
                bleStateText = String(describing: state)
            }
        }
    }

    func toggleScan() {
        if isScanning {
            isScanning = false
            scanTask?.cancel()
            bridge.bluetooth.stopScan()
            return
        }

        discoveries.removeAll()
        isScanning = true

        scanTask?.cancel()
        scanTask = Task { [bridge] in
            for await d in bridge.bluetooth.scanStream(services: nil, allowDuplicates: false) {
                if let idx = discoveries.firstIndex(where: { $0.id == d.id }) {
                    discoveries[idx] = d
                } else {
                    discoveries.append(d)
                }
            }
        }
    }

    func toggleMotion() {
        guard motionAvailable else { return }

        if isMotionRunning {
            isMotionRunning = false
            motionTask?.cancel()
            return
        }

        isMotionRunning = true
        motionTask?.cancel()
        motionTask = Task { [bridge] in
            for await sample in bridge.motion.streamDeviceMotion(updateInterval: 1.0 / 30.0) {
                latestMotionText = String(
                    format: "r: %.3f  p: %.3f  y: %.3f",
                    sample.roll, sample.pitch, sample.yaw
                )
            }
        }
    }
}

