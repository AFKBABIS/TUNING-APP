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

            Section(header: Text("Hacking & Tuning Guide")) {
                Text("Dieses Tool ermöglicht das Überschreiben der Firmware (IAP). Für maximale Leistung empfehlen wir die 'ScooterHacking Firmware' (SHFW).")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Link("SHFW Dokumentation (Extern)", destination: URL(string: "https://scooterhacking.org")!)
                    .font(.footnote)
            }

            Section(header: Text("Rechtliche Hinweise")) {
                Text("WARNUNG: Die Modifikation Ihres E-Rollers kann illegal sein und zum Verlust der Versicherung und Garantie führen. Nutzen Sie diese Funktionen nur auf Privatgelände.")
                    .font(.caption)
                    .foregroundColor(.red)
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
