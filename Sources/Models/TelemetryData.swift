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

    var ridingMode: Int = 0 // 0: Eco, 1: Drive, 2: Sport

    // Store all polled registers for deep diagnostic
    // Key 1: Board ID (DIS: 0x01, MCU: 0x02, BLE: 0x04, BMS: 0x05)
    // Key 2: Register Index
    var rawRegisters: [UInt8: [UInt8: Data]] = [
        0x01: [:],
        0x02: [:],
        0x04: [:],
        0x05: [:]
    ]
}
