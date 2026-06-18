import SwiftUI

struct DashboardView: View {
    @ObservedObject var ble: BLEService

    var body: some View {
        NavigationView {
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
                    NavigationLink(destination: BatteryDetailView(ble: ble)) {
                        VStack {
                            Image(systemName: "bolt.fill")
                                .foregroundColor(.yellow)
                            Text("\(ble.telemetry.batteryPercentage)%")
                                .font(.headline)
                        }
                    }
                    .buttonStyle(PlainButtonStyle())

                    VStack {
                        Image(systemName: "thermometer.medium")
                            .foregroundColor(.red)
                        Text(String(format: "%.1f °C", ble.telemetry.controllerTemp))
                            .font(.headline)
                    }

                    VStack {
                        Image(systemName: "gauge.medium")
                            .foregroundColor(.blue)
                        Text(String(format: "%.0f W", ble.telemetry.power))
                            .font(.headline)
                    }
                }

                VStack(spacing: 5) {
                    HStack {
                        Text("Bus-Strom")
                            .font(.caption)
                        Spacer()
                        Text(String(format: "%.1f A", ble.telemetry.current))
                            .font(.caption)
                    }
                    ProgressView(value: abs(ble.telemetry.current), total: 30)
                        .accentColor(ble.telemetry.current >= 0 ? .orange : .green)

                    HStack {
                        Text("Phasen-Strom")
                            .font(.caption)
                        Spacer()
                        Text(String(format: "%.1f A", ble.telemetry.phaseCurrent))
                            .font(.caption)
                    }
                    ProgressView(value: abs(ble.telemetry.phaseCurrent), total: 70)
                        .accentColor(.purple)
                }
                .padding(.horizontal)

                HStack(spacing: 20) {
                    Button(action: { ble.lock() }) {
                        VStack {
                            Image(systemName: "lock.fill")
                            Text("Sperren")
                        }
                    }
                    .buttonStyle(BorderedButtonStyle())

                    Button(action: { ble.unlock() }) {
                        VStack {
                            Image(systemName: "lock.open.fill")
                            Text("Entsperren")
                        }
                    }
                    .buttonStyle(BorderedButtonStyle())
                }
                .padding(.horizontal)

                Spacer()

                Button(action: {
                    if ble.scooterState.connectionState == .disconnected {
                        ble.startScanning()
                    }
                }) {
                    Text(ble.scooterState.connectionState == .disconnected ? "Verbinden" : (ble.scooterState.connectionState == .connecting ? "Verbinde..." : "Verbunden"))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(ble.scooterState.connectionState == .connected ? Color.green : Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .padding()
            }
            .padding()
            .navigationBarHidden(true)
        }
    }
}
