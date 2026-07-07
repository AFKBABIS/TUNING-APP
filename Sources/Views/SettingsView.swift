import SwiftUI

struct SettingsView: View {
    @ObservedObject var ble: BLEService
    @State private var showingPowerOffAlert = false

    var body: some View {
        Form {
            Section(header: Text("Funktionen")) {
                Toggle("Tempomat", isOn: Binding(
                    get: { ble.telemetry.cruiseControlEnabled },
                    set: { ble.setCruiseControl(enabled: $0) }
                ))
                Toggle("Traktionskontrolle (TCS)", isOn: Binding(
                    get: { ble.telemetry.tcsEnabled },
                    set: { ble.setTCS(enabled: $0) }
                ))
                Toggle("Rücklicht immer an", isOn: Binding(
                    get: { ble.telemetry.tailLightEnabled },
                    set: { ble.setTailLight(enabled: $0) }
                ))
            }

            Section(header: Text("Sicherheit & Energie")) {
                VStack(alignment: .leading) {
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

                Toggle("Auto-Lock (Autom. Sperren)", isOn: Binding(
                    get: { ble.telemetry.autoLockEnabled },
                    set: { ble.setAutoLock(enabled: $0) }
                ))

                HStack {
                    Text("Akkuschonung (80%)")
                    Spacer()
                    Text("Deaktiviert")
                        .foregroundColor(.secondary)
                }
            }

            Section(header: Text("System"), footer: Text("Hardware-Manipulationen und Firmware-Überschreibungen wurden aus Sicherheitsgründen deaktiviert.")) {
                HStack {
                    Text("Seriennummer")
                    Spacer()
                    Text(ble.scooterState.serialNumber)
                        .font(.system(.body, design: .monospaced))
                        .foregroundColor(.secondary)
                }

                Button("E-Roller ausschalten", role: .destructive) {
                    showingPowerOffAlert = true
                }
            }
        }
        .navigationTitle("Einstellungen")
        .alert("Ausschalten", isPresented: $showingPowerOffAlert) {
            Button("Abbrechen", role: .cancel) {}
            Button("Ausschalten", role: .destructive) {
                ble.powerOff()
            }
        } message: {
            Text("Möchten Sie den E-Roller wirklich ausschalten?")
        }
    }
}
