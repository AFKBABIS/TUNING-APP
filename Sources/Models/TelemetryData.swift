import Foundation

struct TelemetryData {
    var speed: Double = 0.0 // km/h
    var batteryPercentage: Int = 0
    var remainingRange: Double = 0.0 // km
    var totalMileage: Double = 0.0 // km

    var current: Double = 0.0 // A
    var voltage: Double = 0.0 // V
    var mcuVoltage: Double = 0.0 // V
    var bmsVoltage: Double = 0.0 // V
    var power: Double = 0.0 // W

    var controllerTemp: Double = 0.0 // °C
    var batteryTemp: Double = 0.0 // °C

    var ridingMode: Int = 0 // 0: Eco, 1: Drive, 2: Sport

    // Store all polled registers for deep diagnostic
    // Map Board ID -> Register Index -> Data
    var rawRegisters: [UInt8: [UInt8: Data]] = [:]
}
