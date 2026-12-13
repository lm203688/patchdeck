import Foundation
import SwiftUI

// MARK: - Run

final class PatchGame: ObservableObject {
    enum Phase {
        case fight, reward, cleared, lost
    }

    // surface
    @Published var phase: Phase = .fight
    @Published var playerHP: Int = 70
    @Published var playerMax: Int = 70
    @Published var block: Int = 0
    @Published var focus: Int = 0
    @Published var energy: Int = 3
    @Published var maxEnergy: Int = 3
    @Published var turn: Int = 1

    // cards
    @Published var drawPile: [Card] = []
    @Published var hand: [Card] = []
    @Published var discard: [Card] = []
    @Published var deckIDs: [String] = Deck.starter

    // ladder
    @Published var nodeIndex: Int = 0
    @Published var enemy: Enemy = Enemy(kind: .nullRef)
    @Published var banner: String = ""
    @Published var bannerToken: Int = 0
    @Published var logLine: String = ""

    // reward
    @Published var rewardChoices: [Card] = []
    @Published var rewardsTaken: Int = 0

    // run facts
    @Published var seedKey: String = ""
    @Published var isDaily: Bool = false
    @Published var errorCount: Int = 0
    private var rng: PatchRandom
    private var nodes: [RunNode] = Ladder.nodes()

    var currentNode: RunNode { nodes[min(nodeIndex, nodes.count - 1)] }

    init(daily: Bool = false, seed: String? = nil) {
        isDaily = daily
        let key = seed ?? (daily ? PatchSeed.dayKey() : "run-\(Int(Date().timeIntervalSince1970))")
        seedKey = key
        rng = PatchRandom(seed: PatchSeed.hash(key))
        drawPile = Deck.deck(deckIDs).shuffled()
        enemy = Enemy(kind: nodes[0].enemy)
        drawHand()
    }

    // MARK: Hand

    private func drawHand() {
        for _ in 0..<5 {
            if drawPile.isEmpty {
                drawPile = discard.shuffled()
                discard = []
            }
            if let card = drawPile.popLast() {
                hand.append(card)
            }
        }
    }

    private func draw(_ count: Int) {
        for _ in 0..<count {
            if drawPile.isEmpty {
                drawPile = discard.shuffled()
                discard = []
            }
            if let card = drawPile.popLast() {
                hand.append(card)
            }
        }
    }

    private func reshuffleForTurn() {
        drawPile = discard.shuffled() + drawPile
        discard = []
    }

    // MARK: Playing

    func play(_ card: Card) {
        guard phase == .fight, energy >= card.cost else { return }
        guard let index = hand.firstIndex(of: card) else { return }
        energy -= card.cost
        hand.remove(at: index)
        discard.append(card)

        var dealt = 0
        if card.damage > 0 {
            var amount = card.damage + focus
            if enemy.guard > 0 {
                let absorbed = min(enemy.guard, amount)
                enemy.guard -= absorbed
                amount -= absorbed
            }
            if amount > 0 {
                enemy.hp -= amount
                dealt = amount
            }
        }
        if card.block > 0 { block += card.block }
        if card.focus > 0 { focus += card.focus }
        if card.weaken > 0 { enemy.stance += card.weaken }
        if card.heal > 0 { playerHP = min(playerMax, playerHP + card.heal) }
        if card.draw > 0 { draw(card.draw) }

        logLine = "\(card.name)  " + (dealt > 0 ? "−\(dealt)" : "applied")
        Tap.ok()

        if !enemy.alive {
            finishNode()
        }
    }

