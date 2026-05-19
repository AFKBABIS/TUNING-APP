import Foundation
import CoreBluetooth

class BLEService: NSObject, ObservableObject, CBCentralManagerDelegate, CBPeripheralDelegate {
    private var centralManager: CBCentralManager!
    private var scooterPeripheral: CBPeripheral?
    private var writeCharacteristic: CBCharacteristic?

    private let serviceUUID = CBUUID(string: "6e400001-b5a3-f393-e0a9-e50e24dcca9e")
    private let writeUUID = CBUUID(string: "6e400002-b5a3-f393-e0a9-e50e24dcca9e")
    private let notifyUUID = CBUUID(string: "6e400003-b5a3-f393-e0a9-e50e24dcca9e")

    @Published var session = NinebotSession()
    @Published var scooterState = ScooterState()
    @Published var telemetry = TelemetryData()

    // Flashing state
    @Published var flashProgress: Float = 0.0
    @Published var isFlashing: Bool = false
    private let iapService = IAPService()
    private var pendingPackets: [Data] = []

    // Diagnostic state
    private var diagnosticBoard: UInt8 = 0x01
    private var diagnosticBlock: UInt8 = 0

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
        guard data.count >= 4 else { return }
        let targetOrSource = data[1]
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
                if let name = scooterPeripheral?.name {
                    UserDefaults.standard.set(session.getPassword(), forKey: "scooter_password_\(name)")
                }
                scooterState.connectionState = .connected
                startPolling()
            }
        case 0x04: // READ response
            handleReadResponse(board: targetOrSource, index: index, payload: payload)
        case IAPService.cmdIapAck:
            handleIapAck(index: index)
        default:
            break
        }
    }

    private func handleReadResponse(board: UInt8, index: UInt8, payload: Data) {
        if telemetry.rawRegisters[board] == nil {
            telemetry.rawRegisters[board] = [:]
        }
        telemetry.rawRegisters[board]?[index] = payload

        switch board {
        case CommandRegistry.boardDIS: handleDisRead(index: index, payload: payload)
        case CommandRegistry.boardMCU: handleMcuRead(index: index, payload: payload)
        case CommandRegistry.boardBMS: handleBmsRead(index: index, payload: payload)
        default: break
        }
    }

    private func handleDisRead(index: UInt8, payload: Data) {
        switch index {
        case CommandRegistry.regSpeed:
            if payload.count >= 2 {
                let speedRaw = UInt16(payload[0]) | UInt16(payload[1]) << 8
                telemetry.speed = Double(speedRaw) / 10.0
            }
        case CommandRegistry.regBatteryPercentage:
            if payload.count >= 1 {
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
        case CommandRegistry.regFeatures:
            if payload.count >= 2 {
                let features = UInt16(payload[0]) | UInt16(payload[1]) << 8
                scooterState.cruiseControlEnabled = (features & (1 << 3)) != 0
            }
        case CommandRegistry.regTCS:
            if payload.count >= 2 {
                let tcs = UInt16(payload[0]) | UInt16(payload[1]) << 8
                scooterState.tcsEnabled = (tcs & (1 << 13)) != 0
            }
        default:
            break
        }
    }

    private func handleMcuRead(index: UInt8, payload: Data) {
        switch index {
        case CommandRegistry.regMcuTemp:
            if payload.count >= 2 {
                telemetry.controllerTemp = Double(Int16(bitPattern: UInt16(payload[0]) | UInt16(payload[1]) << 8)) / 10.0
            }
        default:
            break
        }
    }

    private func handleBmsRead(index: UInt8, payload: Data) {
        switch index {
        case CommandRegistry.regBmsTemp:
            if payload.count >= 2 {
                telemetry.batteryTemp = Double(Int16(bitPattern: UInt16(payload[0]) | UInt16(payload[1]) << 8)) / 10.0
            }
        case CommandRegistry.regBmsVoltage:
            if payload.count >= 2 {
                telemetry.voltage = Double(UInt16(payload[0]) | UInt16(payload[1]) << 8) / 100.0
            }
        default:
            if index >= 0x40 && index <= 0x4F && payload.count >= 2 {
                let cellIdx = Int(index - 0x40)
                let cellVolt = Double(UInt16(payload[0]) | UInt16(payload[1]) << 8) / 1000.0

                // Ensure array is large enough
                while telemetry.cellVoltages.count <= cellIdx {
                    telemetry.cellVoltages.append(0.0)
                }
                telemetry.cellVoltages[cellIdx] = cellVolt
            }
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

        Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { _ in
            self.pollDiagnosticData()
        }
    }

    private func pollTelemetry() {
        sendCommand(data: CommandRegistry.readRequest(board: CommandRegistry.boardDIS, index: CommandRegistry.regSpeed, length: 2))
        sendCommand(data: CommandRegistry.readRequest(board: CommandRegistry.boardDIS, index: CommandRegistry.regBatteryPercentage, length: 1))
        sendCommand(data: CommandRegistry.readRequest(board: CommandRegistry.boardDIS, index: CommandRegistry.regCurrent, length: 2))
        sendCommand(data: CommandRegistry.readRequest(board: CommandRegistry.boardDIS, index: CommandRegistry.regOdometer, length: 4))

        sendCommand(data: CommandRegistry.readRequest(board: CommandRegistry.boardMCU, index: CommandRegistry.regMcuTemp, length: 2))
        sendCommand(data: CommandRegistry.readRequest(board: CommandRegistry.boardBMS, index: CommandRegistry.regBmsTemp, length: 2))
        sendCommand(data: CommandRegistry.readRequest(board: CommandRegistry.boardBMS, index: CommandRegistry.regBmsVoltage, length: 2))
    }

    private func pollDiagnosticData() {
        let blockSize: UInt8 = 0x10
        let start = diagnosticBlock * blockSize

        for i in 0..<blockSize {
            let reg = start + i
            sendCommand(data: CommandRegistry.readRequest(board: diagnosticBoard, index: reg, length: 2))
        }

        diagnosticBlock += 1
        if diagnosticBlock >= 10 {
            diagnosticBlock = 0
            // Cycle through boards: DIS -> MCU -> BLE -> BMS
            switch diagnosticBoard {
            case 0x01: diagnosticBoard = 0x02
            case 0x02: diagnosticBoard = 0x04
            case 0x04: diagnosticBoard = 0x05
            default: diagnosticBoard = 0x01
            }
        }
    }

    func flashFirmware(data: Data, targetBoard: UInt8) {
        guard !isFlashing else { return }
        isFlashing = true
        flashProgress = 0.0

        let beginPacket = iapService.createBeginPacket(targetBoard: targetBoard, firmwareSize: UInt32(data.count))
        pendingPackets = iapService.createDataPackets(targetBoard: targetBoard, firmwareData: data)

        sendCommand(data: beginPacket)
    }

    private func handleIapAck(index: UInt8) {
        guard isFlashing else { return }

        if pendingPackets.isEmpty {
            isFlashing = false
            flashProgress = 1.0
            return
        }

        let nextPacket = pendingPackets.removeFirst()
        let total = Float(pendingPackets.count + 1)
        flashProgress = 1.0 - (Float(pendingPackets.count) / total)

        sendCommand(data: nextPacket)
    }

    func setSpeedLimit(kmh: Int) {
        let value = UInt16(kmh * 10)
        let payload = Data([UInt8(value & 0xFF), UInt8((value >> 8) & 0xFF)])
        sendCommand(data: CommandRegistry.writeRequest(board: CommandRegistry.boardDIS, index: CommandRegistry.regSpeedLimit, payload: payload))
    }

    func changeRegion(sn: String) {
        guard sn.count == 14 else { return }
        let payload = sn.data(using: .ascii)!
        sendCommand(data: CommandRegistry.writeRequest(board: CommandRegistry.boardDIS, index: CommandRegistry.regSerialNumber, payload: payload))
    }

    func setCruiseControl(enabled: Bool) {
        sendCommand(data: CommandRegistry.writeBitRequest(board: CommandRegistry.boardDIS, index: CommandRegistry.regFeatures, bit: 3, value: enabled))
    }

    func setTailLight(enabled: Bool) {
        sendCommand(data: CommandRegistry.writeBitRequest(board: CommandRegistry.boardDIS, index: CommandRegistry.regFeatures, bit: 10, value: enabled))
    }

    func setTCS(enabled: Bool) {
        sendCommand(data: CommandRegistry.writeBitRequest(board: CommandRegistry.boardDIS, index: CommandRegistry.regTCS, bit: 13, value: enabled))
    }

    func setKERS(level: Int) {
        let payload = Data([UInt8(level)])
        sendCommand(data: CommandRegistry.writeRequest(board: CommandRegistry.boardDIS, index: CommandRegistry.regKersLevel, payload: payload))
    }

    func setFieldWeakening(startSpeed: Int, initialCurrent: Int, variableCurrent: Int) {
        // Start Speed (1 byte)
        sendCommand(data: CommandRegistry.writeRequest(board: CommandRegistry.boardMCU, index: CommandRegistry.regFwStartSpeed, payload: Data([UInt8(startSpeed)])))

        // Initial Current (2 bytes LE)
        let initPayload = Data([UInt8(initialCurrent & 0xFF), UInt8((initialCurrent >> 8) & 0xFF)])
        sendCommand(data: CommandRegistry.writeRequest(board: CommandRegistry.boardMCU, index: CommandRegistry.regFwInitialCurrent, payload: initPayload))

        // Variable Current (2 bytes LE)
        let varPayload = Data([UInt8(variableCurrent & 0xFF), UInt8((variableCurrent >> 8) & 0xFF)])
        sendCommand(data: CommandRegistry.writeRequest(board: CommandRegistry.boardMCU, index: CommandRegistry.regFwVariableCurrent, payload: varPayload))
    }

    func writeHexData(board: UInt8, index: UInt8, hexString: String) {
        let cleanHex = hexString.replacingOccurrences(of: " ", with: "")
        guard cleanHex.count % 2 == 0 else { return }

        var data = Data()
        for i in stride(from: 0, to: cleanHex.count, by: 2) {
            let start = cleanHex.index(cleanHex.startIndex, offsetBy: i)
            let end = cleanHex.index(start, offsetBy: 2)
            if let byte = UInt8(cleanHex[start..<end], radix: 16) {
                data.append(byte)
            }
        }
        sendCommand(data: CommandRegistry.writeRequest(board: board, index: index, payload: data))
    }

    func setAutoLock(enabled: Bool) {
        sendCommand(data: CommandRegistry.writeBitRequest(board: CommandRegistry.boardDIS, index: CommandRegistry.regFeatures, bit: 2, value: enabled))
    }

    func lock() {
        sendCommand(data: CommandRegistry.writeBitRequest(board: CommandRegistry.boardDIS, index: CommandRegistry.regFeatures, bit: 4, value: true))
    }

    func unlock() {
        sendCommand(data: CommandRegistry.writeBitRequest(board: CommandRegistry.boardDIS, index: CommandRegistry.regFeatures, bit: 4, value: false))
    }

    func powerOff() {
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
