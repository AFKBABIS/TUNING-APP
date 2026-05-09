import SwiftUI

struct DashboardView: View {
    @ObservedObject var ble: BLEService

    var body: some View {
        VStack(spacing: 20) {
            Text("Segway F2 Pro")
                .font(.largeTitle)
                .bold()

            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 20)
                    .frame(width: 250, height: 250)

                VStack {
                    Text("\(Int(ble.telemetry.speed))")
                        .font(.system(size: 80, weight: .bold))
                    Text("km/h")
                        .font(.title2)
                        .foregroundColor(.secondary)
                }
            }

            HStack(spacing: 40) {
                VStack {
                    Image(systemName: "bolt.fill")
                        .foregroundColor(.yellow)
                    Text("\(ble.telemetry.batteryPercentage)%")
                        .font(.headline)
                }

                VStack {
                    Image(systemName: "map.fill")
                        .foregroundColor(.blue)
                    Text(String(format: "%.1f km", ble.telemetry.remainingRange))
                        .font(.headline)
                }
            }

            Spacer()

            Button(action: {
                if ble.scooterState.connectionState == .disconnected {
                    ble.startScanning()
                }
            }) {
                Text(ble.scooterState.connectionState == .disconnected ? "Connect" : "Connected")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .padding()
        }
        .padding()
    }
}