    func endTurn() {
        guard phase == .fight else { return }
        let intent = enemy.intent
        switch intent.kind {
        case .attack:
            var incoming = intent.value
            if block > 0 {
                let absorbed = min(block, incoming)
                block -= absorbed
                incoming -= absorbed
            }
            if incoming > 0 {
                playerHP -= incoming
                Tap.missed()
            }
        case .guard:
            enemy.guard += intent.value
        case .drain:
            playerHP -= intent.value
            enemy.hp = min(enemy.maxHP, enemy.hp + intent.value)
            Tap.missed()
        }

        enemy.step += 1
        if playerHP <= 0 {
            playerHP = 0
            phase = .lost
            banner = "RUN LOST"
            bannerToken += 1
            return
        }

        turn += 1
        block = 0
        energy = maxEnergy
        reshuffleForTurn()
        for card in hand { discard.append(card) }
        hand = []
        drawHand()
    }

    // MARK: Node flow

    private func finishNode() {
        block = 0
        playerHP = min(playerMax, playerHP + 5)
        if nodeIndex >= nodes.count - 1 {
            phase = .cleared
            banner = "ARCHIVE CLEAN"
            bannerToken += 1
        } else {
            phase = .reward
            offerRewards()
        }
    }

    private func offerRewards() {
        rewardChoices = []
        var pool = Deck.rewardPool
        for _ in 0..<3 {
            guard !pool.isEmpty else { break }
            let pick = pool.remove(at: rng.int(pool.count))
            rewardChoices.append(Deck.card(pick))
        }
    }

    func chooseReward(_ card: Card?) {
        if let card {
            deckIDs.append(card.id)
            rewardsTaken += 1
        }
        goToNextNode()
    }

    private func goToNextNode() {
        nodeIndex += 1
        guard nodeIndex < nodes.count else {
            phase = .cleared
            return
        }
        enemy = Enemy(kind: nodes[nodeIndex].enemy)
        turn = 1
        energy = maxEnergy
        block = 0
        focus = focus
        hand = []
        discard = []
        drawPile = Deck.deck(deckIDs).shuffled()
        drawHand()
        phase = .fight
        banner = currentNode.label
        bannerToken += 1
    }

    func retry() {
        let fresh = PatchGame(daily: isDaily, seed: seedKey)
        mirror(fresh)
    }

    private func mirror(_ other: PatchGame) {
        phase = other.phase
        playerHP = other.playerHP
        playerMax = other.playerMax
        block = other.block
        focus = other.focus
        energy = other.energy
        turn = other.turn
        drawPile = other.drawPile
        hand = other.hand
        discard = other.discard
        deckIDs = other.deckIDs
        nodeIndex = other.nodeIndex
        enemy = other.enemy
        rewardChoices = other.rewardChoices
        rewardsTaken = 0
        logLine = other.logLine
        banner = currentNode.label
        bannerToken += 1
    }

    // MARK: Fixtures

    static func previewMid() -> PatchGame {
        let game = PatchGame(daily: false, seed: "patch-preview")
        game.nodeIndex = 3
        game.enemy = Enemy(kind: .depth)
        game.enemy.hp = 26
        game.enemy.step = 3
        game.enemy.guard = 4
        game.playerHP = 43
        game.block = 6
        game.focus = 2
        game.energy = 2
        game.turn = 6
        game.hand = Deck.deck(["trace", "deep_trace", "guard", "fsck", "checksum"])
        game.drawPile = Deck.deck(["scan", "rebase", "cache"])
        game.discard = Deck.deck(["trace", "guard", "patch"])
        game.logLine = "DEEP TRACE  −16"
        game.banner = "RECORD 04"
        return game
    }

    static func previewReward() -> PatchGame {
        let game = previewMid()
        game.phase = .reward
        game.rewardChoices = Deck.deck(["checksum", "cache", "rebase"])
        game.rewardsTaken = 2
        return game
    }

    static func previewClear() -> PatchGame {
        let game = previewMid()
        game.phase = .cleared
        game.nodeIndex = Ladder.length - 1
        game.enemy.hp = 0
        game.banner = "ARCHIVE CLEAN"
        game.playerHP = 18
        return game
    }

    static func previewLost() -> PatchGame {
        let game = previewMid()
        game.phase = .lost
        game.playerHP = 0
        game.enemy.hp = 44
        game.banner = "RUN LOST"
        return game
    }
}
