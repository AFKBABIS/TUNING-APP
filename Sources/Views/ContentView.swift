import SwiftUI

struct ContentView: View {
    @StateObject var ble = BLEService()

    var body: some View {
        TabView {
            NavigationView {
                DashboardView(ble: ble)
            }
            .tabItem {
                Label("Tacho", systemImage: "speedometer")
            }

            NavigationView {
                TuningView(ble: ble)
            }
            .tabItem {
                Label("Tuning", systemImage: "slider.horizontal.3")
            }

            NavigationView {
                BatteryDetailView(ble: ble)
            }
            .tabItem {
                Label("Akku", systemImage: "battery.100")
            }

            NavigationView {
                DiagnosticDataView(ble: ble)
            }
            .tabItem {
                Label("Diagnose", systemImage: "ant")
            }

            NavigationView {
                InfoView()
            }
            .tabItem {
                Label("Info", systemImage: "info.circle")
            }
        }
    }
}
