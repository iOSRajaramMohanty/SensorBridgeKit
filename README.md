# SensorBridgeKit (SDK + Sample App)

An iOS-focused Swift Package that demonstrates:

- Swift + Objective‑C interoperability (`ObjCInterop` target)
- ARC/memory-safety patterns (delegate/closure hygiene, bounded buffering)
- Concurrency with Swift Concurrency (`async/await`, `Task`, `actors`)
- CoreBluetooth (BLE scanning/connecting + characteristic notifications)
- ExternalAccessory (MFi accessory session scaffolding)
- CoreMotion (device motion streaming)

## Docs

- Validation & integration: `Docs/VALIDATION.md`
- Architecture + diagrams: `Docs/ARCHITECTURE.md`

## Open & run the sample app

1. Open `SensorBridgeKit/Package.swift` in Xcode.
2. Choose the `SensorBridgeExample` scheme.
3. Run on a real iPhone (BLE + motion work best on device).

## Add to another project

In Xcode:
- File → Add Package Dependencies…
- Add either:
  - a local package (select the `SensorBridgeKit/` folder), or
  - a git URL (if you publish it)

Then:

```swift
import SensorBridgeKit
```

## Notes for ExternalAccessory

`ExternalAccessory` requires you to declare supported protocol strings in the host app’s `Info.plist` (`UISupportedExternalAccessoryProtocols`).
The sample app includes the session code path, but you must provide a real MFi accessory + protocol string to fully exercise it.

