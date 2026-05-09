import SwiftUI

struct BatteryDetailView: View {
    @ObservedObject var ble: BLEService

    var body: some View {
        List {
            Section(header: Text("General Status")) {
                HStack {
                    Text("Percentage")
                    Spacer()
                    Text("\(ble.telemetry.batteryPercentage)%")
                }
                HStack {
                    Text("Total Voltage")
                    Spacer()
                    Text(String(format: "%.2f V", ble.telemetry.voltage))
                }
                HStack {
                    Text("Temperature")
                    Spacer()
                    Text(String(format: "%.1f °C", ble.telemetry.batteryTemp))
                }
            }

            Section(header: Text("Cell Voltages (Estimated)")) {
                ForEach(1...10, id: \.self) { cell in
                    HStack {
                        Text("Cell \(cell)")
                        Spacer()
                        // This is estimated since we don't have all cell data yet
                        Text(String(format: "%.3f V", ble.telemetry.voltage / 10.0))
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .navigationTitle("Battery Detail")
    }
}
