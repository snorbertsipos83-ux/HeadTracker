import SwiftUI

struct ContentView: View {
    @StateObject private var tracker = FaceTracker()
    @AppStorage("pcIP") private var pcIP = "192.168.1.100"
    @AppStorage("pcPort") private var pcPort = "4242"

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("Fejkövető")
                    .font(.largeTitle.bold())

                if !tracker.isSupported {
                    Text("Ez a készülék nem támogatja az arckövetést (Face ID kamera kell).")
                        .foregroundStyle(.red)
                }

                // PC adatai
                VStack(alignment: .leading, spacing: 8) {
                    Text("PC IP-címe").font(.headline)
                    TextField("pl. 192.168.1.100", text: $pcIP)
                        .keyboardType(.numbersAndPunctuation)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .textFieldStyle(.roundedBorder)

                    Text("Port").font(.headline)
                    TextField("4242", text: $pcPort)
                        .keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)
                }
                .disabled(tracker.isTracking)

                Text(tracker.statusText)
                    .font(.headline)
                    .foregroundStyle(tracker.isTracking ? .green : .secondary)

                // Élő értékek
                Grid(alignment: .leading, horizontalSpacing: 24, verticalSpacing: 6) {
                    row("Yaw (balra/jobbra)", tracker.pose.yaw, "°")
                    row("Pitch (fel/le)", tracker.pose.pitch, "°")
                    row("Roll (döntés)", tracker.pose.roll, "°")
                    row("X (oldalra)", tracker.pose.x, " cm")
                    row("Y (fel/le)", tracker.pose.y, " cm")
                    row("Z (előre/hátra)", tracker.pose.z, " cm")
                }
                .font(.system(.body, design: .monospaced))

                Button {
                    if tracker.isTracking {
                        tracker.stop()
                    } else {
                        tracker.start(host: pcIP, port: UInt16(pcPort) ?? 4242)
                    }
                } label: {
                    Text(tracker.isTracking ? "Leállítás" : "Indítás")
                        .font(.title2.bold())
                        .frame(maxWidth: .infinity, minHeight: 50)
                }
                .buttonStyle(.borderedProminent)
                .tint(tracker.isTracking ? .red : .green)

                Button {
                    tracker.recenter()
                } label: {
                    Text("Középre állítás")
                        .font(.title2)
                        .frame(maxWidth: .infinity, minHeight: 80)
                }
                .buttonStyle(.bordered)
                .disabled(!tracker.isTracking)
            }
            .padding()
        }
    }

    private func row(_ name: String, _ value: Double, _ unit: String) -> some View {
        GridRow {
            Text(name)
            Text(String(format: "%6.1f", value) + unit)
        }
    }
}
