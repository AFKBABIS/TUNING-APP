import SwiftUI

struct TuningView: View {
    @ObservedObject var ble: BLEService
    @State private var speedLimit: Double = 25.0

    var body: some View {
        Form {
            Section(header: Text("Speed & Performance")) {
                VStack {
                    HStack {
                        Text("Speed Limit")
                        Spacer()
                        Text("\(Int(speedLimit)) km/h")
                    }
                    Slider(value: $speedLimit, in: 5...35, step: 1)
                }

                Button("Apply Speed Limit") {
                    ble.setSpeedLimit(kmh: Int(speedLimit))
                }
            }

            Section(header: Text("Region Settings")) {
                Button("Global Region (32 km/h)") {
                    // Example Global SN prefix: N2GPD (specific for F2 Pro)
                    ble.changeRegion(sn: "N2GPD1234C5678")
                }
                Button("EU Region (25 km/h)") {
                    ble.changeRegion(sn: "N2GPC1234C5678")
                }
                Button("German Region (20 km/h)") {
                    ble.changeRegion(sn: "N2GPA1234C5678")
                }
            }

            Section(header: Text("Features")) {
                Toggle("Cruise Control", isOn: .constant(true))
                Toggle("Energy Recovery", isOn: .constant(true))
                Toggle("Battery Protection (80%)", isOn: .constant(false))
            }

            Section(header: Text("Software")) {
                NavigationLink("Custom Firmware (SHFW)") {
                    Text("Select Firmware File")
                }
            }
        }
        .navigationTitle("Tuning")
    }
}
