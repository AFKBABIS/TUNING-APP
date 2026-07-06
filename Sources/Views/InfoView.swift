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

            Section(header: Text("Rechtliche Hinweise & Sicherheit")) {
                VStack(alignment: .leading, spacing: 10) {
                    Label("Wichtiger Hinweis", systemImage: "exclamationmark.triangle.fill")
                        .foregroundColor(.orange)
                        .font(.headline)
                    Text("Diese App dient ausschließlich zu Diagnosezwecken und zur Anzeige von Echtzeitdaten Ihres Fahrzeugs.")
                        .font(.caption)

                    Text("Sicherheitshinweise:")
                        .font(.subheadline)
                        .bold()
                    Text("• Betreiben Sie das Fahrzeug nur innerhalb der gesetzlichen Vorgaben.")
                        .font(.caption)
                    Text("• Führen Sie keine unautorisierten Änderungen an der Software oder Hardware durch.")
                        .font(.caption)
                    Text("• Überprüfen Sie regelmäßig den Reifendruck und die Bremsen für Ihre Sicherheit.")
                        .font(.caption)
                }
                .padding(.vertical, 5)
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
