import SensorBridgeKit
import SwiftUI

struct ContentView: View {
    @StateObject var viewModel: ContentViewModel

    var body: some View {
        NavigationStack {
            List {
                Section("CoreMotion") {
                    LabeledContent("Available", value: viewModel.motionAvailable ? "Yes" : "No")
                    LabeledContent("Latest", value: viewModel.latestMotionText)
                    Button(viewModel.isMotionRunning ? "Stop motion" : "Start motion") {
                        viewModel.toggleMotion()
                    }
                }

                Section("CoreBluetooth") {
                    LabeledContent("State", value: viewModel.bleStateText)
                    Button(viewModel.isScanning ? "Stop scan" : "Start scan") {
                        viewModel.toggleScan()
                    }

                    ForEach(viewModel.discoveries, id: \.id) { d in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(d.name ?? "Unnamed peripheral")
                                .font(.headline)
                            Text("\(d.id.uuidString)  RSSI: \(d.rssi)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Section("ExternalAccessory") {
                    Text("ExternalAccessory needs an MFi device + protocol string in Info.plist.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("SensorBridge")
        }
        .task { await viewModel.start() }
    }
}

