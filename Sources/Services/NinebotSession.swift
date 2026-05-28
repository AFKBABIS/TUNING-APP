import Foundation
import CryptoKit

class NinebotSession: ObservableObject {
    private let crypto = NinebotCrypto()
    private var btName: String = ""
    private var authParam: Data = Data()
    private var password: Data = Data()
    private var serialNumber: String = ""

    enum SessionPhase {
        case preComm
        case setPwd
        case auth
        case established
    }

    @Published var phase: SessionPhase = .preComm
    var isPaired: Bool = false

    func start(btName: String, storedPassword: Data?) {
        self.btName = btName
        crypto.resetCounter()
        crypto.setKey(key1: btName.data(using: .utf8)!, key2: nil)
        self.phase = .preComm
        if let pwd = storedPassword {
            self.password = pwd
            self.isPaired = true
        } else {
            self.isPaired = false
        }
    }

    func processPreCommResponse(data: Data, index: UInt8) {
        // Data format: auth_param[16] + serial_number[14]
        guard data.count >= 30 else { return }
        self.authParam = data.prefix(16)
        self.serialNumber = String(data: data.subdata(in: 16..<30), encoding: .ascii) ?? ""

        crypto.setAuthParam(self.authParam)

        // index != 0 means device has a stored password
        if index != 0 && isPaired {
            crypto.setKey(key1: self.password, key2: self.authParam)
            self.phase = .established // Skip SET_PWD and go to COMM or AUTH
        } else {
            crypto.setKey(key1: btName.data(using: .utf8)!, key2: self.authParam)
            self.password = generatePassword(authParam: self.authParam)
            self.phase = .setPwd
        }
    }

    func processSetPwdResponse(success: Bool) {
        if success {
            crypto.setKey(key1: self.password, key2: self.authParam)
            self.phase = .auth
        }
    }

    func processAuthResponse(success: Bool) {
        if success {
            self.phase = .established
        }
    }

    private func generatePassword(authParam: Data) -> Data {
        var seedValue: Int32 = 0
        for (i, b) in authParam.enumerated() {
            let signedByte = Int32(Int8(bitPattern: b))
            let shift = (i % 8) * 8
            // Swift shift behaves correctly, but Java masks shift amount with 31
            let val = signedByte << (shift & 31)
            seedValue += val
        }

        let timeMs = Int64(Date().timeIntervalSince1970 * 1000)
        let seed = timeMs + Int64(seedValue)

        let rng = JavaRandom(seed: seed)
        let randomBytes = rng.nextBytes(16)

        let hash = SHA256.hash(data: randomBytes)
        return Data(hash.prefix(16))
    }

    func encrypt(_ data: Data) -> Data? {
        return crypto.encrypt(plaintext: data)
    }

    func decrypt(_ data: Data) -> Data? {
        return crypto.decrypt(ciphertext: data)
    }

    func getHandshakePacket() -> Data? {
        switch phase {
        case .preComm:
            return Data([0x3E, 0x04, 0x5B, 0x00, 0x00])
        case .setPwd:
            var data = Data([0x3E, 0x04, 0x5C, 0x00, 0x10])
            data.append(password)
            return data
        case .auth:
            var data = Data([0x3E, 0x04, 0x5D, 0x00, 0x0E])
            data.append(serialNumber.data(using: .ascii)!)
            return data
        case .established:
            // If we skipped to established, we might still need to send AUTH once
            // But usually COMM is enough. Protocol says AUTH with counter 2.
            return nil
        }
    }

    func getPassword() -> Data {
        return password
    }

    func getAuthParam() -> Data {
        return authParam
    }
}
