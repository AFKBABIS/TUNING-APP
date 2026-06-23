import SwiftUI

struct TuningView: View {
    @ObservedObject var ble: BLEService

    // Standard Settings
    @State private var speedLimit: Double = 25.0

    // Field Weakening
    @State private var fwStartSpeed: Double = 20.0
    @State private var fwInitialCurrent: Double = 1000.0 // 10.00A
    @State private var fwVariableCurrent: Double = 500.0 // 5.00A

    // Expert Mode
    @State private var expertBoard: UInt8 = 0x02
    @State private var expertRegister: String = "00"
    @State private var expertPayload: String = ""

    // Alerts
    @State private var showingPowerOffAlert = false
    @State private var showingFlashAlert = false
    @State private var showingFwAlert = false
    @State private var showingExpertAlert = false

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

            Section(header: Text("Field Weakening (Feldschwächung)")) {
                Text("Erhöht die Höchstgeschwindigkeit durch Reduzierung des Magnetfelds bei hohen Drehzahlen. Erfordert SHFW.")
                    .font(.caption)
                    .foregroundColor(.secondary)

                VStack(alignment: .leading) {
                    Text("Startgeschwindigkeit: \(Int(fwStartSpeed)) km/h")
                    Slider(value: $fwStartSpeed, in: 10...35, step: 1)

                    Text("Anfangsstrom: \(String(format: "%.2f A", fwInitialCurrent / 100.0))")
                    Slider(value: $fwInitialCurrent, in: 0...3000, step: 100)

                    Text("Variabler Strom: \(String(format: "%.2f A", fwVariableCurrent / 100.0))")
                    Slider(value: $fwVariableCurrent, in: 0...2000, step: 100)
                }

                Button("Feld-Einstellungen anwenden") {
                    showingFwAlert = true
                }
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
                    get: { true },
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

            Section(header: Text("Experten-Modus")) {
                Picker("Ziel", selection: $expertBoard) {
                    Text("DIS").tag(UInt8(0x01))
                    Text("MCU").tag(UInt8(0x02))
                    Text("BLE").tag(UInt8(0x04))
                    Text("BMS").tag(UInt8(0x05))
                }
                .pickerStyle(SegmentedPickerStyle())

                TextField("Register (Hex, z.B. 7D)", text: $expertRegister)
                    .font(.system(.body, design: .monospaced))

                TextField("Payload (Hex, z.B. 01 00)", text: $expertPayload)
                    .font(.system(.body, design: .monospaced))

                Button("Hex-Befehl senden") {
                    showingExpertAlert = true
                }
                .foregroundColor(.red)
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
                        ProgressView("Flashen...", value: ble.flashProgress, total: 1.0)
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
            Text("Sind Sie absolut sicher? Dieser Vorgang kann nicht rückgängig gemacht werden und führt zum Erlöschen der Betriebserlaubnis.")
        }
        .alert("Field Weakening Warnung", isPresented: $showingFwAlert) {
            Button("Abbrechen", role: .cancel) {}
            Button("Anwenden", role: .destructive) {
                ble.setFieldWeakening(startSpeed: Int(fwStartSpeed), initialCurrent: Int(fwInitialCurrent), variableCurrent: Int(fwVariableCurrent))
            }
        } message: {
            Text("Falsche Werte können den Motor oder Controller überhitzen und zerstören. Nur mit SHFW verwenden!")
        }
        .alert("Experten-Schreibzugriff", isPresented: $showingExpertAlert) {
            Button("Abbrechen", role: .cancel) {}
            Button("Schreiben", role: .destructive) {
                if let reg = UInt8(expertRegister.replacingOccurrences(of: "0x", with: ""), radix: 16) {
                    ble.writeRaw(board: expertBoard, index: reg, hexString: expertPayload)
                }
            }
        } message: {
            Text("Das manuelle Schreiben von Registern kann zu unvorhersehbarem Verhalten führen.")
        }
    }
}
