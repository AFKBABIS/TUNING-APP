import SwiftUI

struct TuningView: View {
    @ObservedObject var ble: BLEService
    @State private var speedLimit: Double = 25.0
    @State private var showingPowerOffAlert = false
    @State private var showingFlashAlert = false

    // Field Weakening State
    @State private var fwStartSpeed: Double = 25.0
    @State private var fwInitialCurrent: Double = 5.0
    @State private var fwVariableCurrent: Double = 0.5

    // Expert Mode State
    @State private var expertBoard: UInt8 = 0x01
    @State private var expertRegister: String = "00"
    @State private var expertData: String = ""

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

            Section(header: Text("Field Weakening (SHFW erforderlich)")) {
                VStack(alignment: .leading) {
                    Text("Startgeschwindigkeit: \(Int(fwStartSpeed)) km/h")
                    Slider(value: $fwStartSpeed, in: 10...40, step: 1)
                }
                VStack(alignment: .leading) {
                    Text("Anfangsstrom: \(Int(fwInitialCurrent)) A")
                    Slider(value: $fwInitialCurrent, in: 0...20, step: 1)
                }
                VStack(alignment: .leading) {
                    Text("Variabler Strom: \(String(format: "%.1f", fwVariableCurrent)) A/kmh")
                    Slider(value: $fwVariableCurrent, in: 0...2, step: 0.1)
                }
                Button("FW-Parameter anwenden") {
                    applyFieldWeakening()
                }
                Text("Hinweis: Feldschwächung erhöht die Endgeschwindigkeit auf Kosten der Motortemperatur.")
                    .font(.caption)
                    .foregroundColor(.secondary)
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

            Section(header: Text("Experten-Modus")) {
                Picker("Ziel-Board", selection: $expertBoard) {
                    Text("DIS").tag(UInt8(0x01))
                    Text("MCU").tag(UInt8(0x02))
                    Text("BLE").tag(UInt8(0x04))
                    Text("BMS").tag(UInt8(0x05))
                }
                HStack {
                    Text("Register (Hex):")
                    TextField("00", text: $expertRegister)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .multilineTextAlignment(.center)
                }
                HStack {
                    Text("Daten (Hex):")
                    TextField("AABBCC", text: $expertData)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                Button("Manuelles Schreib-Kommando") {
                    sendExpertCommand()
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

    private func applyFieldWeakening() {
        let startSpeed = UInt16(fwStartSpeed * 10)
        let initialCurrent = UInt16(fwInitialCurrent * 100)
        let variableCurrent = UInt16(fwVariableCurrent * 100)

        ble.sendCommand(data: CommandRegistry.writeRequest(board: CommandRegistry.boardMCU, index: CommandRegistry.regFWStartSpeed, payload: Data([UInt8(startSpeed & 0xFF), UInt8((startSpeed >> 8) & 0xFF)])))
        ble.sendCommand(data: CommandRegistry.writeRequest(board: CommandRegistry.boardMCU, index: CommandRegistry.regFWInitialCurrent, payload: Data([UInt8(initialCurrent & 0xFF), UInt8((initialCurrent >> 8) & 0xFF)])))
        ble.sendCommand(data: CommandRegistry.writeRequest(board: CommandRegistry.boardMCU, index: CommandRegistry.regFWVariableCurrent, payload: Data([UInt8(variableCurrent & 0xFF), UInt8((variableCurrent >> 8) & 0xFF)])))
    }

    private func sendExpertCommand() {
        guard let reg = UInt8(expertRegister, radix: 16) else { return }
        let cleanedData = expertData.replacingOccurrences(of: " ", with: "")
        var data = Data()
        for i in stride(from: 0, to: cleanedData.count, by: 2) {
            let start = cleanedData.index(cleanedData.startIndex, offsetBy: i)
            let end = cleanedData.index(start, offsetBy: 2, limitedBy: cleanedData.endIndex) ?? cleanedData.endIndex
            if let byte = UInt8(cleanedData[start..<end], radix: 16) {
                data.append(byte)
            }
        }
        ble.sendCommand(data: CommandRegistry.writeRequest(board: expertBoard, index: reg, payload: data))
    }
}
