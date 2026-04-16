import SensorBridgeKit
import SwiftUI

@main
struct SensorBridgeExampleApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: .init(bridge: SensorBridge()))
        }
    }
}

