import Foundation

struct Dhikr: Identifiable, Equatable, Sendable {
    let id: String
    let nameSomali: String
    let arabic: String
    let meaningSomali: String
    /// The English reading and meaning, which Android shows in every language.
    let english: String
    let meaningEnglish: String
    let goal: Int
    let colorRGB: UInt32

    var name: String { tr(data: nameSomali) }
    var meaning: String { tr(data: meaningSomali) }
}

/// The 33×3 chain from the Android app (feature/tasbeeh/DhikrCatalog.kt).
enum Dhikrs {
    static let all: [Dhikr] = [
        Dhikr(id: "subxaanallaah", nameSomali: "Subxaanallaah", arabic: "سُبْحَانَ ٱللَّهِ",
              meaningSomali: "Alle ayaa ka hufan wax kasta oo nusqaan ah",
              english: "SubhanAllah", meaningEnglish: "Glory be to Allah", goal: 33, colorRGB: 0x4CAF7A),
        Dhikr(id: "alxamdulillaah", nameSomali: "Alxamdulillaah", arabic: "ٱلْحَمْدُ لِلَّهِ",
              meaningSomali: "Mahad oo dhan Alle ayaa iska leh",
              english: "Alhamdulillah", meaningEnglish: "All praise is due to Allah", goal: 33, colorRGB: 0xD9546A),
        Dhikr(id: "allaahu_akbar", nameSomali: "Allaahu Akbar", arabic: "ٱللَّهُ أَكْبَرُ",
              meaningSomali: "Alle ayaa ugu weyn",
              english: "Allahu Akbar", meaningEnglish: "Allah is the Greatest", goal: 33, colorRGB: 0xE0A526),
    ]
}

struct TapOutcome: Equatable {
    let jarFilled: Bool
    let completed: Bool
}

/// Pure counting rules (Android: TasbeehRepository and CounterLogic).
struct TasbeehState: Equatable {
    static let minimumTapIntervalMs: Int64 = 120

    var index: Int
    var counts: [Int]
    var totalCompleted: Int

    static let empty = TasbeehState(index: 0, counts: Dhikrs.all.map { _ in 0 }, totalCompleted: 0)

    var total: Int { counts.reduce(0, +) }
    var totalGoal: Int { Dhikrs.all.reduce(0) { $0 + $1.goal } }
    var isComplete: Bool { counts.indices.allSatisfy(isFull) }

    func isFull(_ i: Int) -> Bool { counts[i] >= Dhikrs.all[i].goal }

    /// The next jar that is not full after `from`, wrapping around.
    func nextOpen(after from: Int) -> Int? {
        (1...counts.count).map { (from + $0) % counts.count }.first { !isFull($0) }
    }

    /// One count. Reaching the goal moves to the next open jar; nil when the chain is already complete.
    mutating func tap() -> TapOutcome? {
        let i: Int
        if !isFull(index) {
            i = index
        } else if let open = nextOpen(after: index) {
            i = open
        } else {
            return nil
        }
        counts[i] += 1
        let filled = isFull(i)
        let next = filled ? nextOpen(after: i) : nil
        let completed = filled && next == nil
        if completed { totalCompleted += 1 }
        index = next ?? i
        return TapOutcome(jarFilled: filled, completed: completed)
    }

    /// "Xiga ›": move to the next open jar without changing counts.
    mutating func skipToNext() -> Bool {
        guard let next = nextOpen(after: index), next != index else { return false }
        index = next
        return true
    }

    /// "Dib u bilow": clears the jars; the completion total is kept.
    mutating func reset() {
        counts = counts.map { _ in 0 }
        index = 0
    }

    /// A tap closer than 120 ms to the last accepted one is ignored. Whole milliseconds,
    /// as on Android, so 120 ms is never lost to floating-point rounding.
    static func acceptTap(nowMs: Int64, lastAcceptedMs: Int64?) -> Bool {
        guard let lastAcceptedMs else { return true }
        return nowMs - lastAcceptedMs >= minimumTapIntervalMs
    }

    static func milliseconds(_ date: Date) -> Int64 {
        Int64((date.timeIntervalSince1970 * 1000).rounded())
    }
}
