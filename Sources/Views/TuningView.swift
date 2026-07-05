import SwiftUI

struct TuningView: View {
    @ObservedObject var ble: BLEService
    @State private var speedLimit: Double = 25.0
    @State private var showingPowerOffAlert = false
    @State private var showingFlashAlert = false
    @State private var showingExpertMode = false

    // Field Weakening (FW)
    @State private var fwStartSpeed: Double = 25.0
    @State private var fwInitialCurrent: Double = 5.0
    @State private var fwVariableCurrent: Double = 10.0

    // Expert Mode
    @State private var expertBoard: UInt8 = 0x02
    @State private var expertRegister: String = "00"
    @State private var expertPayload: String = "00"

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
                        Text("\(Int(speedLimit)) km/h")
                    }
                    Slider(value: $speedLimit, in: 5...35, step: 1)
                }

                Button("Tempolimit anwenden") {
                    ble.setSpeedLimit(kmh: Int(speedLimit))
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
                    get: { true }, // Placeholder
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

            Section(header: Text("Field Weakening (Feldschwächung)")) {
                Text("Erhöht die Endgeschwindigkeit durch Schwächung des Magnetfelds bei hohen Drehzahlen. Erfordert SHFW.")
                    .font(.caption)
                    .foregroundColor(.secondary)

                VStack {
                    HStack {
                        Text("Start-Geschwindigkeit")
                        Spacer()
                        Text("\(Int(fwStartSpeed)) km/h")
                    }
                    Slider(value: $fwStartSpeed, in: 10...35, step: 1)
                }

                VStack {
                    HStack {
                        Text("Anfangsstrom")
                        Spacer()
                        Text("\(Int(fwInitialCurrent)) A")
                    }
                    Slider(value: $fwInitialCurrent, in: 0...15, step: 1)
                }

                Button("Parameter anwenden") {
                    ble.setFieldWeakening(startSpeed: Int(fwStartSpeed), initialCurrent: Int(fwInitialCurrent), variableCurrent: Int(fwVariableCurrent))
                }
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

                Toggle("Auto-Lock", isOn: Binding(
                    get: { true },
                    set: { ble.setAutoLock(enabled: $0) }
                ))
                Toggle("Akkuschonung (80%)", isOn: .constant(false))
            }

            Section(header: Text("Experten-Modus")) {
                DisclosureGroup("Manuelle Register-Steuerung", isExpanded: $showingExpertMode) {
                    VStack {
                        Picker("Board", selection: $expertBoard) {
                            Text("DIS").tag(UInt8(0x01))
                            Text("MCU").tag(UInt8(0x02))
                            Text("BLE").tag(UInt8(0x04))
                            Text("BMS").tag(UInt8(0x05))
                        }
                        .pickerStyle(SegmentedPickerStyle())

                        HStack {
                            Text("Register (Hex)")
                            TextField("00", text: $expertRegister)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .frame(width: 60)
                        }

                        HStack {
                            Text("Payload (Hex)")
                            TextField("0000", text: $expertPayload)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                        }

                        Button("Raw Write senden") {
                            ble.writeRaw(board: expertBoard, indexStr: expertRegister, payloadStr: expertPayload)
                        }
                        .foregroundColor(.orange)
                    }
                    .padding(.vertical)
                }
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
                        // In a real app, this would open a UIDocumentPicker.
                        // Here we simulate loading a 2KB dummy file for demonstration.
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
            Text("Sind Sie absolut sicher? Dieser Vorgang kann nicht rückgängig gemacht werden und führt zum Erlöschen der Betriebserlaubnis.")
        }
    }
}
