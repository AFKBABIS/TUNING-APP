import SwiftUI

struct InfoView: View {
    @ObservedObject var ble: BLEService

    var body: some View {
        List {
            Section(header: Text("Geräte-Info")) {
                InfoRow(label: "Modell", value: "Segway F2 Pro")
                InfoRow(label: "Seriennummer", value: ble.scooterState.serialNumber)
                InfoRow(label: "MAC-Adresse", value: ble.scooterState.macAddress)
            }

            Section(header: Text("Firmware-Versionen")) {
                InfoRow(label: "Dashboard", value: ble.scooterState.dashboardVersion)
                InfoRow(label: "Controller (DRV)", value: ble.scooterState.mcuVersion)
                InfoRow(label: "Bluetooth (BLE)", value: ble.scooterState.bleVersion)
                InfoRow(label: "Batterie (BMS)", value: ble.scooterState.bmsVersion)
            }

            Section(header: Text("Akku-Details")) {
                InfoRow(label: "Spannung", value: String(format: "%.2f V", ble.telemetry.voltage))
                InfoRow(label: "Stromstärke", value: String(format: "%.2f A", ble.telemetry.current))
                InfoRow(label: "Temperatur", value: String(format: "%.1f °C", ble.telemetry.batteryTemp))
            }

            Section(header: Text("Fernsteuerung")) {
                Button("E-Roller ausschalten", role: .destructive) {
                    ble.powerOff()
                }
            }
        }
        .navigationTitle("Informationen")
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
