import SwiftUI

struct TuningView: View {
    @ObservedObject var ble: BLEService
    @State private var speedLimit: Double = 25.0
    @State private var showingPowerOffAlert = false
    @State private var showingFlashAlert = false

    // Field Weakening State
    @State private var fwStartSpeed: Double = 20.0
    @State private var fwInitialCurrent: Double = 10.0
    @State private var fwVariableCurrent: Double = 25.0

    // Expert Mode State
    @State private var expertBoard: UInt8 = 0x01
    @State private var expertReg: String = ""
    @State private var expertHex: String = ""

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

            Section(header: Text("Feldschwächung (Field Weakening)")) {
                VStack(alignment: .leading) {
                    HStack {
                        Text("Startgeschwindigkeit")
                        Spacer()
                        Text("\(Int(fwStartSpeed)) km/h")
                    }
                    Slider(value: $fwStartSpeed, in: 0...35, step: 1)

                    HStack {
                        Text("Anfangsstrom")
                        Spacer()
                        Text(String(format: "%.1f A", fwInitialCurrent))
                    }
                    Slider(value: $fwInitialCurrent, in: 0...30, step: 0.5)

                    HStack {
                        Text("Variabler Strom")
                        Spacer()
                        Text(String(format: "%.1f A", fwVariableCurrent))
                    }
                    Slider(value: $fwVariableCurrent, in: 0...50, step: 0.5)

                    Button("Feldschwächung anwenden") {
                        ble.setFieldWeakening(startSpeed: Int(fwStartSpeed), initialCurrent: fwInitialCurrent, variableCurrent: fwVariableCurrent)
                    }
                    .frame(maxWidth: .infinity)
                    .buttonStyle(.borderedProminent)
                }
                .padding(.vertical, 5)

                Text("Hinweis: Erfordert SHFW oder kompatible Custom Firmware.")
                    .font(.caption)
                    .foregroundColor(.secondary)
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
                Picker("Board", selection: $expertBoard) {
                    Text("DIS").tag(UInt8(0x01))
                    Text("MCU").tag(UInt8(0x02))
                    Text("BLE").tag(UInt8(0x04))
                    Text("BMS").tag(UInt8(0x05))
                }

                TextField("Register (z.B. 7D)", text: $expertReg)
                    .font(.system(.body, design: .monospaced))

                TextField("Hex-Daten (z.B. 01 00)", text: $expertHex)
                    .font(.system(.body, design: .monospaced))

                Button("Roh-Daten schreiben") {
                    if let reg = UInt8(expertReg, radix: 16) {
                        ble.writeRaw(board: expertBoard, index: reg, hexString: expertHex)
                    }
                }
                .foregroundColor(.orange)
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
