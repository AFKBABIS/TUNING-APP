import Foundation

class JavaRandom {
    private var seed: Int64
    private let multiplier: Int64 = 0x5DEECE66D
    private let addend: Int64 = 0xB
    private let mask: Int64 = (1 << 48) - 1

    init(seed: Int64) {
        self.seed = (seed ^ multiplier) & mask
    }

    private func next(_ bits: Int) -> Int32 {
        seed = (seed &* multiplier &+ addend) & mask
        return Int32(truncatingIfNeeded: seed >> (48 - bits))
    }

    func nextBytes(_ count: Int) -> Data {
        var bytes = Data(count: count)
        for i in 0..<count {
            if i % 4 == 0 {
                let rnd = next(32)
                for j in 0..<min(4, count - i) {
                    bytes[i + j] = UInt8((rnd >> (8 * j)) & 0xFF)
                }
            }
        }
        return bytes
    }
}
