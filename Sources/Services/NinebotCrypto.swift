import Foundation
import CommonCrypto

class NinebotCrypto {
    private let fwData = Data([0x97, 0xCF, 0xB8, 0x02, 0x84, 0x41, 0x43, 0xDE, 0x56, 0x00, 0x2B, 0x3B, 0x34, 0x78, 0x0A, 0x5D])

    private var aesKey: Data = Data()
    private var authParam: Data = Data()
    private var counter: UInt32 = 0

    func setKey(key1: Data, key2: Data?) {
        self.aesKey = deriveKey(key1: key1, key2: key2)
    }

    func setAuthParam(_ auth: Data) {
        self.authParam = auth
    }

    func resetCounter() {
        self.counter = 0
    }

    func incrementCounter() -> UInt32 {
        counter += 1
        return counter
    }

    private func deriveKey(key1: Data, key2: Data?) -> Data {
        var k1 = key1
        if k1.count < 16 {
            k1.append(Data(repeating: 0, count: 16 - k1.count))
        } else {
            k1 = k1.prefix(16)
        }

        var k2 = key2 ?? Data(repeating: 0, count: 16)
        if k2.count < 16 {
            k2.append(Data(repeating: 0, count: 16 - k2.count))
        } else {
            k2 = k2.prefix(16)
        }

        let combined = k1 + k2
        var hash = [UInt8](repeating: 0, count: Int(CC_SHA1_DIGEST_LENGTH))
        combined.withUnsafeBytes {
            _ = CC_SHA1($0.baseAddress, CC_LONG(combined.count), &hash)
        }

        return Data(hash.prefix(16))
    }

    private func aesEcbEncrypt(block: Data) -> Data {
        var result = Data(count: 16)
        var numBytesEncrypted: Int = 0

        let status = result.withUnsafeMutableBytes { resultBytes in
            aesKey.withUnsafeBytes { keyBytes in
                block.withUnsafeBytes { blockBytes in
                    CCCrypt(CCOperation(kCCEncrypt),
                            CCAlgorithm(kCCAlgorithmAES),
                            CCOptions(kCCOptionECBMode),
                            keyBytes.baseAddress, kCCKeySizeAES128,
                            nil,
                            blockBytes.baseAddress, block.count,
                            resultBytes.baseAddress, result.count,
                            &numBytesEncrypted)
                }
            }
        }

        return status == kCCSuccess ? result : Data()
    }

    func encrypt(plaintext: Data) -> Data? {
        if counter == 0 {
            return encryptNonSN(plaintext: plaintext)
        } else {
            return encryptSN(plaintext: plaintext)
        }
    }

    func decrypt(ciphertext: Data) -> Data? {
        guard ciphertext.count >= 6 else { return nil }

        let header = ciphertext.prefix(3)
        let tail = ciphertext.suffix(6)
        let payload = ciphertext.dropFirst(3).dropLast(6)

        let wireCounter = UInt32(tail[tail.index(tail.startIndex, offsetBy: 4)]) << 8 | UInt32(tail[tail.index(tail.startIndex, offsetBy: 5)])

        if wireCounter == 0 {
            return decryptNonSN(ciphertext: ciphertext)
        } else {
            return decryptSN(ciphertext: ciphertext, wireCounter: wireCounter)
        }
    }

    private func decryptNonSN(ciphertext: Data) -> Data? {
        let payload = ciphertext.dropFirst(3).dropLast(6)

        let keystream = aesEcbEncrypt(block: Data(repeating: 0, count: 16))
        var pt = Data()

        for i in 0..<payload.count {
            pt.append(payload[payload.index(payload.startIndex, offsetBy: i)] ^ keystream[i % 16])
        }

        return pt
    }

    private func decryptSN(ciphertext: Data, wireCounter: UInt32) -> Data? {
        let payload = ciphertext.dropFirst(3).dropLast(6)
        let nonce = buildNonce(counter: wireCounter, auth: authParam)

        var pt = Data()
        let numBlocks = (payload.count + 15) / 16
        for i in 1...max(1, numBlocks) {
            var ai = Data([0x01])
            ai.append(nonce)
            ai.append(Data([0x00, UInt8(i & 0xFF)]))
            let ks = aesEcbEncrypt(block: ai)

            let start = (i - 1) * 16
            let end = min(i * 16, payload.count)
            if start < end {
                let chunk = payload.subdata(in: (payload.startIndex + start)..<(payload.startIndex + end))
                for j in 0..<chunk.count {
                    pt.append(chunk[chunk.startIndex + j] ^ ks[j])
                }
            }
        }

        return pt
    }

