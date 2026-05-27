import SwiftUI

struct ContentView: View {
    @StateObject private var ble = BLEService()
    @State private var selection = 0

    var body: some View {
        TabView(selection: $selection) {
            DashboardView(ble: ble)
                .tabItem {
                    Image(systemName: "speedometer")
                    Text("Dashboard")
                }
                .tag(0)

            NavigationView {
                TuningView(ble: ble)
            }
            .tabItem {
                Image(systemName: "hammer.fill")
                Text("Tuning")
            }
            .tag(1)

            NavigationView {
                InfoView(ble: ble)
            }
            .tabItem {
                Image(systemName: "info.circle")
                Text("Informationen")
            }
            .tag(2)
        }
    }
}
