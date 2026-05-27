import SwiftUI

struct TuningView: View {
    @ObservedObject var ble: BLEService
    @State private var speedLimit: Double = 25.0
    @State private var showingPowerOffAlert = false
    @State private var showingFlashAlert = false

    // Field Weakening State
    @State private var fwStartSpeed: Double = 20.0
    @State private var fwInitialCurrent: Double = 5.0
    @State private var fwVariableCurrent: Double = 10.0

    // Expert Mode State
    @State private var expertBoard: UInt8 = 0x01
    @State private var expertIndex: String = "00"
    @State private var expertPayload: String = ""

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

            Section(header: Text("Feldschwächung (Field Weakening)")) {
                VStack(alignment: .leading) {
                    Text("Startgeschwindigkeit: \(Int(fwStartSpeed)) km/h")
                    Slider(value: $fwStartSpeed, in: 0...35, step: 1)

                    Text("Anfangsstrom: \(Int(fwInitialCurrent)) A")
                    Slider(value: $fwInitialCurrent, in: 0...30, step: 1)

                    Text("Variabler Strom: \(Int(fwVariableCurrent)) A")
                    Slider(value: $fwVariableCurrent, in: 0...50, step: 1)
                }

                Button("Feldschwächung anwenden") {
                    ble.setFieldWeakening(startKmh: Int(fwStartSpeed), initialAmps: Int(fwInitialCurrent), variableAmps: Int(fwVariableCurrent))
                }

                Text("Field Weakening erhöht die Endgeschwindigkeit durch Schwächung des Magnetfelds im Motor, erhöht aber die Wärmeentwicklung.")
                    .font(.caption)
                    .foregroundColor(.orange)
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

            Section(header: Text("Experten-Modus (Raw Write)")) {
                Picker("Ziel-Board", selection: $expertBoard) {
                    Text("Dashboard (DIS)").tag(UInt8(0x01))
                    Text("Controller (MCU)").tag(UInt8(0x02))
                    Text("Bluetooth (BLE)").tag(UInt8(0x04))
                    Text("Batterie (BMS)").tag(UInt8(0x05))
                }

                HStack {
                    Text("Register Index (Hex)")
                    Spacer()
                    TextField("00", text: $expertIndex)
                        .multilineTextAlignment(.trailing)
                        .font(.system(.body, design: .monospaced))
                }

                VStack(alignment: .leading) {
                    Text("Payload (Hex String)")
                    TextField("z.B. 01 02 AA", text: $expertPayload)
                        .font(.system(.body, design: .monospaced))
                }

                Button("Befehl senden") {
                    if let idx = UInt8(expertIndex.replacingOccurrences(of: "0x", with: ""), radix: 16) {
                        ble.writeRaw(board: expertBoard, index: idx, hexPayload: expertPayload)
                    }
                }
                .foregroundColor(.red)
            }

            Section(header: Text("Sicherheit & Energie-Management")) {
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
        .alert("Kritischer Vorgang: Sicherheits-Checkliste", isPresented: $showingFlashAlert) {
            Button("Abbrechen", role: .cancel) {}
            Button("Alles geprüft - Flashen!", role: .destructive) {
                if let data = firmwareData {
                    ble.flashFirmware(data: data, targetBoard: selectedBoard)
                }
            }
        } message: {
            Text("Bitte bestätigen Sie folgende Punkte:\n\n1. E-Roller Akku > 50%\n2. iPhone Akku > 20%\n3. Stabile Bluetooth-Verbindung\n4. Richtige Firmware für Board gewählt\n5. Roller steht stabil und wird nicht bewegt\n\nEin Fehler während des Flashens kann den Roller unbrauchbar machen (Brick).")
        }
    }
}
