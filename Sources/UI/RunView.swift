import SwiftUI

// MARK: - Run surface

struct RunView: View {
    @ObservedObject var game: PatchGame
    var onExit: () -> Void = {}

    @State private var showBanner = false

    private var progress: CGFloat {
        guard game.playerMax > 0 else { return 0 }
        return max(0, min(1, CGFloat(game.playerHP) / CGFloat(game.playerMax)))
    }

    var body: some View {
        ZStack {
            Ink.ground.ignoresSafeArea()

            VStack(spacing: 0) {
                header
                SheetRule()
                statusRow
                enemyPanel
                logStrip
                Spacer(minLength: 0)
                tableView
                Spacer(minLength: 0)
                handRow
                footer
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)

            if showBanner, !game.banner.isEmpty {
                bannerBadge
                    .transition(.opacity)
            }

            if game.phase == .reward {
                ChoiceOverlay(game: game)
            }
            if game.phase == .cleared || game.phase == .lost {
                ResultOverlay(game: game, onExit: onExit)
            }
        }
        .onChange(of: game.bannerToken) { _, _ in
            withAnimation(.easeOut(duration: 0.18)) { showBanner = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.9) {
                withAnimation(.easeIn(duration: 0.2)) { showBanner = false }
            }
        }
    }

    // MARK: Header

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Caption(text: "COMPILE ERRORS")
                Text("PATCH DECK")
                    .font(Face.mono(26, weight: .bold))
                    .foregroundStyle(Ink.body)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text(game.currentNode.label)
                    .font(Face.label(11))
                    .tracking(1.2)
                    .foregroundStyle(Ink.dim)
                Text("TURN \(game.turn)")
                    .font(Face.mono(15, weight: .medium))
                    .foregroundStyle(Ink.accent)
                Button(action: onExit) {
                    Text("LEAVE RUN")
                        .font(Face.label(9))
                        .tracking(1.2)
                        .foregroundStyle(Ink.dim)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.bottom, 10)
    }

    // MARK: Status

    private var statusRow: some View {
        VStack(spacing: 8) {
            HStack {
                Text("RECORD KEEPER")
                    .font(Face.label(10))
                    .tracking(1.4)
                    .foregroundStyle(Ink.dim)
                Spacer()
                Text("\(game.playerHP) / \(game.playerMax)")
                    .font(Face.mono(13, weight: .medium))
                    .foregroundStyle(game.playerHP < 15 ? Ink.alarm : Ink.body)
                if game.block > 0 {
                    Text("BLOCK \(game.block)")
                        .font(Face.mono(11, weight: .medium))
                        .foregroundStyle(Ink.shield)
                }
                if game.focus > 0 {
                    Text("FOCUS \(game.focus)")
                        .font(Face.mono(11, weight: .medium))
                        .foregroundStyle(Ink.accent)
                }
            }
            Meter(value: game.playerHP, total: game.playerMax, tint: game.playerHP < 15 ? Ink.alarm : Ink.ok, height: 5)
        }
        .padding(.vertical, 10)
    }

    // MARK: Enemy

    private var enemyPanel: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(alignment: .center, spacing: 10) {
                Text(game.enemy.kind.glyph)
                    .font(Face.mono(26, weight: .semibold))
                    .foregroundStyle(Ink.alarm)
                    .frame(width: 44, height: 44)
                    .overlay(RoundedRectangle(cornerRadius: 2).stroke(Ink.alarm.opacity(0.4), lineWidth: 1))
                VStack(alignment: .leading, spacing: 3) {
                    Text(game.enemy.kind.name)
                        .font(Face.mono(15, weight: .semibold))
                        .foregroundStyle(Ink.body)
                    Text(game.enemy.kind.note)
                        .font(Face.mono(10))
                        .foregroundStyle(Ink.dim)
                        .lineLimit(2)
                }
                Spacer(minLength: 4)
                VStack(alignment: .trailing, spacing: 3) {
                    Text("\(max(0, game.enemy.hp)) / \(game.enemy.maxHP)")
                        .font(Face.mono(13, weight: .medium))
                        .foregroundStyle(Ink.body)
                    Text("INTENT")
                        .font(Face.label(9))
                        .tracking(1.3)
                        .foregroundStyle(Ink.dim)
                }
            }
            Meter(value: game.enemy.hp, total: game.enemy.maxHP, tint: Ink.alarm, height: 5)
            HStack(spacing: 6) {
                Chip(text: game.enemy.intent.label, tint: intentTint)
                if game.enemy.brace > 0 {
                    Chip(text: "BRACE \(game.enemy.brace)", tint: Ink.shield)
                }
                if game.enemy.stance > 0 {
                    Chip(text: "WEAK \(game.enemy.stance)", tint: Ink.latent)
                }
                Spacer(minLength: 0)
            }
        }
        .padding(12)
        .background(Ink.panel)
        .overlay(Rectangle().stroke(Ink.rule, lineWidth: 1))
    }

    private var intentTint: Color {
        switch game.enemy.intent.kind {
        case .attack: return Ink.alarm
        case .brace: return Ink.shield
        case .drain: return Ink.latent
        }
    }

    // MARK: Log

    private var logStrip: some View {
        HStack {
            Text(game.logLine.isEmpty ? "PLAY A PATCH CARD TO CHANGE THE RECORD" : game.logLine.uppercased())
                .font(Face.label(10))
                .tracking(1.1)
                .foregroundStyle(Ink.dim)
                .lineLimit(1)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 8)
    }

    // MARK: Table

    private var tableView: some View {
        HStack(alignment: .center, spacing: 14) {
            pileCard(label: "DRAW", count: game.drawPile.count, glyph: "▤")
            VStack(spacing: 7) {
                Caption(text: "ON THE TABLE")
                Text(game.logLine.isEmpty ? "READ THE INTENT" : game.logLine.uppercased())
                    .font(Face.mono(15, weight: .medium))
                    .foregroundStyle(Ink.accent)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                Text("NEXT: \(game.enemy.intent.label)")
                    .font(Face.label(10))
                    .tracking(1.1)
                    .foregroundStyle(Ink.dim)
                Text("KEPT RULES \(game.deck.count + game.hand.count)")
                    .font(Face.label(9))
                    .tracking(1.2)
                    .foregroundStyle(Ink.dim)
                SheetRule().padding(.horizontal, 18).padding(.top, 2)
            }
            .frame(maxWidth: .infinity)
            pileCard(label: "DISCARD", count: game.discard.count, glyph: "◇")
        }
        .frame(maxHeight: .infinity)
        .padding(.vertical, 8)
    }

    private func pileCard(label: String, count: Int, glyph: String) -> some View {
        VStack(spacing: 7) {
            Text(glyph)
                .font(Face.mono(18, weight: .medium))
                .foregroundStyle(Ink.dim)
                .frame(width: 92, height: 116)
                .overlay(RoundedRectangle(cornerRadius: 3).stroke(Ink.rule, lineWidth: 1))
            Text("\(count)")
                .font(Face.mono(15, weight: .semibold))
                .foregroundStyle(Ink.body)
            Text(label)
                .font(Face.label(9))
                .tracking(1.3)
                .foregroundStyle(Ink.dim)
        }
        .frame(width: 96)
    }

    // MARK: Hand

    private var handRow: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Caption(text: "HAND")
                Spacer()
                Text("DRAW \(game.drawPile.count) · DISCARD \(game.discard.count)")
                    .font(Face.label(9))
                    .tracking(1.1)
                    .foregroundStyle(Ink.dim)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(game.hand) { card in
                        CardButton(card: card, playable: game.energy >= card.cost, compact: true) {
                            game.play(card)
                        }
                    }
                }
                .padding(.vertical, 2)
            }
            .frame(height: 128)
        }
    }

    // MARK: Footer

    private var footer: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    Text("PATCH")
                        .font(Face.label(9))
                        .tracking(1.3)
                        .foregroundStyle(Ink.dim)
                    Text("\(game.energy)")
                        .font(Face.mono(17, weight: .semibold))
                        .foregroundStyle(Ink.accent)
                }
                EnergyPips(filled: game.energy, total: game.maxEnergy)
            }
            .frame(width: 84, alignment: .leading)

            InstrumentButton(title: "END TURN", enabled: game.phase == .fight) {
                game.endTurn()
            }

            VStack(alignment: .trailing, spacing: 3) {
                Text("DECK")
                    .font(Face.label(9))
                    .tracking(1.3)
                    .foregroundStyle(Ink.dim)
                Text("\(game.deckIDs.count)")
                    .font(Face.mono(15, weight: .medium))
                    .foregroundStyle(Ink.body)
            }
            .frame(width: 52, alignment: .trailing)
        }
        .padding(.vertical, 10)
    }

    private var bannerBadge: some View {
        VStack {
            Text(game.banner.uppercased())
                .font(Face.label(11))
                .tracking(1.8)
                .foregroundStyle(Ink.accent)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Ink.panelLift)
                .overlay(RoundedRectangle(cornerRadius: 2).stroke(Ink.accent.opacity(0.5), lineWidth: 1))
                .padding(.top, 96)
            Spacer()
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Reward

struct ChoiceOverlay: View {
    @ObservedObject var game: PatchGame

    var body: some View {
        ZStack {
            Color.black.opacity(0.72).ignoresSafeArea()
            VStack(alignment: .leading, spacing: 16) {
                Caption(text: "PATCH TAKEN")
                Text("KEEP ONE RULE")
                    .font(Face.mono(22, weight: .bold))
                    .foregroundStyle(Ink.body)
                Text("The record is clean. Choose one card to fold into the deck, or leave it on the bench.")
                    .font(Face.mono(11))
                    .foregroundStyle(Ink.dim)
                    .fixedSize(horizontal: false, vertical: true)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(game.rewardChoices) { card in
                            CardButton(card: card) {
                                game.chooseReward(card)
                            }
                        }
                    }
                    .padding(.vertical, 2)
                }
                .frame(height: 142)

                QuietButton(title: "TAKE NOTHING") {
                    game.chooseReward(nil)
                }
            }
            .padding(20)
            .background(Ink.panel)
            .overlay(Rectangle().stroke(Ink.accent.opacity(0.4), lineWidth: 1))
            .padding(.horizontal, 18)
        }
    }
}

