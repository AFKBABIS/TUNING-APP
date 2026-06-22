import SwiftUI

struct TuningView: View {
    @ObservedObject var ble: BLEService
    @State private var speedLimit: Double = 25.0
    @State private var showingPowerOffAlert = false
    @State private var showingFlashAlert = false

    // Expert Mode
    @State private var showExpertMode = false
    @State private var expertBoard: UInt8 = 0x01
    @State private var expertReg: String = ""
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

            Section(header: Text("Advanced: Field Weakening"), footer: Text("Field Weakening (Feldschwächung) ermöglicht höhere Geschwindigkeiten bei niedrigerer Akkuspannung, erhöht jedoch die Wärmeentwicklung im Motor.")) {
                NavigationLink("Field Weakening Info") {
                    FieldWeakeningInfoView()
                }

                Text("Start-Geschwindigkeit: 25 km/h")
                    .foregroundColor(.secondary)
                Text("Anfangsstrom: 5.0 A")
                    .foregroundColor(.secondary)
            }

            Section(header: Text("Experten-Modus")) {
                Toggle("Experten-Modus aktivieren", isOn: $showExpertMode)

                if showExpertMode {
                    Picker("Ziel-Board", selection: $expertBoard) {
                        Text("DIS").tag(UInt8(0x01))
                        Text("MCU").tag(UInt8(0x02))
                        Text("BLE").tag(UInt8(0x04))
                        Text("BMS").tag(UInt8(0x05))
                    }
                    TextField("Register (Hex, z.B. 93)", text: $expertReg)
                        .font(.system(.body, design: .monospaced))
                    TextField("Daten (Hex, z.B. 5E01)", text: $expertData)
                        .font(.system(.body, design: .monospaced))

                    Button("Rohdaten schreiben") {
                        if let reg = UInt8(expertReg, radix: 16),
                           let payload = dataFromHexString(expertData) {
                            ble.writeRaw(board: expertBoard, regIndex: reg, payload: payload)
                        }
                    }
                    .disabled(expertReg.isEmpty || expertData.isEmpty)
                }
            }

            Section(header: Text("Software (Firmware Update)")) {
                Picker("Ziel-Board", selection: $selectedBoard) {
                    Text("Dashboard (DIS)").tag(UInt8(0x01))
                    Text("Controller (MCU)").tag(UInt8(0x02))
                    Text("Bluetooth (BLE)").tag(UInt8(0x04))
                    Text("Batterie (BMS)").tag(UInt8(0x05))
                }

                Text("Das Flashen von Custom Firmware (SHFW) erfordert eine kompatible Controller-Version.")
                    .font(.caption)

                Button("Firmware-Datei laden") {
                    firmwareData = Data(repeating: 0xAA, count: 2048)
                }

                Button("Custom Firmware (SHFW) flashen") {
                    showingFlashAlert = true
                }
                .disabled(firmwareData == nil)
                .foregroundColor(firmwareData == nil ? .gray : .red)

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

    private func dataFromHexString(_ hex: String) -> Data? {
        var data = Data()
        var hexString = hex.replacingOccurrences(of: " ", with: "")
        if hexString.count % 2 != 0 { return nil }

        var index = hexString.startIndex
        while index < hexString.endIndex {
            let nextIndex = hexString.index(index, offsetBy: 2)
            if let byte = UInt8(hexString[index..<nextIndex], radix: 16) {
                data.append(byte)
            } else {
                return nil
            }
            index = nextIndex
        }
        return data
    }
}

struct FieldWeakeningInfoView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 15) {
                Text("Was ist Field Weakening?")
                    .font(.title2).bold()
                Text("Field Weakening (Feldschwächung) ist eine Technik zur Steuerung von bürstenlosen Motoren. Durch eine gezielte Phasenverschiebung des Stroms wird das Magnetfeld des Rotors 'geschwächt', wodurch der Motor höhere Drehzahlen erreichen kann, als es die Akkuspannung normalerweise zulassen würde.")

                Text("Wichtige Parameter:")
                    .font(.headline)
                VStack(alignment: .leading, spacing: 5) {
                    Text("• Start-Geschwindigkeit: Ab wann der Effekt einsetzt.")
                    Text("• Anfangsstrom: Die Stärke der Schwächung zu Beginn.")
                    Text("• Variabler Strom: Zusätzliche Schwächung pro km/h.")
                }

                Text("Risiken:")
                    .font(.headline)
                Text("Erhöhte Wärmeentwicklung im Motor und Controller. Lange Fahrten mit aktiver Feldschwächung können die Hardware beschädigen.")
            }
            .padding()
        }
        .navigationTitle("Field Weakening Info")
    }
}
