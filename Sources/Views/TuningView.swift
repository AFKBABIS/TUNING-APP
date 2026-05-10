import SwiftUI

struct TuningView: View {
    @ObservedObject var ble: BLEService
    @State private var speedLimit: Double = 25.0
    @State private var customSN: String = ""

    var body: some View {
        Form {
            Section(header: Text("Geschwindigkeit & Leistung")) {
                VStack {
                    HStack {
                        Text("Tempolimit")
                        Spacer()
                        Text("\(Int(speedLimit)) km/h")
                    }
                    Slider(value: $speedLimit, in: 5...35, step: 1)
                }

                Button("Tempolimit anwenden") {
                    ble.setSpeedLimit(kmh: Int(speedLimit))
                }
            }

            Section(header: Text("Region-Einstellungen")) {
                Button("Globale Region (32 km/h)") {
                    // Beispiel Global SN Präfix: N2GPD (spezifisch für F2 Pro)
                    ble.changeRegion(sn: "N2GPD1234C5678")
                }
                Button("EU Region (25 km/h)") {
                    ble.changeRegion(sn: "N2GPC1234C5678")
                }
                Button("Deutsche Region (20 km/h)") {
                    ble.changeRegion(sn: "N2GPA1234C5678")
                }

                TextField("Eigene Seriennummer", text: $customSN)
                Button("Seriennummer ändern") {
                    if customSN.count == 14 {
                        ble.changeRegion(sn: customSN)
                    }
                }
            }

            Section(header: Text("Funktionen")) {
                Toggle("Tempomat", isOn: Binding(
                    get: { true }, // Platzhalter
                    set: { ble.setCruiseControl(enabled: $0) }
                ))
                Toggle("Traktionskontrolle (TCS)", isOn: Binding(
                    get: { true },
                    set: { ble.setTCS(enabled: $0) }
                ))
                Toggle("Rücklicht immer an", isOn: Binding(
                    get: { false },
                    set: { ble.setTailLight(enabled: $0) }
                ))
            }

            Section(header: Text("Sicherheit & Energie")) {
                VStack {
                    Text("Energierückgewinnung (KERS)")
                    Picker("KERS", selection: Binding(
                        get: { 1 },
                        set: { ble.setKERS(level: $0) }
                    )) {
                        Text("Schwach").tag(0)
                        Text("Mittel").tag(1)
                        Text("Stark").tag(2)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }

                Toggle("Auto-Sperre", isOn: Binding(
                    get: { true },
                    set: { ble.setAutoLock(enabled: $0) }
                ))
                Toggle("Akkuschonung (80%)", isOn: .constant(false))
            }

            Section(header: Text("Software")) {
                NavigationLink("Eigene Firmware (SHFW)", destination: FirmwareFlashView(ble: ble))
            }
        }
        .navigationTitle("Tuning")
    }
}
