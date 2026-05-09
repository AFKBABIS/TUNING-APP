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
                Toggle("Cruise Control", isOn: Binding(
                    get: { true }, // Placeholder
                    set: { ble.setCruiseControl(enabled: $0) }
                ))
                Toggle("Traction Control (TCS)", isOn: Binding(
                    get: { true },
                    set: { ble.setTCS(enabled: $0) }
                ))
                Toggle("Tail Light Always On", isOn: Binding(
                    get: { false },
                    set: { ble.setTailLight(enabled: $0) }
                ))
            }

            Section(header: Text("Safety & Energy")) {
                VStack {
                    Text("Energy Recovery (KERS)")
                    Picker("KERS", selection: Binding(
                        get: { 1 },
                        set: { ble.setKERS(level: $0) }
                    )) {
                        Text("Weak").tag(0)
                        Text("Medium").tag(1)
                        Text("Strong").tag(2)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }

                Toggle("Auto-Lock", isOn: Binding(
                    get: { true },
                    set: { ble.setAutoLock(enabled: $0) }
                ))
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
