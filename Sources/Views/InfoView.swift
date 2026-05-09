import SwiftUI

struct InfoView: View {
    @ObservedObject var ble: BLEService

    var body: some View {
        List {
            Section(header: Text("Device Info")) {
                InfoRow(label: "Model", value: "Segway F2 Pro")
                InfoRow(label: "Serial Number", value: ble.scooterState.serialNumber)
                InfoRow(label: "MAC Address", value: ble.scooterState.macAddress)
            }

            Section(header: Text("Firmware Versions")) {
                InfoRow(label: "Dashboard", value: ble.scooterState.dashboardVersion)
                InfoRow(label: "Controller", value: ble.scooterState.mcuVersion)
                InfoRow(label: "Bluetooth", value: ble.scooterState.bleVersion)
                InfoRow(label: "Battery (BMS)", value: ble.scooterState.bmsVersion)
            }

            Section(header: Text("Battery Details")) {
                InfoRow(label: "Voltage", value: String(format: "%.2f V", ble.telemetry.voltage))
                InfoRow(label: "Current", value: String(format: "%.2f A", ble.telemetry.current))
                InfoRow(label: "Temperature", value: String(format: "%.1f °C", ble.telemetry.batteryTemp))
            }

            Section(header: Text("Remote Control")) {
                Button("Power Off Scooter", role: .destructive) {
                    ble.powerOff()
                }
            }
        }
        .navigationTitle("Information")
    }
}

struct InfoRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
            Spacer()
            Text(value)
                .foregroundColor(.secondary)
        }
    }
}
