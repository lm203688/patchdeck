import Foundation

// MARK: - Cards

enum CardKind: String, Codable {
    case trace, brace, tactic, power
}

struct Card: Identifiable, Hashable {
    let id: String
    let name: String
    let cost: Int
    let kind: CardKind
    let text: String
    let damage: Int
    let block: Int
    let draw: Int
    let focus: Int
    let weaken: Int
    let heal: Int
    let scaling: Bool

    var glyph: String {
        switch kind {
        case .trace: return "→"
        case .brace: return "▤"
        case .tactic: return "◇"
        case .power: return "✦"
        }
    }
}

enum Deck {
    static let starter: [String] = [
        "trace", "trace", "trace", "trace",
        "guard", "guard",
        "scan", "patch"
    ]

    static let rewardPool: [String] = [
        "deep_trace", "wide_guard", "split", "recursion",
        "refactor", "fsck", "cache", "rollback",
        "grep", "checksum", "rebase", "hotfix"
    ]

    static let all: [String: Card] = {
        func make(_ id: String, _ name: String, _ cost: Int, _ kind: CardKind, _ text: String,
                  damage: Int = 0, block: Int = 0, draw: Int = 0, focus: Int = 0,
                  weaken: Int = 0, heal: Int = 0, scaling: Bool = false) -> (String, Card) {
            (id, Card(id: id, name: name, cost: cost, kind: kind, text: text,
                      damage: damage, block: block, draw: draw, focus: focus,
                      weaken: weaken, heal: heal, scaling: scaling))
        }
        let list: [(String, Card)] = [
            make("trace", "TRACE", 1, .trace, "Deal 6.", damage: 6),
            make("guard", "GUARD", 1, .brace, "Block 5.", block: 5),
            make("scan", "SCAN", 1, .tactic, "Draw 1.", draw: 1),
            make("patch", "PATCH", 1, .tactic, "Deal 4. Block 3.", damage: 4, block: 3),
            make("deep_trace", "DEEP TRACE", 2, .trace, "Deal 14.", damage: 14),
            make("wide_guard", "WIDE GUARD", 2, .brace, "Block 12.", block: 12),
            make("split", "SPLIT", 1, .tactic, "Draw 2. Deal 2.", damage: 2, draw: 2),
            make("recursion", "RECURSION", 2, .power, "Focus +2 for this run.", focus: 2),
            make("refactor", "REFACTOR", 0, .tactic, "Block 4.", block: 4),
            make("fsck", "FSCK", 2, .trace, "Deal 9. Weaken 3.", damage: 9, weaken: 3),
            make("cache", "CACHE", 1, .brace, "Block 6. Draw 1.", block: 6, draw: 1),
            make("rollback", "ROLLBACK", 2, .brace, "Block 9. Heal 3.", block: 9, heal: 3),
            make("grep", "GREP", 1, .tactic, "Draw 3.", draw: 3),
            make("checksum", "CHECKSUM", 1, .trace, "Deal your Focus + 5.", damage: 5, scaling: true),
            make("rebase", "REBASE", 3, .trace, "Deal 22.", damage: 22),
            make("hotfix", "HOTFIX", 0, .tactic, "Deal 3. Block 3.", damage: 3, block: 3)
        ]
        var map: [String: Card] = [:]
        for (key, value) in list { map[key] = value }
        return map
    }()

    static func card(_ id: String) -> Card {
        all[id] ?? all["trace"]!
    }

    static func deck(_ ids: [String]) -> [Card] {
        ids.map { card($0) }
    }
}

// MARK: - Enemy

enum IntentKind {
    case attack, guard, drain
}

struct EnemyIntent {
    var kind: IntentKind
    var value: Int

    var label: String {
        switch kind {
        case .attack: return "ATTACK \(value)"
        case .brace: return "GUARD \(value)"
        case .drain: return "DRAIN \(value)"
        }
    }
}

enum EnemyKind: String, CaseIterable {
    case nullRef, timer, syntax, depth, leak, kernel

    var name: String {
        switch self {
        case .nullRef: return "NULL REFERENCE"
        case .timer: return "TIMER DRIFT"
        case .syntax: return "SYNTAX FAULT"
        case .depth: return "STACK DEPTH"
        case .leak: return "MEMORY LEAK"
        case .kernel: return "KERNEL PANIC"
        }
    }

