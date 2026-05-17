import Foundation

extension Data {
    init?(hexString: String) {
        let cleaned = hexString.replacingOccurrences(of: " ", with: "")
        guard cleaned.count % 2 == 0 else { return nil }

        let len = cleaned.count / 2
        var data = Data(capacity: len)
        var i = cleaned.startIndex
        for _ in 0..<len {
            let j = cleaned.index(i, offsetBy: 2)
            if let byte = UInt8(cleaned[i..<j], radix: 16) {
                data.append(byte)
            } else {
                return nil
            }
            i = j
        }
        self = data
    }

    func hexEncodedString() -> String {
        return map { String(format: "%02hhx", $0) }.joined()
    }
}