    private func encryptNonSN(plaintext: Data) -> Data {
        let header = plaintext.prefix(3)
        let payload = plaintext.dropFirst(3)

        var checksum: UInt16 = 0
        for byte in payload {
            checksum = checksum &+ UInt16(byte)
        }
        checksum = ~checksum

        let keystream = aesEcbEncrypt(block: Data(repeating: 0, count: 16))
        var ciphertext = Data(header)

        for i in 0..<payload.count {
            ciphertext.append(payload[payload.index(payload.startIndex, offsetBy: i)] ^ keystream[i % 16])
        }

        ciphertext.append(0x00)
        ciphertext.append(0x00)
        ciphertext.append(UInt8(checksum & 0xFF))
        ciphertext.append(UInt8((checksum >> 8) & 0xFF))
        ciphertext.append(0x00)
        ciphertext.append(0x00)

        return ciphertext
    }

    private func encryptSN(plaintext: Data) -> Data {
        let currentCounter = incrementCounter()
        let nonce = buildNonce(counter: currentCounter, auth: authParam)
        let header = plaintext.prefix(3)
        let payload = plaintext.dropFirst(3)

        // CBC-MAC
        let payloadLen = UInt8(payload.count)
        var b0 = Data([0x59])
        b0.append(nonce)
        b0.append(Data([0x00, payloadLen]))

        var x = aesEcbEncrypt(block: b0)

        var aad = Data(header)
        aad.append(Data(repeating: 0, count: 13))

        x = aesEcbEncrypt(block: xor(x, aad))

        for i in stride(from: 0, to: payload.count, by: 16) {
            let end = min(i + 16, payload.count)
            var chunk = payload.subdata(in: (payload.startIndex + i)..<(payload.startIndex + end))
            if chunk.count < 16 {
                chunk.append(Data(repeating: 0, count: 16 - chunk.count))
            }
            x = aesEcbEncrypt(block: xor(x, chunk))
        }
        let rawTag = x.prefix(4)

        // CTR
        var ct = Data()
        let numBlocks = (payload.count + 15) / 16
        for i in 1...max(1, numBlocks) {
            var ai = Data([0x01])
            ai.append(nonce)
            ai.append(Data([0x00, UInt8(i & 0xFF)]))
            let ks = aesEcbEncrypt(block: ai)

            let start = (i - 1) * 16
            let end = min(i * 16, payload.count)
            if start < end {
                let chunk = payload.subdata(in: (payload.startIndex + start)..<(payload.startIndex + end))
                for j in 0..<chunk.count {
                    ct.append(chunk[chunk.startIndex + j] ^ ks[j])
                }
            }
        }

        // Encrypt Tag
        var a0 = Data([0x01])
        a0.append(nonce)
        a0.append(Data([0x00, 0x00]))
        let a0ks = aesEcbEncrypt(block: a0)
        let encTag = xor(rawTag, a0ks.prefix(4))

        var result = Data(header)
        result.append(ct)
        result.append(encTag)
        result.append(UInt8((currentCounter >> 8) & 0xFF))
        result.append(UInt8(currentCounter & 0xFF))

        return result
    }

    private func buildNonce(counter: UInt32, auth: Data) -> Data {
        var nonce = Data()
        nonce.append(UInt8((counter >> 24) & 0xFF))
        nonce.append(UInt8((counter >> 16) & 0xFF))
        nonce.append(UInt8((counter >> 8) & 0xFF))
        nonce.append(UInt8(counter & 0xFF))
        nonce.append(auth.prefix(8))
        nonce.append(0x00)
        return nonce
    }

    private func xor(_ d1: Data, _ d2: Data) -> Data {
        var result = Data()
        for i in 0..<min(d1.count, d2.count) {
            result.append(d1[d1.startIndex + i] ^ d2[d2.startIndex + i])
        }
        return result
    }
}
