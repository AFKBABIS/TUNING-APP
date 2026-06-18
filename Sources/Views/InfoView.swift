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

            Section(header: Text("System-Architektur (Hacking Info)")) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Der Segway F2 Pro nutzt das 'Encryption2' Protokoll zur Kommunikation.")
                        .font(.subheadline)
                    Text("Es gibt 4 Hauptkomponenten (Boards):")
                        .font(.subheadline).bold()
                    BulletPoint(text: "DIS (0x01): Das Dashboard & UI")
                    BulletPoint(text: "MCU (0x02): Der Motor-Controller")
                    BulletPoint(text: "BLE (0x04): Das Bluetooth-Modul")
                    BulletPoint(text: "BMS (0x05): Das Batterie-Management")

                    Divider()

                    Text("Feldschwächung (Field Weakening):")
                        .font(.subheadline).bold()
                    Text("Diese Technik verschiebt das Magnetfeld des Motors, um bei höheren Drehzahlen weniger Gegenspannung (Back-EMF) zu erzeugen. Dies ermöglicht höhere Endgeschwindigkeiten, erhöht aber die Hitzeentwicklung im Controller.")
                        .font(.caption)

                    Text("Die App nutzt einen 3-stufigen Handshake (PRE_COMM, SET_PWD, AUTH) mit AES-128 Verschlüsselung.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.vertical, 5)
            }

            Section(header: Text("Diagnose")) {
                NavigationLink("Erweiterte Echtzeitdaten (Live)") {
                    DiagnosticDataView(ble: ble)
                }
                NavigationLink("Detaillierte Akkudaten") {
                    BatteryDetailView(ble: ble)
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

struct BulletPoint: View {
    let text: String
    var body: some View {
        HStack(alignment: .top) {
            Text("•")
            Text(text)
        }
        .font(.caption)
    }
}
