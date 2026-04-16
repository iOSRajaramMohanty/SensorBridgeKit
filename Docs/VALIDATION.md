# Validation & Integration

## Quick validation (CI-friendly)

From `SensorBridgeKit/`:

```bash
swift test
```

This validates:
- Swift targets compile
- Objective‑C target (`ObjCInterop`) compiles + links
- Public API is loadable from a client target

## Validate on a device (recommended)

1. Open `SensorBridgeKit/Package.swift` in Xcode
2. Scheme: `SensorBridgeExample`
3. Run on a real iPhone

Checklist:
- **CoreMotion**: tap *Start motion* → values update continuously
- **CoreBluetooth**: tap *Start scan* → nearby peripherals appear

## ExternalAccessory validation (requires MFi hardware)

To exercise `AccessorySessionManager.open(...)`, you need:
- A real MFi accessory that exposes a protocol string
- The protocol string declared in the host app `Info.plist`:
  - Key: `UISupportedExternalAccessoryProtocols`
  - Value: array of strings (your supported protocols)

Expected behavior:
- Session opens and `.open` is emitted on the state stream
- Incoming bytes are delivered via `readStream()`

## Memory & concurrency validation (interview-ready)

Run the sample app while motion streaming + BLE scanning, then check:

- **Leaks** (Instruments): no persistent leaked allocations after start/stop cycles
- **Allocations**: memory stays bounded over time (ring buffer is capped)
- **Threading**:
  - start/stop buttons don’t hang UI
  - repeated toggles don’t spawn runaway tasks

## How this helps other projects

### Use as an SDK dependency

Option A (local path in Xcode):
- File → Add Package Dependencies…
- Add local package: select the `SensorBridgeKit/` folder

Option B (git URL):
- push `SensorBridgeKit/` to a repo and add by URL

Then import in the app:

```swift
import SensorBridgeKit
```

### Adopt the patterns even if you don’t use the code directly

- **AsyncStream sensor APIs**: clean streaming + cancellation surface
- **Objective‑C interop in SwiftPM**: public headers + ARC-managed implementation
- **Bounded buffering**: avoids unbounded memory growth on long-running streams

