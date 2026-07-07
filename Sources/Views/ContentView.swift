import SwiftUI

struct ContentView: View {
    @StateObject private var ble = BLEService()
    @State private var selection = 0

    var body: some View {
        TabView(selection: $selection) {
            DashboardView(ble: ble)
                .tabItem {
                    Image(systemName: "speedometer")
                    Text("Tacho")
                }
                .tag(0)

            NavigationView {
                SettingsView(ble: ble)
            }
            .tabItem {
                Image(systemName: "gearshape.fill")
                Text("Einstellungen")
            }
            .tag(1)

            NavigationView {
                InfoView(ble: ble)
            }
            .tabItem {
                Image(systemName: "info.circle")
                Text("Info")
            }
            .tag(2)
        }
    }
}
