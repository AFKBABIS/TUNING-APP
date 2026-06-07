import Foundation

class IAPService {
    static let cmdIapBegin: UInt8 = 0x07
    static let cmdIapWr: UInt8 = 0x08
    static let cmdIapCrc: UInt8 = 0x09
    static let cmdIapReset: UInt8 = 0x0A
    static let cmdIapAck: UInt8 = 0x0B

    struct IAPHeader {
        let board: UInt8
        let targetBoard: UInt8
        let cmd: UInt8
        let index: UInt8
        let length: UInt8
    }

    func createBeginPacket(targetBoard: UInt8, firmwareSize: UInt32) -> Data {
        var data = Data([0x3E, targetBoard, IAPService.cmdIapBegin, 0x00, 0x04])
        data.append(UInt8((firmwareSize >> 24) & 0xFF))
        data.append(UInt8((firmwareSize >> 16) & 0xFF))
        data.append(UInt8((firmwareSize >> 8) & 0xFF))
        data.append(UInt8(firmwareSize & 0xFF))
        return data
    }

    func createDataPackets(targetBoard: UInt8, firmwareData: Data) -> [Data] {
        let chunkSize = 128
        var packets: [Data] = []
        var offset = 0

        while offset < firmwareData.count {
            let end = min(offset + chunkSize, firmwareData.count)
            let chunk = firmwareData.subdata(in: offset..<end)

            var packet = Data([0x3E, targetBoard, IAPService.cmdIapWr])
            packet.append(UInt8((offset / chunkSize) & 0xFF)) // Modular arithmetic for large files
            packet.append(UInt8(chunk.count))
            packet.append(chunk)

            packets.append(packet)
            offset += chunkSize
        }

        return packets
    }

    func createCrcPacket(targetBoard: UInt8, firmwareData: Data) -> Data {
        let crc = calculateCRC(data: firmwareData)
        var data = Data([0x3E, targetBoard, IAPService.cmdIapCrc, 0x00, 0x02])
        data.append(UInt8((crc >> 8) & 0xFF))
        data.append(UInt8(crc & 0xFF))
        return data
    }

    func createResetPacket(targetBoard: UInt8) -> Data {
        return Data([0x3E, targetBoard, IAPService.cmdIapReset, 0x00, 0x00])
    }

    func calculateCRC(data: Data) -> UInt16 {
        var crc: UInt16 = 0xFFFF
        for byte in data {
            crc = (crc >> 8) | (crc << 8)
            crc ^= UInt16(byte)
            crc ^= (crc & 0xFF) >> 4
            crc ^= (crc << 12)
            crc ^= (crc & 0xFF) << 5
        }
        return crc
    }
}
