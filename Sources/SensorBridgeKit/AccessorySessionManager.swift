import ExternalAccessory
import Foundation
import ObjCInterop

public enum AccessorySessionState: Sendable, Equatable {
    case idle
    case open
    case closed
    case error(String)
}

public final class AccessorySessionManager: NSObject, @unchecked Sendable {
    private let manager: EAAccessoryManager
    private var session: EASession?

    private var ringBuffer = SBRingBuffer(capacity: 64 * 1024)
    private var readContinuation: AsyncStream<Data>.Continuation?
    private var stateContinuation: AsyncStream<AccessorySessionState>.Continuation?

    public override init() {
        self.manager = EAAccessoryManager.shared()
        super.init()
    }

    public func connectedAccessories() -> [EAAccessory] {
        manager.connectedAccessories
    }

    public func stateStream() -> AsyncStream<AccessorySessionState> {
        AsyncStream { continuation in
            stateContinuation = continuation
            continuation.yield(session == nil ? .idle : .open)
            continuation.onTermination = { [weak self] _ in
                self?.stateContinuation = nil
            }
        }
    }

    /// Opens an MFi accessory session.
    /// Note: host app must declare `UISupportedExternalAccessoryProtocols` in Info.plist.
    public func open(accessory: EAAccessory, protocolString: String) {
        close()

        guard let s = EASession(accessory: accessory, forProtocol: protocolString) else {
            stateContinuation?.yield(.error("Unable to create EASession (check protocol string + Info.plist)."))
            return
        }

        session = s

        s.inputStream?.delegate = self
        s.inputStream?.schedule(in: .current, forMode: .default)
        s.inputStream?.open()

        stateContinuation?.yield(.open)
    }

    public func close() {
        session?.inputStream?.close()
        session?.inputStream?.remove(from: .current, forMode: .default)
        session?.inputStream?.delegate = nil
        session = nil
        stateContinuation?.yield(.closed)
    }

    /// Streams raw bytes read from the accessory input stream.
    public func readStream() -> AsyncStream<Data> {
        AsyncStream { continuation in
            readContinuation = continuation
            continuation.onTermination = { [weak self] _ in
                self?.readContinuation = nil
            }
        }
    }

    public func stream(_ aStream: Stream, handle eventCode: Stream.Event) {
        guard aStream == session?.inputStream else { return }

        switch eventCode {
        case .hasBytesAvailable:
            drain()
        case .errorOccurred:
            let msg = aStream.streamError?.localizedDescription ?? "Unknown stream error"
            stateContinuation?.yield(.error(msg))
        case .endEncountered:
            stateContinuation?.yield(.closed)
        default:
            break
        }
    }

    private func drain() {
        guard let input = session?.inputStream else { return }

        var temp = [UInt8](repeating: 0, count: 4096)
        while input.hasBytesAvailable {
            let read = input.read(&temp, maxLength: temp.count)
            if read <= 0 { break }

            temp.withUnsafeBytes { bytes in
                ringBuffer.appendBytes(bytes.baseAddress, length: read)
            }

            // Pull everything currently in the ring buffer as one chunk.
            // This demonstrates using an ObjC ring buffer while keeping Swift async consumers.
            var out = [UInt8](repeating: 0, count: ringBuffer.count)
            let copied = ringBuffer.readBytes(&out, maxLength: out.count)
            if copied > 0 {
                readContinuation?.yield(Data(out.prefix(copied)))
            }
        }
    }
}