// MARK: - Result

struct ResultOverlay: View {
    @ObservedObject var game: PatchGame
    var onExit: () -> Void

    @EnvironmentObject private var progress: PatchProgress

    var body: some View {
        ZStack {
            Color.black.opacity(0.78).ignoresSafeArea()
            VStack(alignment: .leading, spacing: 14) {
                Caption(text: game.phase == .cleared ? "RUN COMPLETE" : "RUN LOST")
                Text(game.phase == .cleared ? "ARCHIVE CLEAN" : "RECORD STILL OPEN")
                    .font(Face.mono(24, weight: .bold))
                    .foregroundStyle(game.phase == .cleared ? Ink.ok : Ink.alarm)

                SheetRule()

                HStack(spacing: 18) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("RECORDS")
                            .font(Face.label(9))
                            .tracking(1.3)
                            .foregroundStyle(Ink.dim)
                        Text(game.phase == .cleared ? "\(Ladder.length)" : "\(game.nodeIndex)")
                            .font(Face.mono(19, weight: .medium))
                            .foregroundStyle(Ink.body)
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text("CARDS")
                            .font(Face.label(9))
                            .tracking(1.3)
                            .foregroundStyle(Ink.dim)
                        Text("\(game.deckIDs.count)")
                            .font(Face.mono(19, weight: .medium))
                            .foregroundStyle(Ink.body)
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text("BEST")
                            .font(Face.label(9))
                            .tracking(1.3)
                            .foregroundStyle(Ink.dim)
                        Text("\(max(progress.bestRecord, game.nodeIndex))")
                            .font(Face.mono(19, weight: .medium))
                            .foregroundStyle(Ink.accent)
                    }
                    Spacer()
                }
                .padding(.vertical, 4)

                Caption(text: game.isDaily ? "DAILY SEED \(game.seedKey)" : "SEED \(game.seedKey)")

                InstrumentButton(title: "RUN AGAIN") {
                    game.retry()
                }
                QuietButton(title: "BACK TO DESK") {
                    onExit()
                }
            }
            .padding(20)
            .background(Ink.panel)
            .overlay(Rectangle().stroke(Ink.rule, lineWidth: 1))
            .padding(.horizontal, 18)
        }
        .onAppear {
            progress.record(cleared: game.phase == .cleared,
                            record: game.phase == .cleared ? Ladder.length : game.nodeIndex,
                            seed: game.seedKey)
        }
    }
}
