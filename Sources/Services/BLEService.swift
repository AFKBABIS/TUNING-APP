import Foundation
import CoreBluetooth

class BLEService: NSObject, ObservableObject, CBCentralManagerDelegate, CBPeripheralDelegate {
    private var centralManager: CBCentralManager!
    private var scooterPeripheral: CBPeripheral?
    private var writeCharacteristic: CBCharacteristic?
    private let iap = IAPService()

    private let serviceUUID = CBUUID(string: "6e400001-b5a3-f393-e0a9-e50e24dcca9e")
    private let writeUUID = CBUUID(string: "6e400002-b5a3-f393-e0a9-e50e24dcca9e")
    private let notifyUUID = CBUUID(string: "6e400003-b5a3-f393-e0a9-e50e24dcca9e")

    @Published var session = NinebotSession()
    @Published var scooterState = ScooterState()
    @Published var telemetry = TelemetryData()

    override init() {
        super.init()
        centralManager = CBCentralManager(delegate: self, queue: nil)
    }

    func startScanning() {
        scooterState.connectionState = .scanning
        centralManager.scanForPeripherals(withServices: [serviceUUID], options: nil)
    }

    // MARK: - CBCentralManagerDelegate

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if central.state != .poweredOn {
            scooterState.connectionState = .disconnected
        }
    }

    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi: NSNumber) {
        scooterPeripheral = peripheral
        scooterPeripheral?.delegate = self
        scooterState.connectionState = .connecting
        centralManager.stopScanning()
        centralManager.connect(peripheral, options: nil)
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        scooterState.connectionState = .authenticating
        peripheral.discoverServices([serviceUUID])
    }

    // MARK: - CBPeripheralDelegate

    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        guard let services = peripheral.services else { return }
        for service in services {
            peripheral.discoverCharacteristics([writeUUID, notifyUUID], for: service)
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        guard let characteristics = service.characteristics else { return }
        for characteristic in characteristics {
            if characteristic.uuid == writeUUID {
                writeCharacteristic = characteristic
            } else if characteristic.uuid == notifyUUID {
                peripheral.setNotifyValue(true, for: characteristic)
            }
        }

        // Start Handshake
        if let name = peripheral.name {
            let storedPassword = UserDefaults.standard.data(forKey: "scooter_password_\(name)")
            session.start(btName: name, storedPassword: storedPassword)
            sendHandshakeStep()
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        guard let data = characteristic.value else { return }

        if let decrypted = session.decrypt(data) {
            processPacket(decrypted)
        }
    }

    private func processPacket(_ data: Data) {
        // Data format: [3E, board, cmd, index, payload...]
        guard data.count >= 4 else { return }
        let cmd = data[2]
        let index = data[3]
        let payload = data.dropFirst(4)

        switch cmd {
        case 0x5B: // PRE_COMM response
            session.processPreCommResponse(data: payload, index: index)
            if session.phase == .established {
                scooterState.connectionState = .connected
                startPolling()
            } else {
                sendHandshakeStep()
            }
        case 0x5C: // SET_PWD response
            let success = (index == 0x01)
            session.processSetPwdResponse(success: success)
            sendHandshakeStep()
        case 0x5D: // AUTH response
            let success = (index == 0x01)
            session.processAuthResponse(success: success)
            if success {
                // Store password for persistence
                if let name = scooterPeripheral?.name {
                    UserDefaults.standard.set(session.getPassword(), forKey: "scooter_password_\(name)")
                }
                scooterState.connectionState = .connected
                startPolling()
            }
        case 0x04: // READ response
            handleReadResponse(index: index, payload: payload)
        default:
            break
        }
    }

    private func handleReadResponse(index: UInt8, payload: Data) {
        switch index {
        case CommandRegistry.regSpeed:
            if payload.count >= 2 {
                let speedRaw = UInt16(payload[0]) | UInt16(payload[1]) << 8
                telemetry.speed = Double(speedRaw) / 10.0
            }
        case CommandRegistry.regBatteryPercentage:
            if payload.count >= 2 {
                telemetry.batteryPercentage = Int(payload[0])
            }
        case CommandRegistry.regCurrent:
            if payload.count >= 2 {
                let currentRaw = Int16(bitPattern: UInt16(payload[0]) | UInt16(payload[1]) << 8)
                telemetry.current = Double(currentRaw) / 100.0
            }
        case CommandRegistry.regOdometer:
            if payload.count >= 4 {
                let odoRaw = UInt32(payload[0]) | UInt32(payload[1]) << 8 | UInt32(payload[2]) << 16 | UInt32(payload[3]) << 24
                telemetry.totalMileage = Double(odoRaw) / 1000.0
            }
        case CommandRegistry.regMcuTemp:
            if payload.count >= 2 {
                telemetry.controllerTemp = Double(Int16(bitPattern: UInt16(payload[0]) | UInt16(payload[1]) << 8)) / 10.0
            }
        case CommandRegistry.regBmsTemp:
            if payload.count >= 2 {
                telemetry.batteryTemp = Double(Int16(bitPattern: UInt16(payload[0]) | UInt16(payload[1]) << 8)) / 10.0
            }
        case CommandRegistry.regBmsVoltage:
            if payload.count >= 2 {
                telemetry.voltage = Double(UInt16(payload[0]) | UInt16(payload[1]) << 8) / 100.0
            }
        case CommandRegistry.regMcuVoltage:
            if payload.count >= 2 {
                telemetry.mcuVoltage = Double(UInt16(payload[0]) | UInt16(payload[1]) << 8) / 100.0
            }
        case 0x7D:
            if payload.count >= 2 {
                let flags = UInt16(payload[0]) | UInt16(payload[1]) << 8
                telemetry.cruiseControlEnabled = (flags & (1 << 3)) != 0
                telemetry.autoLockEnabled = (flags & (1 << 2)) != 0
                telemetry.tailLightAlwaysOn = (flags & (1 << 10)) != 0
            }
        case 0x7C:
            if payload.count >= 2 {
                let flags = UInt16(payload[0]) | UInt16(payload[1]) << 8
                telemetry.tractionControlEnabled = (flags & (1 << 13)) != 0
            }
        case 0x82:
            if payload.count >= 1 {
                telemetry.kersLevel = Int(payload[0])
            }
        default:
            break
        }
    }

    // MARK: - Communication

    private func sendHandshakeStep() {
        if let packet = session.getHandshakePacket() {
            sendCommand(data: packet)
        }
    }

    private func startPolling() {
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            self.pollTelemetry()
        }
    }

    private func pollTelemetry() {
        sendCommand(data: CommandRegistry.readRequest(board: CommandRegistry.boardDIS, index: CommandRegistry.regSpeed, length: 2))
        sendCommand(data: CommandRegistry.readRequest(board: CommandRegistry.boardDIS, index: CommandRegistry.regBatteryPercentage, length: 2))
        sendCommand(data: CommandRegistry.readRequest(board: CommandRegistry.boardDIS, index: CommandRegistry.regCurrent, length: 2))
        sendCommand(data: CommandRegistry.readRequest(board: CommandRegistry.boardDIS, index: CommandRegistry.regOdometer, length: 4))

        sendCommand(data: CommandRegistry.readRequest(board: CommandRegistry.boardMCU, index: CommandRegistry.regMcuTemp, length: 2))
        sendCommand(data: CommandRegistry.readRequest(board: CommandRegistry.boardMCU, index: CommandRegistry.regMcuVoltage, length: 2))
        sendCommand(data: CommandRegistry.readRequest(board: CommandRegistry.boardBMS, index: CommandRegistry.regBmsTemp, length: 2))
        sendCommand(data: CommandRegistry.readRequest(board: CommandRegistry.boardBMS, index: CommandRegistry.regBmsVoltage, length: 2))

        // Feature flags
        sendCommand(data: CommandRegistry.readRequest(board: CommandRegistry.boardDIS, index: 0x7D, length: 2))
        sendCommand(data: CommandRegistry.readRequest(board: CommandRegistry.boardDIS, index: 0x7C, length: 2))
        sendCommand(data: CommandRegistry.readRequest(board: CommandRegistry.boardDIS, index: 0x82, length: 1))
    }

    func setSpeedLimit(kmh: Int) {
        let value = UInt16(kmh * 10)
        let payload = Data([UInt8(value & 0xFF), UInt8((value >> 8) & 0xFF)])
        sendCommand(data: CommandRegistry.writeRequest(board: CommandRegistry.boardDIS, index: CommandRegistry.regSpeedLimit, payload: payload))
    }

    func changeRegion(sn: String) {
        guard sn.count == 14 else { return }
        let payload = sn.data(using: .ascii)!
        sendCommand(data: CommandRegistry.writeRequest(board: CommandRegistry.boardDIS, index: 0x10, payload: payload))
    }

    func setCruiseControl(enabled: Bool) {
        // rFunBool (0x7D), Bit 1 is push assist, Cruise control is often 0x7E or similar
        // Based on research, let's use common bit indexes
        sendCommand(data: CommandRegistry.writeBitRequest(board: CommandRegistry.boardDIS, index: 0x7D, bit: 3, value: enabled))
    }

    func setTailLight(enabled: Bool) {
        sendCommand(data: CommandRegistry.writeBitRequest(board: CommandRegistry.boardDIS, index: 0x7D, bit: 10, value: enabled))
    }

    func setTCS(enabled: Bool) {
        sendCommand(data: CommandRegistry.writeBitRequest(board: CommandRegistry.boardDIS, index: 0x7C, bit: 13, value: enabled))
    }

    func setKERS(level: Int) {
        // level: 0=weak, 1=medium, 2=strong
        let payload = Data([UInt8(level)])
        sendCommand(data: CommandRegistry.writeRequest(board: CommandRegistry.boardDIS, index: 0x82, payload: payload))
    }

    func setAutoLock(enabled: Bool) {
        sendCommand(data: CommandRegistry.writeBitRequest(board: CommandRegistry.boardDIS, index: 0x7D, bit: 2, value: enabled))
    }

    func lock() {
        // Use writeBit for Auto Guard or similar if direct lock command is not known
        // Or common unlock command
        sendCommand(data: CommandRegistry.writeBitRequest(board: CommandRegistry.boardDIS, index: 0x7D, bit: 4, value: true))
    }

    func unlock() {
        sendCommand(data: CommandRegistry.writeBitRequest(board: CommandRegistry.boardDIS, index: 0x7D, bit: 4, value: false))
    }

    func flashFirmware(data: Data, targetBoard: UInt8) {
        // 1. Begin
        let beginPacket = iap.createBeginPacket(targetBoard: targetBoard, firmwareSize: UInt32(data.count))
        sendCommand(data: beginPacket)

        // 2. Write Chunks
        let packets = iap.createDataPackets(targetBoard: targetBoard, firmwareData: data)
        for packet in packets {
            sendCommand(data: packet)
            // Note: In a real app, we'd wait for ACKs here
        }

        // 3. CRC
        let crc = iap.calculateCRC(data: data)
        let crcPacket = iap.createCRCRequestPacket(targetBoard: targetBoard, expectedCRC: crc)
        sendCommand(data: crcPacket)

        // 4. Reset
        let resetPacket = iap.createResetPacket(targetBoard: targetBoard)
        sendCommand(data: resetPacket)
    }

    func powerOff() {
        // Gen3 vehicle action: Target BLE (0x04), Cmd WRITE_NR (0x03), Index Close ACC (0x46)
        // Needs $ident token (16 bytes). Usually fetched from cloud, but we can use a placeholder or stored value.
        let ident = UserDefaults.standard.data(forKey: "scooter_ident") ?? Data(repeating: 0, count: 16)
        var packet = Data([0x3E, 0x04, 0x03, 0x46])
        packet.append(ident)
        sendCommand(data: packet)
    }

    func sendCommand(data: Data) {
        guard let peripheral = scooterPeripheral, let characteristic = writeCharacteristic else { return }

        if let encrypted = session.encrypt(data) {
            let frame = assembleFrame(payload: encrypted)
            peripheral.writeValue(frame, for: characteristic, type: .withResponse)
        }
    }

    private func assembleFrame(payload: Data) -> Data {
        var frame = Data([0x5A, 0xA5])
        frame.append(UInt8(payload.count))
        frame.append(payload)
        return frame
    }
}