    var note: String {
        switch self {
        case .nullRef: return "Empty handle. Strikes softly, strikes often."
        case .timer: return "Clock skew. Drains your patch points."
        case .syntax: return "Broken token. Braces between strikes."
        case .depth: return "Recursive frame. Grows while it lives."
        case .leak: return "Holds memory. Heals on the drain turn."
        case .kernel: return "Whole machine gone. Long fight, heavy intent."
        }
    }

    var hp: Int {
        switch self {
        case .nullRef: return 22
        case .timer: return 30
        case .syntax: return 36
        case .depth: return 44
        case .leak: return 50
        case .kernel: return 84
        }
    }

    var glyph: String {
        switch self {
        case .nullRef: return "Ø"
        case .timer: return "◷"
        case .syntax: return "⌗"
        case .depth: return "≡"
        case .leak: return "◌"
        case .kernel: return "✕"
        }
    }

    var pattern: [EnemyIntent] {
        switch self {
        case .nullRef:
            return [EnemyIntent(kind: .attack, value: 7), EnemyIntent(kind: .attack, value: 7),
                    EnemyIntent(kind: .brace, value: 4), EnemyIntent(kind: .attack, value: 10)]
        case .timer:
            return [EnemyIntent(kind: .attack, value: 8), EnemyIntent(kind: .drain, value: 2),
                    EnemyIntent(kind: .attack, value: 11)]
        case .syntax:
            return [EnemyIntent(kind: .attack, value: 6), EnemyIntent(kind: .brace, value: 6),
                    EnemyIntent(kind: .attack, value: 12)]
        case .depth:
            return [EnemyIntent(kind: .attack, value: 5), EnemyIntent(kind: .attack, value: 9),
                    EnemyIntent(kind: .brace, value: 5), EnemyIntent(kind: .attack, value: 15)]
        case .leak:
            return [EnemyIntent(kind: .drain, value: 4), EnemyIntent(kind: .attack, value: 7),
                    EnemyIntent(kind: .drain, value: 5), EnemyIntent(kind: .attack, value: 12)]
        case .kernel:
            return [EnemyIntent(kind: .attack, value: 9), EnemyIntent(kind: .brace, value: 8),
                    EnemyIntent(kind: .attack, value: 14), EnemyIntent(kind: .drain, value: 6),
                    EnemyIntent(kind: .attack, value: 18)]
        }
    }
}

struct Enemy {
    var kind: EnemyKind
    var hp: Int
    var maxHP: Int
    var stance: Int
    var brace: Int
    var step: Int

    init(kind: EnemyKind) {
        self.kind = kind
        self.hp = kind.hp
        self.maxHP = kind.hp
        self.stance = 0
        self.brace = 0
        self.step = 0
    }

    var alive: Bool { hp > 0 }

    var intent: EnemyIntent {
        var base = kind.pattern[step % kind.pattern.count]
        if kind == .depth {
            base.value += step / 3
        }
        if base.kind == .attack {
            base.value = max(0, base.value - stance)
        }
        return base
    }
}

// MARK: - Ladder

struct RunNode {
    var index: Int
    var enemy: EnemyKind
    var label: String

    var isFinal: Bool { index == Ladder.length - 1 }
}

enum Ladder {
    static let length = 9
    static let order: [EnemyKind] = [.nullRef, .timer, .syntax, .depth, .leak, .timer, .depth, .leak, .kernel]

    static func nodes() -> [RunNode] {
        order.enumerated().map { index, kind in
            let tag: String
            if index == length - 1 { tag = "FINAL RECORD" }
            else if index == length - 2 { tag = "SEALED RECORD" }
            else { tag = "RECORD \(String(format: "%02d", index + 1))" }
            return RunNode(index: index, enemy: kind, label: tag)
        }
    }
}

// MARK: - Random

struct PatchRandom {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed == 0 ? 0x9E3779B97F4A7C15 : seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }

    mutating func int(_ bound: Int) -> Int {
        guard bound > 0 else { return 0 }
        return Int(next() % UInt64(bound))
    }
}

enum PatchSeed {
    static func hash(_ text: String) -> UInt64 {
        var h: UInt64 = 0xcbf29ce484222325
        for byte in text.utf8 {
            h ^= UInt64(byte)
            h = h &* 0x100000001b3
        }
        return h
    }

    static func dayKey(_ date: Date = Date()) -> String {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone.current
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }
}
