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

    // Settings
    @Published var cruiseControl: Bool = false
    @Published var tractionControl: Bool = false
    @Published var tailLightAlwaysOn: Bool = false
    @Published var autoLock: Bool = false
    @Published var kersLevel: Int = 1
    @Published var speedLimit: Int = 25

    // Field Weakening (SHFW specific)
    @Published var hasFieldWeakening: Bool = false
    @Published var fwStartSpeed: Int = 20
    @Published var fwInitialCurrent: Int = 500
    @Published var fwVariableCurrent: Int = 1000
}
