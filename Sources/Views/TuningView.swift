import SwiftUI

struct TuningView: View {
    @ObservedObject var ble: BLEService

    // UI Local State for Field Weakening
    @State private var fwStartSpeed: Double = 20
    @State private var fwInitialCurrent: Double = 500
    @State private var fwVariableCurrent: Double = 1000

    @State private var showingPowerOffAlert = false
    @State private var showingFlashAlert = false

    // Firmware Update State
    @State private var selectedBoard: UInt8 = 0x01
    @State private var firmwareData: Data? = nil

    var body: some View {
        Form {
            Section(header: Text("Geschwindigkeit & Leistung")) {
                VStack {
                    HStack {
                        Text("Tempolimit")
                        Spacer()
                        Text("\(ble.scooterState.speedLimit) km/h")
                    }
                    Slider(value: Binding(
                        get: { Double(ble.scooterState.speedLimit) },
                        set: { ble.setSpeedLimit(kmh: Int($0)) }
                    ), in: 5...35, step: 1)
                }
            }

            if ble.scooterState.hasFieldWeakening {
                Section(header: Text("Feldschwächung (Field Weakening)")) {
                    VStack {
                        HStack {
                            Text("Start-Geschwindigkeit")
                            Spacer()
                            Text("\(Int(fwStartSpeed)) km/h")
                        }
                        Slider(value: $fwStartSpeed, in: 0...35, step: 1)
                    }

                    VStack {
                        HStack {
                            Text("Initialer Strom")
                            Spacer()
                            Text(String(format: "%.1f A", fwInitialCurrent / 100.0))
                        }
                        Slider(value: $fwInitialCurrent, in: 0...1500, step: 50)
                    }

                    VStack {
                        HStack {
                            Text("Variabler Strom")
                            Spacer()
                            Text(String(format: "%.1f A", fwVariableCurrent / 100.0))
                        }
                        Slider(value: $fwVariableCurrent, in: 0...2000, step: 50)
                    }

                    Button("Feld-Parameter anwenden") {
                        ble.setFieldWeakening(startSpeed: Int(fwStartSpeed), initialCurrent: Int(fwInitialCurrent), variableCurrent: Int(fwVariableCurrent))
                    }

                    Text("Hinweis: Feldschwächung erhöht die Endgeschwindigkeit, führt aber zu höherer Wärmeentwicklung im Motor.")
                        .font(.caption)
                        .foregroundColor(.orange)
                }
                .onAppear {
                    fwStartSpeed = Double(ble.scooterState.fwStartSpeed)
                    fwInitialCurrent = Double(ble.scooterState.fwInitialCurrent)
                    fwVariableCurrent = Double(ble.scooterState.fwVariableCurrent)
                }
            } else {
                Section(header: Text("Feldschwächung (Field Weakening)")) {
                    Text("Diese Funktion erfordert eine 'ScooterHacking Firmware (SHFW)'.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Section(header: Text("Region-Einstellungen")) {
                Button("Global (32 km/h)") {
                    ble.changeRegion(sn: "N2GPD1234C5678")
                }
                Button("EU (25 km/h)") {
                    ble.changeRegion(sn: "N2GPC1234C5678")
                }
                Button("Deutschland (20 km/h)") {
                    ble.changeRegion(sn: "N2GPA1234C5678")
                }
            }

            Section(header: Text("Funktionen")) {
                Toggle("Tempomat", isOn: Binding(
                    get: { ble.scooterState.cruiseControl },
                    set: { ble.setCruiseControl(enabled: $0) }
                ))
                Toggle("Traktionskontrolle (TCS)", isOn: Binding(
                    get: { ble.scooterState.tractionControl },
                    set: { ble.setTCS(enabled: $0) }
                ))
                Toggle("Rücklicht immer an", isOn: Binding(
                    get: { ble.scooterState.tailLightAlwaysOn },
                    set: { ble.setTailLight(enabled: $0) }
                ))
            }

            Section(header: Text("Sicherheit & Energie")) {
                VStack {
                    Text("Energierückgewinnung (KERS)")
                    Picker("KERS", selection: Binding(
                        get: { ble.scooterState.kersLevel },
                        set: { ble.setKERS(level: $0) }
                    )) {
                        Text("Schwach").tag(0)
                        Text("Mittel").tag(1)
                        Text("Stark").tag(2)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }

                Toggle("Auto-Lock", isOn: Binding(
                    get: { ble.scooterState.autoLock },
                    set: { ble.setAutoLock(enabled: $0) }
                ))
            }

            Section(header: Text("Software (Firmware Update)")) {
                Picker("Ziel-Board", selection: $selectedBoard) {
                    Text("Dashboard (DIS)").tag(UInt8(0x01))
                    Text("Controller (MCU)").tag(UInt8(0x02))
                    Text("Bluetooth (BLE)").tag(UInt8(0x04))
                    Text("Batterie (BMS)").tag(UInt8(0x05))
                }

                if ble.isFlashing {
                    VStack {
                        ProgressView("Flashing...", value: ble.flashProgress, total: 1.0)
                        Text("\(Int(ble.flashProgress * 100))%")
                    }
                } else {
                    Button(firmwareData == nil ? "Firmware-Datei laden" : "Firmware geladen (\(firmwareData!.count) Bytes)") {
                        firmwareData = Data(repeating: 0xAA, count: 2048)
                    }

                    Button("Custom Firmware (SHFW) flashen") {
                        showingFlashAlert = true
                    }
                    .disabled(firmwareData == nil)
                    .foregroundColor(firmwareData == nil ? .gray : .red)
                }

                Text("WARNUNG: Das Flashen falscher Firmware kann Ihren E-Roller dauerhaft beschädigen (Brick).")
                    .font(.caption)
                    .foregroundColor(.red)
            }

            Section {
                Button("E-Roller ausschalten", role: .destructive) {
                    showingPowerOffAlert = true
                }
            }
        }
        .navigationTitle("Tuning")
        .alert("Ausschalten", isPresented: $showingPowerOffAlert) {
            Button("Abbrechen", role: .cancel) {}
            Button("Ausschalten", role: .destructive) {
                ble.powerOff()
            }
        } message: {
            Text("Möchten Sie den E-Roller wirklich ausschalten?")
        }
        .alert("Kritischer Vorgang", isPresented: $showingFlashAlert) {
            Button("Abbrechen", role: .cancel) {}
            Button("Flashen bestätigen", role: .destructive) {
                if let data = firmwareData {
                    ble.flashFirmware(data: data, targetBoard: selectedBoard)
                }
            }
        } message: {
            Text("Sind Sie absolut sicher? Dieser Vorgang kann nicht rückgängig gemacht werden und führt zum Erlöschen der Betriebserlaubnis.\n\nSicherheits-Check:\n- Akkustand > 50%\n- Bluetooth-Verbindung stabil\n- Scooter steht sicher")
        }
    }
}
