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
                        Image(systemName: "map.fill")
                            .foregroundColor(.blue)
                        Text(String(format: "%.1f km", ble.telemetry.totalMileage))
                            .font(.headline)
                        Text("Gesamt")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }

                VStack(spacing: 10) {
                    Text("Leistungsabgabe")
                        .font(.headline)

                    HStack {
                        VStack {
                            Text("Batteriestrom")
                                .font(.caption2)
                            Text(String(format: "%.1f A", ble.telemetry.current))
                                .font(.system(.body, design: .monospaced))
                        }
                        Spacer()
                        VStack {
                            Text("Phasenstrom")
                                .font(.caption2)
                            Text(String(format: "%.1f A", ble.telemetry.phaseCurrent))
                                .font(.system(.body, design: .monospaced))
                        }
                        Spacer()
                        VStack {
                            Text("Leistung")
                                .font(.caption2)
                            Text(String(format: "%.0f W", ble.telemetry.current * ble.telemetry.voltage))
                                .font(.system(.body, design: .monospaced))
                        }
                    }

                    ProgressView(value: abs(ble.telemetry.current), total: 35)
                        .accentColor(ble.telemetry.current >= 0 ? .orange : .green)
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
                    Text(ble.scooterState.connectionState == .disconnected ? "Verbinden" : "Verbunden")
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
