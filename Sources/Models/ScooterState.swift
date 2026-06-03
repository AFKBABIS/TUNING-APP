import Foundation

enum ConnectionState {
    case disconnected
    case scanning
    case connecting
    case authenticating
    case connected
}

class ScooterState: ObservableObject {
    @Published var connectionState: ConnectionState = .disconnected
    @Published var name: String = "Not Connected"
    @Published var serialNumber: String = ""
    @Published var macAddress: String = ""

    // Hardware Info
    @Published var dashboardVersion: String = ""
    @Published var mcuVersion: String = ""
    @Published var bleVersion: String = ""
    @Published var bmsVersion: String = ""

    // Capabilities
    @Published var hasFieldWeakening: Bool = true
}
