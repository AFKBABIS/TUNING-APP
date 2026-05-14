import SwiftUI

struct TuningView: View {
    @ObservedObject var ble: BLEService
    @State private var speedLimit: Double = 25.0
    @State private var showingPowerOffAlert = false
    @State private var showingFlashAlert = false
    @State private var showingExpertMode = false

    // Expert Mode State
    @State private var expertBoard: UInt8 = 0x01
    @State private var expertRegister: String = "7D"
    @State private var expertValue: String = "00"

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

            Section(header: Text("Sperre & Sicherheit")) {
                HStack {
                    Button(action: { ble.lock() }) {
                        Label("Sperren", systemImage: "lock.fill")
                    }
                    .buttonStyle(.borderedProminent)

                    Spacer()

                    Button(action: { ble.unlock() }) {
                        Label("Entsperren", systemImage: "lock.open.fill")
                    }
                    .buttonStyle(.bordered)
                }
                .padding(.vertical, 5)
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
            }

            Section(header: Text("Experten-Modus")) {
                DisclosureGroup("Manuelle Register-Steuerung", isExpanded: $showingExpertMode) {
                    VStack(alignment: .leading, spacing: 10) {
                        Picker("Ziel-Board", selection: $expertBoard) {
                            Text("Dashboard").tag(UInt8(0x01))
                            Text("Controller").tag(UInt8(0x02))
                            Text("Bluetooth").tag(UInt8(0x04))
                            Text("Batterie").tag(UInt8(0x05))
                        }

                        HStack {
                            Text("Register (Hex):")
                            TextField("z.B. 7D", text: $expertRegister)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .frame(width: 60)
                        }

                        HStack {
                            Text("Wert (Hex):")
                            TextField("z.B. 01FF", text: $expertValue)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                        }

                        Button("Daten schreiben") {
                            if let reg = UInt8(expertRegister, radix: 16) {
                                ble.writeRawRegister(board: expertBoard, index: reg, hexString: expertValue)
                            }
                        }
                        .buttonStyle(.bordered)
                        .foregroundColor(.orange)
                    }
                    .padding(.vertical, 5)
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
                        ProgressView("Flashen läuft...", value: ble.flashProgress, total: 1.0)
                        Text("\(Int(ble.flashProgress * 100))%")
                    }
                } else {
                    Button(firmwareData == nil ? "Firmware-Datei laden" : "Firmware geladen (\(firmwareData!.count) Bytes)") {
                        // Simulation des Ladens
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
        .alert("Sicherheits-Checkliste", isPresented: $showingFlashAlert) {
            Button("Abbrechen", role: .cancel) {}
            Button("Flash starten", role: .destructive) {
                if let data = firmwareData {
                    ble.flashFirmware(data: data, targetBoard: selectedBoard)
                }
            }
        } message: {
            Text("Bitte bestätigen Sie folgende Punkte:\n1. Akkustand ist über 50%\n2. Bluetooth-Verbindung ist stabil\n3. Scooter steht sicher\n4. Sie verstehen, dass dies zum Garantieverlust führt.")
        }
    }
}
