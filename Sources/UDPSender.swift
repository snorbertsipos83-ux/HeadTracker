import Foundation
import Network

/// Küldi a fej helyzetét az opentracknek ("UDP over network" bemenet).
/// Formátum: 6 darab 64 bites lebegőpontos szám (little-endian), sorrendben:
/// X, Y, Z (cm), Yaw, Pitch, Roll (fok) = összesen 48 bájt.
final class UDPSender {
    private let connection: NWConnection
    private let queue = DispatchQueue(label: "udp.sender")

    init?(host: String, port: UInt16) {
        let trimmed = host.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty, let nwPort = NWEndpoint.Port(rawValue: port) else { return nil }
        connection = NWConnection(host: NWEndpoint.Host(trimmed), port: nwPort, using: .udp)
        connection.start(queue: queue)
    }

    func send(x: Double, y: Double, z: Double, yaw: Double, pitch: Double, roll: Double) {
        var data = Data(capacity: 48)
        for value in [x, y, z, yaw, pitch, roll] {
            var bits = value.bitPattern.littleEndian
            withUnsafeBytes(of: &bits) { data.append(contentsOf: $0) }
        }
        connection.send(content: data, completion: .contentProcessed { _ in })
    }

    func cancel() {
        connection.cancel()
    }
}
