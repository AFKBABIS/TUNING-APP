import Foundation

struct TelemetryData {
    var speed: Double = 0.0 // km/h
    var batteryPercentage: Int = 0
    var remainingRange: Double = 0.0 // km
    var totalMileage: Double = 0.0 // km

    var current: Double = 0.0 // A
    var voltage: Double = 0.0 // V
    var power: Double = 0.0 // W

    var controllerTemp: Double = 0.0 // °C
    var batteryTemp: Double = 0.0 // °C
    var mcuVoltage: Double = 0.0 // V

    var ridingMode: Int = 0 // 0: Eco, 1: Drive, 2: Sport

    var cruiseControlEnabled: Bool = false
    var tractionControlEnabled: Bool = false
    var tailLightAlwaysOn: Bool = false
    var autoLockEnabled: Bool = false
    var kersLevel: Int = 1 // 0: Weak, 1: Medium, 2: Strong
}
