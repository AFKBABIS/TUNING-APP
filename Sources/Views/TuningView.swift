import SwiftUI

struct TuningView: View {
    @ObservedObject var ble: BLEService
    @State private var speedLimit: Double = 25.0
    @State private var showingPowerOffAlert = false
    @State private var showingFlashAlert = false

    // Firmware Update State
    @State private var selectedBoard: UInt8 = 0x01
    @State private var firmwareData: Data? = nil

    // Experten-Modus State
    @State private var expertBoard: UInt8 = 0x01
    @State private var expertRegister: String = "93"
    @State private var expertValue: String = "015E"
    @State private var expertModeEnabled = false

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

            Section(header: Text("Hacking & SHFW Information")) {
                Text("Field Weakening (Feldschwächung):")
                    .font(.headline)
                Text("Ermöglicht höhere Endgeschwindigkeiten durch Reduzierung des Magnetfelds bei hohen Drehzahlen. Erfordert SHFW.")
                    .font(.caption)

                Text("Custom Firmware (SHFW):")
                    .font(.headline)
                Text("Vollständige Kontrolle über Stromstärken, DPC-Kurven und Sicherheitslimits. Installation erfordert meist ST-Link bei neueren Versionen.")
                    .font(.caption)
            }

            Section(header: Text("Experten-Modus (Regelwerk überschreiben)")) {
                Toggle("Experten-Modus aktivieren", isOn: $expertModeEnabled)

                if expertModeEnabled {
                    Picker("Board", selection: $expertBoard) {
                        Text("DIS").tag(UInt8(0x01))
                        Text("MCU").tag(UInt8(0x02))
                        Text("BLE").tag(UInt8(0x04))
                        Text("BMS").tag(UInt8(0x05))
                    }

                    HStack {
                        Text("Register (Hex)")
                        TextField("93", text: $expertRegister)
                            .multilineTextAlignment(.trailing)
                    }

                    HStack {
                        Text("Wert (Hex)")
                        TextField("015E", text: $expertValue)
                            .multilineTextAlignment(.trailing)
                    }

                    Button("Register schreiben") {
                        writeExpertRegister()
                    }
                    .foregroundColor(.red)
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

    private func writeExpertRegister() {
        guard let reg = UInt8(expertRegister, radix: 16) else { return }
        let payload = Data(hexString: expertValue)
        ble.sendCommand(data: CommandRegistry.writeRequest(board: expertBoard, index: reg, payload: payload))
    }
}

extension Data {
    init(hexString: String) {
        self.init()
        var hex = hexString.replacingOccurrences(of: " ", with: "")
        if hex.count % 2 != 0 { hex = "0" + hex }

        var index = hex.startIndex
        while index < hex.endIndex {
            let nextIndex = hex.index(index, offsetBy: 2)
            if let byte = UInt8(hex[index..<nextIndex], radix: 16) {
                self.append(byte)
            }
            index = nextIndex
        }
    }
}
