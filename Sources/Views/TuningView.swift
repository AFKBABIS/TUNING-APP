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

            Section(header: Text("Feldschwächung (Advanced Tuning)")) {
                VStack(alignment: .leading) {
                    Text("Diese Funktionen benötigen eine kompatible Custom-Firmware (z.B. SHFW).")
                        .font(.caption)
                        .foregroundColor(.orange)

                    VStack {
                        HStack {
                            Text("Start-Geschwindigkeit")
                            Spacer()
                            Text("\(Int(fwStartSpeed)) km/h")
                        }
                        Slider(value: $fwStartSpeed, in: 0...40, step: 1)
                    }

                    VStack {
                        HStack {
                            Text("Anfangsstrom")
                            Spacer()
                            Text("\(Int(fwInitialCurrent)) A")
                        }
                        Slider(value: $fwInitialCurrent, in: 0...20, step: 1)
                    }

                    VStack {
                        HStack {
                            Text("Variabler Strom")
                            Spacer()
                            Text("\(Int(fwVariableCurrent)) A")
                        }
                        Slider(value: $fwVariableCurrent, in: 0...30, step: 1)
                    }

                    Button("Feldschwächung anwenden") {
                        ble.setFieldWeakening(startSpeed: Int(fwStartSpeed), initialCurrent: Int(fwInitialCurrent), variableCurrent: Int(fwVariableCurrent))
                    }
                    .frame(maxWidth: .infinity)
                    .buttonStyle(.borderedProminent)
                    .padding(.top, 5)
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
            Button("Risiko verstehen & Flashen", role: .destructive) {
                if let data = firmwareData {
                    ble.flashFirmware(data: data, targetBoard: selectedBoard)
                }
            }
        } message: {
            Text("Bevor Sie fortfahren, stellen Sie sicher:\n1. Akkustand ist über 50%\n2. Bluetooth-Verbindung ist stabil\n3. Scooter steht sicher\n4. Firmware ist für Segway F2 Pro geeignet\n\nEin Fehler kann den Controller zerstören.")
        }
    }
}
