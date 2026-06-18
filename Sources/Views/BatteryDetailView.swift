import SwiftUI

struct BatteryDetailView: View {
    @ObservedObject var ble: BLEService

    var body: some View {
        List {
            Section(header: Text("Allgemeiner Status")) {
                HStack {
                    Text("Ladestand")
                    Spacer()
                    Text("\(ble.telemetry.batteryPercentage)%")
                        .bold()
                }
                HStack {
                    Text("Gesamtspannung")
                    Spacer()
                    Text(String(format: "%.2f V", ble.telemetry.voltage))
                }
                HStack {
                    Text("Stromstärke")
                    Spacer()
                    Text(String(format: "%.2f A", ble.telemetry.current))
                }
                HStack {
                    Text("Temperatur")
                    Spacer()
                    Text(String(format: "%.1f °C", ble.telemetry.batteryTemp))
                }
            }

            Section(header: Text("Zellspannungen (BMS)")) {
                ForEach(0..<15, id: \.self) { i in
                    let regIdx = CommandRegistry.regCellVoltagesStart + UInt8(i * 2)
                    let voltage = getCellVoltage(regIndex: regIdx)
                    HStack {
                        Text("Zelle \(i + 1)")
                        Spacer()
                        Text(voltage > 0 ? String(format: "%.3f V", voltage) : "--")
                            .font(.system(.body, design: .monospaced))
                    }
                }
            }

            Section(header: Text("BMS Gesundheit")) {
                HStack {
                    Text("Zellen-Balance")
                    Spacer()
                    Text(calculateBalance())
                }
            }
        }
        .navigationTitle("Akkudetails")
    }

    private func getCellVoltage(regIndex: UInt8) -> Double {
        guard let data = ble.telemetry.rawRegisters[CommandRegistry.boardBMS]?[regIndex], data.count >= 2 else {
            return 0.0
        }
        let raw = UInt16(data[0]) | UInt16(data[1]) << 8
        return Double(raw) / 1000.0
    }

    private func calculateBalance() -> String {
        var minV = 5.0
        var maxV = 0.0
        var count = 0

        for i in 0..<15 {
            let v = getCellVoltage(regIndex: CommandRegistry.regCellVoltagesStart + UInt8(i * 2))
            if v > 2.0 {
                minV = min(minV, v)
                maxV = max(maxV, v)
                count += 1
            }
        }

        if count == 0 { return "Unbekannt" }
        let diff = maxV - minV
        if diff < 0.030 {
            return "Exzellent (\(Int(diff * 1000)) mV)"
        } else if diff < 0.100 {
            return "Gut (\(Int(diff * 1000)) mV)"
        } else {
            return "Prüfen! (\(Int(diff * 1000)) mV)"
        }
    }
}
