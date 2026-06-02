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

    // Field Weakening (Feldschwächung)
    var fwStartSpeed: Int = 0
    var fwInitialCurrent: Int = 0
    var fwVariableCurrent: Int = 0

    // Store all polled registers for deep diagnostic: BoardID -> [RegisterIndex: Data]
    var rawRegisters: [UInt8: [UInt8: Data]] = [
        0x01: [:], // DIS
        0x02: [:], // MCU
        0x04: [:], // BLE
        0x05: [:]  // BMS
    ]

    // Helper for BMS cell voltages
    func getCellVoltages() -> [Double] {
        guard let bmsRegs = rawRegisters[0x05] else { return [] }
        var voltages: [Double] = []
        // Usually registers 0x40-0x4F store cell voltages in 16-bit LE (milliVolts)
        for i in 0x40...0x4F {
            if let data = bmsRegs[UInt8(i)], data.count >= 2 {
                let v = Double(UInt16(data[0]) | UInt16(data[1]) << 8) / 1000.0
                voltages.append(v)
            }
        }
        return voltages
    }
}
