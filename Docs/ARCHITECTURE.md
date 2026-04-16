# Architecture

This package is intentionally split into:
- a **Swift SDK** (`SensorBridgeKit`)
- a small **Objective‑C interop module** (`ObjCInterop`) to demonstrate ARC + bridging
- a **sample iOS app** (`SensorBridgeExample`) that exercises the SDK

## High-level architecture diagram

```mermaid
flowchart TB
  subgraph HostApp["Host App"]
    UI["SwiftUI / UIKit UI"]
    VM["ViewModel / App State"]
  end

  subgraph SDK["SensorBridgeKit (Swift)"]
    Facade["SensorBridge (Facade)"]
    Motion["MotionStreamer<br/>CoreMotion"]
    BLE["BLECentral<br/>CoreBluetooth"]
    EA["AccessorySessionManager<br/>ExternalAccessory"]
  end

  subgraph ObjC["ObjCInterop (Objective‑C)"]
    Ring["SBRingBuffer<br/>bounded bytes"]
  end

  subgraph iOS["iOS Frameworks"]
    CM["CoreMotion"]
    CB["CoreBluetooth"]
    EAFW["ExternalAccessory"]
  end

  UI --> VM --> Facade
  Facade --> Motion
  Facade --> BLE
  Facade --> EA

  Motion --> CM
  BLE --> CB
  EA --> EAFW

  EA --> Ring
```

## Sequence flow diagrams

### CoreMotion streaming (AsyncStream)

```mermaid
sequenceDiagram
  autonumber
  participant UI as UI (Sample App)
  participant VM as ViewModel
  participant Motion as MotionStreamer
  participant CM as CMMotionManager

  UI->>VM: Tap "Start motion"
  VM->>Motion: streamDeviceMotion()
  Motion->>CM: startDeviceMotionUpdates(queue)
  loop while running
    CM-->>Motion: deviceMotion update callback
    Motion-->>VM: AsyncStream yield(MotionSample)
    VM-->>UI: publish latestMotionText
  end
  UI->>VM: Tap "Stop motion"
  VM-->>Motion: cancel Task
  Motion->>CM: stopDeviceMotionUpdates()
```

### BLE scanning (CoreBluetooth)

```mermaid
sequenceDiagram
  autonumber
  participant UI as UI (Sample App)
  participant VM as ViewModel
  participant BLE as BLECentral
  participant CB as CBCentralManager

  UI->>VM: Tap "Start scan"
  VM->>BLE: scanStream()
  BLE->>CB: scanForPeripherals()
  loop while scanning
    CB-->>BLE: didDiscover(peripheral, RSSI)
    BLE-->>VM: AsyncStream yield(BLEDiscovery)
    VM-->>UI: update list of peripherals
  end
  UI->>VM: Tap "Stop scan"
  VM->>BLE: stopScan()
  BLE->>CB: stopScan()
```

### ExternalAccessory input streaming (Objective‑C ring buffer + AsyncStream)

```mermaid
sequenceDiagram
  autonumber
  participant Host as Host App
  participant EA as AccessorySessionManager
  participant Stream as InputStream
  participant Ring as SBRingBuffer (ObjC)

  Host->>EA: open(accessory, protocolString)
  EA->>Stream: schedule/open input stream
  loop bytes available
    Stream-->>EA: hasBytesAvailable event
    EA->>Stream: read(temp buffer)
    EA->>Ring: appendBytes(...)
    EA->>Ring: readBytes(...)
    EA-->>Host: AsyncStream yield(Data)
  end
  Host->>EA: close()
  EA->>Stream: close/remove/delegate nil
```

