import Foundation

struct TelemetryData {
    var speed: Double = 0.0 // km/h
    var batteryPercentage: Int = 0
    var remainingRange: Double = 0.0 // km
    var totalMileage: Double = 0.0 // km

    var current: Double = 0.0 // A
    var phaseCurrent: Double = 0.0 // A
    var voltage: Double = 0.0 // V
    var power: Double = 0.0 // W

    var controllerTemp: Double = 0.0 // °C
    var batteryTemp: Double = 0.0 // °C
    var cellVoltages: [Double] = [] // V

    var ridingMode: Int = 0 // 0: Eco, 1: Drive, 2: Sport
    var speedLimit: Int = 0 // km/h

    // Field Weakening (Diagnostic)
    var fwStartSpeed: Int = 0
    var fwInitialCurrent: Int = 0
    var fwVariableCurrent: Int = 0

    // Store all polled registers for deep diagnostic: [BoardID: [RegisterIndex: Data]]
    var rawRegisters: [UInt8: [UInt8: Data]] = [:]
}
