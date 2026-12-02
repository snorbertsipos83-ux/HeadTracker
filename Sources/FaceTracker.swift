import ARKit
import Combine
import UIKit

/// A Face ID (TrueDepth) kamerával követi a fejet, és elküldi a helyzetét a PC-nek.
@MainActor
final class FaceTracker: NSObject, ObservableObject {

    struct Pose {
        var x = 0.0, y = 0.0, z = 0.0          // elmozdulás, cm
        var yaw = 0.0, pitch = 0.0, roll = 0.0 // elfordulás, fok
    }

    @Published var isTracking = false
    @Published var pose = Pose()
    @Published var statusText = "Leállítva"

    let isSupported = ARFaceTrackingConfiguration.isSupported

    private let session = ARSession()
    private var sender: UDPSender?
    private var reference: simd_float4x4?   // a "középre állított" fejhelyzet
    private var recenterRequested = true
    private var lastUIUpdate: TimeInterval = 0

    override init() {
        super.init()
        session.delegate = self   // a delegate a fő szálon fut (60x / mp, ez bőven elfér)
    }

    func start(host: String, port: UInt16) {
        guard isSupported else {
            statusText = "Ez a készülék nem tud arcot követni"
            return
        }
        guard let newSender = UDPSender(host: host, port: port) else {
            statusText = "Hibás IP-cím vagy port"
            return
        }
        sender = newSender

        let config = ARFaceTrackingConfiguration()
        config.maximumNumberOfTrackedFaces = 1
        config.isLightEstimationEnabled = false
        session.run(config, options: [.resetTracking, .removeExistingAnchors])

        recenterRequested = true
        isTracking = true
        statusText = "Indul…"
        UIApplication.shared.isIdleTimerDisabled = true   // ne aludjon el a kijelző
    }

    func stop() {
        session.pause()
        sender?.cancel()
        sender = nil
        isTracking = false
        statusText = "Leállítva"
        UIApplication.shared.isIdleTimerDisabled = false
    }

    /// A jelenlegi fejhelyzet lesz a nulla (egyenesen előre néző) helyzet.
    func recenter() {
        recenterRequested = true
    }

    // MARK: - Feldolgozás

    fileprivate func process(frame: ARFrame) {
        guard isTracking else { return }

        guard let face = frame.anchors.compactMap({ $0 as? ARFaceAnchor }).first,
              face.isTracked else {
            updateUI(status: "Nem látom az arcod")
            return
        }

        // A fej helyzete a kamerához képest
        let head = simd_mul(simd_inverse(frame.camera.transform), face.transform)

        if recenterRequested || reference == nil {
            reference = head
            recenterRequested = false
        }
        guard let reference else { return }

        // A fej helyzete a középre állított helyzethez képest (a fej saját tengelyei szerint)
        let relative = simd_mul(simd_inverse(reference), head)

        let angles = Self.eulerDegrees(from: relative)
        let t = relative.columns.3
        var newPose = Pose()
        newPose.x = Double(t.x) * 100   // méter -> cm
        newPose.y = Double(t.y) * 100
        newPose.z = Double(t.z) * 100
        newPose.yaw = angles.yaw
        newPose.pitch = angles.pitch
        newPose.roll = angles.roll

        sender?.send(x: newPose.x, y: newPose.y, z: newPose.z,
                     yaw: newPose.yaw, pitch: newPose.pitch, roll: newPose.roll)

        updateUI(status: "Követés fut", pose: newPose)
    }

    /// A kijelzőt csak 10x / mp frissítjük, hogy kíméljük az akkut.
    private func updateUI(status: String, pose newPose: Pose? = nil) {
        let now = CACurrentMediaTime()
        guard now - lastUIUpdate > 0.1 else { return }
        lastUIUpdate = now
        statusText = status
        if let newPose { pose = newPose }
    }

    /// Forgatási mátrixból fok-értékek (Yaw = balra/jobbra, Pitch = fel/le, Roll = döntés).
    private static func eulerDegrees(from m: simd_float4x4) -> (yaw: Double, pitch: Double, roll: Double) {
        let q = simd_quatf(m)
        let x = Double(q.imag.x), y = Double(q.imag.y), z = Double(q.imag.z), w = Double(q.real)

        let yaw = atan2(2 * (w * y + x * z), 1 - 2 * (x * x + y * y))
        let pitch = asin(max(-1, min(1, 2 * (w * x - y * z))))
        let roll = atan2(2 * (w * z + x * y), 1 - 2 * (x * x + z * z))

        let toDeg = 180.0 / .pi
        return (yaw * toDeg, pitch * toDeg, roll * toDeg)
    }
}

// MARK: - ARSessionDelegate

extension FaceTracker: @preconcurrency ARSessionDelegate {
    func session(_ session: ARSession, didUpdate frame: ARFrame) {
        process(frame: frame)
    }

    func session(_ session: ARSession, didFailWithError error: Error) {
        statusText = "Hiba: \(error.localizedDescription)"
    }

    func sessionWasInterrupted(_ session: ARSession) {
        statusText = "Megszakítva (pl. háttérbe került az app)"
    }

    func sessionInterruptionEnded(_ session: ARSession) {
        statusText = "Folytatás…"
        recenterRequested = true
    }
}
