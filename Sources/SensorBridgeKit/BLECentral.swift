import CoreBluetooth
import Foundation

public struct BLEDiscovery: Sendable, Equatable {
    public let id: UUID
    public let name: String?
    public let rssi: Int

    public init(id: UUID, name: String?, rssi: Int) {
        self.id = id
        self.name = name
        self.rssi = rssi
    }
}

public enum BLECentralState: Sendable, Equatable {
    case unknown
    case resetting
    case unsupported
    case unauthorized
    case poweredOff
    case poweredOn
}

public final class BLECentral: NSObject, @unchecked Sendable {
    private let manager: CBCentralManager
    private var discoveryContinuation: AsyncStream<BLEDiscovery>.Continuation?
    private var stateContinuation: AsyncStream<BLECentralState>.Continuation?

    private var discovered: [UUID: CBPeripheral] = [:]

    public override init() {
        self.manager = CBCentralManager(delegate: nil, queue: nil)
        super.init()
        self.manager.delegate = self
    }

    public func stateStream() -> AsyncStream<BLECentralState> {
        AsyncStream { continuation in
            stateContinuation = continuation
            continuation.yield(mapState(manager.state))
            continuation.onTermination = { [weak self] _ in
                self?.stateContinuation = nil
            }
        }
    }

    public func scanStream(
        services: [CBUUID]? = nil,
        allowDuplicates: Bool = false
    ) -> AsyncStream<BLEDiscovery> {
        AsyncStream { continuation in
            discoveryContinuation = continuation

            let options: [String: Any] = [
                CBCentralManagerScanOptionAllowDuplicatesKey: allowDuplicates
            ]
            manager.scanForPeripherals(withServices: services, options: options)

            continuation.onTermination = { [weak self] _ in
                self?.manager.stopScan()
                self?.discoveryContinuation = nil
            }
        }
    }

    public func stopScan() {
        manager.stopScan()
    }

    public func connect(id: UUID) {
        guard let p = discovered[id] else { return }
        manager.connect(p, options: nil)
    }

    public func disconnect(id: UUID) {
        guard let p = discovered[id] else { return }
        manager.cancelPeripheralConnection(p)
    }

    private func mapState(_ state: CBManagerState) -> BLECentralState {
        switch state {
        case .unknown: return .unknown
        case .resetting: return .resetting
        case .unsupported: return .unsupported
        case .unauthorized: return .unauthorized
        case .poweredOff: return .poweredOff
        case .poweredOn: return .poweredOn
        @unknown default: return .unknown
        }
    }
}

extension BLECentral: CBCentralManagerDelegate {
    public func centralManagerDidUpdateState(_ central: CBCentralManager) {
        stateContinuation?.yield(mapState(central.state))
    }

    public func centralManager(
        _ central: CBCentralManager,
        didDiscover peripheral: CBPeripheral,
        advertisementData: [String: Any],
        rssi RSSI: NSNumber
    ) {
        discovered[peripheral.identifier] = peripheral
        discoveryContinuation?.yield(
            BLEDiscovery(
                id: peripheral.identifier,
                name: peripheral.name,
                rssi: RSSI.intValue
            )
        )
    }
}

