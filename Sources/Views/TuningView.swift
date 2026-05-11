import SwiftUI

struct TuningView: View {
    @ObservedObject var ble: BLEService
    @State private var speedLimit: Double = 25.0

    var body: some View {
        Form {
            Section(header: Text("Geschwindigkeit & Leistung")) {
                VStack {
                    HStack {
                        Text("Geschwindigkeitsbegrenzung")
                        Spacer()
                        Text("\(Int(speedLimit)) km/h")
                    }
                    Slider(value: $speedLimit, in: 5...35, step: 1)
                }

                Button("Geschwindigkeitsbegrenzung anwenden") {
                    ble.setSpeedLimit(kmh: Int(speedLimit))
                }
            }

            Section(header: Text("Region-Einstellungen")) {
                Button("Global Region (32 km/h)") {
                    // Example Global SN prefix: N2GPD (specific for F2 Pro)
                    ble.changeRegion(sn: "N2GPD1234C5678")
                }
                Button("EU Region (25 km/h)") {
                    ble.changeRegion(sn: "N2GPC1234C5678")
                }
                Button("Deutsche Region (20 km/h)") {
                    ble.changeRegion(sn: "N2GPA1234C5678")
                }
            }

            Section(header: Text("Funktionen")) {
                Toggle("Tempomat (Cruise Control)", isOn: Binding(
                    get: { ble.telemetry.cruiseControlEnabled },
                    set: { ble.setCruiseControl(enabled: $0) }
                ))
                Toggle("Traktionskontrolle (TCS)", isOn: Binding(
                    get: { ble.telemetry.tractionControlEnabled },
                    set: { ble.setTCS(enabled: $0) }
                ))
                Toggle("Rücklicht immer an", isOn: Binding(
                    get: { ble.telemetry.tailLightAlwaysOn },
                    set: { ble.setTailLight(enabled: $0) }
                ))
            }

            Section(header: Text("Sicherheit & Energie")) {
                VStack {
                    Text("Energierückgewinnung (KERS)")
                    Picker("KERS", selection: Binding(
                        get: { ble.telemetry.kersLevel },
                        set: { ble.setKERS(level: $0) }
                    )) {
                        Text("Schwach").tag(0)
                        Text("Mittel").tag(1)
                        Text("Stark").tag(2)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }

                Toggle("Auto-Sperre", isOn: Binding(
                    get: { ble.telemetry.autoLockEnabled },
                    set: { ble.setAutoLock(enabled: $0) }
                ))
                Toggle("Batterieschutz (80%)", isOn: .constant(false))
            }

            Section(header: Text("Software")) {
                NavigationLink("Custom Firmware (SHFW)") {
                    Text("Firmware-Datei auswählen")
                }
            }

            Section(header: Text("Hacking-Informationen")) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Regionen & Seriennummern")
                        .font(.headline)
                    Text("Durch Ändern der Seriennummer kann die Höchstgeschwindigkeit angepasst werden:")
                    BulletPoint(text: "N2GPD: Global (32 km/h)")
                    BulletPoint(text: "N2GPC: EU (25 km/h)")
                    BulletPoint(text: "N2GPA: Deutschland (20 km/h)")

                    Divider()

                    Text("Funktionstoggles")
                        .font(.headline)
                    Text("Viele Funktionen werden über Bit-Manipulation im Register 0x7D gesteuert (z.B. Tempomat, Rücklicht).")
                }
                .padding(.vertical, 5)
            }
        }
        .navigationTitle("Tuning")
    }
}

struct BulletPoint: View {
    let text: String
    var body: some View {
        HStack(alignment: .top) {
            Text("•")
            Text(text)
        }
        .font(.subheadline)
        .foregroundColor(.secondary)
    }
}
