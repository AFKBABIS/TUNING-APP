import SwiftUI

struct InfoView: View {
    @ObservedObject var ble: BLEService

    var body: some View {
        List {
            Section(header: Text("Hardware-Informationen")) {
                HStack {
                    Text("Modell")
                    Spacer()
                    Text("Segway F2 Pro")
                }
                HStack {
                    Text("Seriennummer")
                    Spacer()
                    Text(ble.scooterState.serialNumber)
                        .font(.system(.body, design: .monospaced))
                }
            }

            Section(header: Text("Firmware-Versionen")) {
                HStack {
                    Text("Dashboard (DIS)")
                    Spacer()
                    Text(ble.scooterState.dashboardVersion)
                }
                HStack {
                    Text("Controller (MCU)")
                    Spacer()
                    Text(ble.scooterState.mcuVersion)
                }
                HStack {
                    Text("Bluetooth (BLE)")
                    Spacer()
                    Text(ble.scooterState.bleVersion)
                }
                HStack {
                    Text("Batterie (BMS)")
                    Spacer()
                    Text(ble.scooterState.bmsVersion)
                }
            }

            Section(header: Text("Diagnose & Support")) {
                NavigationLink(destination: DiagnosticDataView(ble: ble)) {
                    HStack {
                        Image(systemName: "waveform.path.ecg")
                        Text("Erweiterte Diagnose (Register)")
                    }
                }

                Link(destination: URL(string: "https://scooterhacking.org")!) {
                    HStack {
                        Image(systemName: "safari")
                        Text("ScooterHacking Wiki")
                    }
                }
            }

            Section(header: Text("App Info")) {
                HStack {
                    Text("Version")
                    Spacer()
                    Text("1.0.0 (Expert Edition)")
                }
            }
        }
        .navigationTitle("Info")
    }
}
