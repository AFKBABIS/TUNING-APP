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
    static let boardECU: UInt8 = 0x09

    // Commands
    static let cmdRead: UInt8 = 0x01
    static let cmdWrite: UInt8 = 0x02
    static let cmdWriteNR: UInt8 = 0x03

    // Registers (DIS)
    static let regSpeed: UInt8 = 0x26
    static let regSpeedLimit: UInt8 = 0x93
    static let regBatteryPercentage: UInt8 = 0xB5
    static let regTotalMileage: UInt8 = 0xB7
    static let regRidingMode: UInt8 = 0x74

    // Registers (MCU)
    static let regCurrent: UInt8 = 0x21 // Example index for current
    static let regVoltage: UInt8 = 0x20 // Example index for voltage

    static func readRequest(board: UInt8, index: UInt8, length: UInt8) -> Data {
        var data = Data([0x3E, board, cmdRead, index, length])
        return data
    }

    static func writeRequest(board: UInt8, index: UInt8, payload: Data) -> Data {
        var data = Data([0x3E, board, cmdWrite, index])
        data.append(payload)
        return data
    }
}
