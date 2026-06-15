import Foundation

struct Command {
    let board: UInt8
    let index: UInt8
    let length: UInt8
}

struct CommandRegistry {
    // Boards
    static let boardDIS: UInt8 = 0x01
    static let boardMCU: UInt8 = 0x02
    static let boardBLE: UInt8 = 0x04
    static let boardBMS: UInt8 = 0x05
    static let boardECU: UInt8 = 0x09

    // Commands
    static let cmdRead: UInt8 = 0x01
    static let cmdWrite: UInt8 = 0x02
    static let cmdWriteNR: UInt8 = 0x03
    static let cmdWriteBit: UInt8 = 0x06

    // Registers (DIS)
    static let regSerialNumber: UInt8 = 0x10
    static let regSpeed: UInt8 = 0x26
    static let regSpeedLimit: UInt8 = 0x93
    static let regBatteryPercentage: UInt8 = 0xB5
    static let regTotalMileage: UInt8 = 0xB7
    static let regRidingMode: UInt8 = 0x74
    static let regCurrent: UInt8 = 0xBD
    static let regOdometer: UInt8 = 0xB7
    static let regKersLevel: UInt8 = 0x82
    static let regFeatures: UInt8 = 0x7D // Cruise, Auto-Lock, Tail Light, etc.
    static let regTCS: UInt8 = 0x7C

    // Registers (MCU)
    static let regMcuPhaseCurrent: UInt8 = 0x20
    static let regMcuTemp: UInt8 = 0x25 // Controller Temp
    static let regMcuVoltage: UInt8 = 0x1F // MCU Voltage
    static let regFieldWeakeningStartSpeed: UInt8 = 0x94
    static let regFieldWeakeningInitialCurrent: UInt8 = 0x95
    static let regFieldWeakeningVariableCurrent: UInt8 = 0x96

    // Registers (BMS)
    static let regBmsRemainingCapacity: UInt8 = 0x16
    static let regBmsTotalCapacity: UInt8 = 0x14
    static let regBmsCycleCount: UInt8 = 0x18
    static let regBmsTemp: UInt8 = 0x1C // Battery Temp
    static let regBmsVoltage: UInt8 = 0x1A // Battery Voltage
    static let regBmsCellBase: UInt8 = 0x40 // Start of 16 cell voltages

    // Registers (BLE)
    static let regPowerOff: UInt8 = 0x46

    static func readRequest(board: UInt8, index: UInt8, length: UInt8) -> Data {
        return Data([0x3E, board, cmdRead, index, length])
    }

    static func writeRequest(board: UInt8, index: UInt8, payload: Data) -> Data {
        var data = Data([0x3E, board, cmdWrite, index])
        data.append(payload)
        return data
    }

    static func writeBitRequest(board: UInt8, index: UInt8, bit: UInt8, value: Bool) -> Data {
        let bitValue: UInt8 = value ? 1 : 0
        return Data([0x3E, board, cmdWriteBit, index, bit, bitValue])
    }
}
