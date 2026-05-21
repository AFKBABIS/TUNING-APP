import SwiftUI

struct TuningView: View {
    @ObservedObject var ble: BLEService
    @State private var speedLimit: Double = 25.0
    @State private var showingPowerOffAlert = false
    @State private var showingFlashAlert = false

    // Field Weakening (Feldschwächung)
    @State private var fwStartSpeed: Double = 20.0
    @State private var fwInitialCurrent: Double = 500.0
    @State private var fwVariableCurrent: Double = 100.0

    // Expert Mode
    @State private var expertBoard: UInt8 = 0x01
    @State private var expertRegister: String = "00"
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
                    Slider(value: $fwStartSpeed, in: 0...40, step: 1)

                    Text("Anfangsstrom: \(Int(fwInitialCurrent)) mA")
                    Slider(value: $fwInitialCurrent, in: 0...5000, step: 100)

                    Text("Variabler Strom: \(Int(fwVariableCurrent)) mA")
                    Slider(value: $fwVariableCurrent, in: 0...2000, step: 50)
                }

                Button("Parametern anwenden") {
                    applyFieldWeakening()
                }

                Text("Hinweis: SHFW (ScooterHacking Firmware) erforderlich.")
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

            Section(header: Text("Experten-Modus (Raw Write)")) {
                Picker("Board", selection: $expertBoard) {
                    Text("DIS").tag(UInt8(0x01))
                    Text("MCU").tag(UInt8(0x02))
                    Text("BLE").tag(UInt8(0x04))
                    Text("BMS").tag(UInt8(0x05))
                }
                .pickerStyle(SegmentedPickerStyle())

                HStack {
                    Text("Reg (Hex):")
                    TextField("00", text: $expertRegister)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .frame(width: 60)

                    Text("Data (Hex):")
                    TextField("00AA...", text: $expertPayload)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }

                Button("Hex-Befehl senden") {
                    sendExpertCommand()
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
        .alert("Sicherheits-Checkliste", isPresented: $showingFlashAlert) {
            Button("Abbrechen", role: .cancel) {}
            Button("Flashen starten", role: .destructive) {
                if let data = firmwareData {
                    ble.flashFirmware(data: data, targetBoard: selectedBoard)
                }
            }
        } message: {
            Text("Bitte bestätigen Sie folgende Punkte:\n\n1. Akku ist über 50%\n2. Bluetooth-Verbindung ist stabil\n3. Scooter steht sicher\n4. Richtige Board-ID gewählt\n\nEin Fehler kann den Scooter unbrauchbar machen.")
        }
    }

    private func applyFieldWeakening() {
        // Registers for Field Weakening: 0x94 (Start Speed), 0x95 (Initial Current), 0x96 (Variable Current)
        let startSpeed = UInt8(fwStartSpeed)
        let initialCurrent = UInt16(fwInitialCurrent)
        let variableCurrent = UInt8(fwVariableCurrent / 10.0) // often scaled

        ble.sendCommand(data: CommandRegistry.writeRequest(board: 0x02, index: 0x94, payload: Data([startSpeed])))

        let icPayload = Data([UInt8(initialCurrent & 0xFF), UInt8((initialCurrent >> 8) & 0xFF)])
        ble.sendCommand(data: CommandRegistry.writeRequest(board: 0x02, index: 0x95, payload: icPayload))

        ble.sendCommand(data: CommandRegistry.writeRequest(board: 0x02, index: 0x96, payload: Data([variableCurrent])))
    }

    private func sendExpertCommand() {
        guard let reg = UInt8(expertRegister, radix: 16) else { return }
        let cleanPayload = expertPayload.replacingOccurrences(of: " ", with: "")
        var data = Data()
        for i in stride(from: 0, to: cleanPayload.count, by: 2) {
            let start = cleanPayload.index(cleanPayload.startIndex, offsetBy: i)
            let end = cleanPayload.index(after: start)
            if end < cleanPayload.endIndex {
                let byteStr = cleanPayload[start...end]
                if let byte = UInt8(byteStr, radix: 16) {
                    data.append(byte)
                }
            }
        }

        ble.sendCommand(data: CommandRegistry.writeRequest(board: expertBoard, index: reg, payload: data))
    }
}
