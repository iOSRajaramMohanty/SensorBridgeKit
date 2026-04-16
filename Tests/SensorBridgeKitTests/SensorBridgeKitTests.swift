import XCTest
@testable import SensorBridgeKit

final class SensorBridgeKitTests: XCTestCase {
    func testFacadeInitializes() {
        let bridge = SensorBridge()
        XCTAssertNotNil(bridge.motion)
        XCTAssertNotNil(bridge.bluetooth)
        XCTAssertNotNil(bridge.accessory)
    }
}

