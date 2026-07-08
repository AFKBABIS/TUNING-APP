import SwiftUI

struct InfoView: View {
    @ObservedObject var ble: BLEService

    var body: some View {
        List {
            Section(header: Text("Geräteinformationen")) {
                InfoRow(label: "Modell", value: "Segway F2 Pro")
                InfoRow(label: "Seriennummer", value: ble.scooterState.serialNumber)
                InfoRow(label: "MAC-Adresse", value: ble.scooterState.macAddress)
            }

            Section(header: Text("Firmware-Versionen")) {
                InfoRow(label: "Dashboard", value: ble.scooterState.dashboardVersion)
                InfoRow(label: "Controller", value: ble.scooterState.mcuVersion)
                InfoRow(label: "Bluetooth", value: ble.scooterState.bleVersion)
                InfoRow(label: "Batterie (BMS)", value: ble.scooterState.bmsVersion)
            }

            Section(header: Text("Batteriedetails")) {
                InfoRow(label: "Spannung", value: String(format: "%.2f V", ble.telemetry.voltage))
                InfoRow(label: "Stromstärke", value: String(format: "%.2f A", ble.telemetry.current))
                InfoRow(label: "Temperatur", value: String(format: "%.1f °C", ble.telemetry.batteryTemp))

                NavigationLink("Detaillierte Akkudaten") {
                    BatteryDetailView(ble: ble)
                }
            }

            Section(header: Text("Diagnose")) {
                NavigationLink("Erweiterte Echtzeitdaten") {
                    DiagnosticDataView(ble: ble)
                }
            }

            Section(header: Text("Rechtliche Hinweise")) {
                Text("Die Nutzung dieser App erfolgt auf eigene Gefahr. Modifikationen an der Fahrzeugsoftware können zum Erlöschen der Betriebserlaubnis und der Garantie führen. Achten Sie stets auf die Sicherheit im Straßenverkehr und halten Sie sich an die örtlichen Gesetze.")
                    .font(.caption)
                    .foregroundColor(.secondary)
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
