import SwiftUI

// MARK: - Entry

@main
struct PatchDeckApp: App {
    @StateObject private var progress = PatchProgress()

    var body: some Scene {
        WindowGroup {
            DeskRoot()
                .environmentObject(progress)
                .preferredColorScheme(.dark)
                .tint(Ink.accent)
        }
    }
}

// MARK: - Root

struct DeskRoot: View {
    private var route: String? {
        ProcessInfo.processInfo.arguments
            .first { $0.hasPrefix("--screen=") }?
            .replacingOccurrences(of: "--screen=", with: "")
    }

    var body: some View {
        ZStack {
            Ink.ground.ignoresSafeArea()
            if let route {
                PreviewRoute(name: route)
            } else {
                HomeView()
            }
        }
    }
}

struct PreviewRoute: View {
    let name: String

    var body: some View {
        switch name {
        case "fight":
            RunView(game: PatchGame.previewMid())
        case "reward":
            RunView(game: PatchGame.previewReward())
        case "clear":
            RunView(game: PatchGame.previewClear())
        case "lost":
            RunView(game: PatchGame.previewLost())
        default:
            HomeView()
        }
    }
}

// MARK: - Home

struct HomeView: View {
    @EnvironmentObject private var progress: PatchProgress
    @State private var session: Session?

    struct Session: Identifiable {
        let id = UUID()
        let game: PatchGame
    }

    private var dayKey: String { PatchSeed.dayKey() }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                masthead
                dailyCard
                runCard
                ruleLegend
                ladderPreview
                rules
                footer
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)
            .padding(.bottom, 28)
        }
        .background(Ink.ground)
        .fullScreenCover(item: $session) { item in
            RunView(game: item.game) {
                session = nil
            }
        }
    }

    // MARK: Masthead

    private var masthead: some View {
        VStack(alignment: .leading, spacing: 6) {
            Caption(text: "COMPILE ERRORS")
            Text("PATCH DECK")
                .font(Face.mono(34, weight: .bold))
                .foregroundStyle(Ink.body)
            Text("Nine records, one deck of rules. Every card you keep rewrites what the next record can do.")
                .font(Face.mono(11))
                .foregroundStyle(Ink.dim)
                .fixedSize(horizontal: false, vertical: true)
            SheetRule().padding(.top, 4)
        }
    }

    // MARK: Daily

    private var dailyCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Caption(text: "DAILY RECORD")
                Spacer()
                Text(dayKey)
                    .font(Face.label(10))
                    .tracking(1.2)
                    .foregroundStyle(Ink.accent)
            }
            Text("SAME SEED FOR EVERYONE")
                .font(Face.mono(17, weight: .semibold))
                .foregroundStyle(Ink.body)
            Text("One ladder, fixed order, no card pool luck. The seed is the date — run it once a day, keep the record.")
                .font(Face.mono(10))
                .foregroundStyle(Ink.dim)
                .fixedSize(horizontal: false, vertical: true)

            InstrumentButton(title: "RUN TODAY'S RECORD") {
                Tap.settle()
                session = Session(game: PatchGame(daily: true))
            }
            .padding(.top, 2)
        }
        .padding(14)
        .background(Ink.panel)
        .overlay(Rectangle().stroke(Ink.accent.opacity(0.35), lineWidth: 1))
    }

    // MARK: Free run

    private var runCard: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Caption(text: "DESK RUN")
                Spacer()
                Text("BEST \(progress.bestRecord) / \(Ladder.length)")
                    .font(Face.label(10))
                    .tracking(1.2)
                    .foregroundStyle(Ink.dim)
            }
            Text("Fresh stack, same nine records.")
                .font(Face.mono(11))
                .foregroundStyle(Ink.dim)
            InstrumentButton(title: "START A NEW DECK") {
                Tap.settle()
                session = Session(game: PatchGame(daily: false))
            }
            HStack(spacing: 14) {
                Text("RUNS \(progress.runs)")
                Text("CLEARS \(progress.clears)")
                Spacer()
            }
            .font(Face.label(9))
            .tracking(1.1)
            .foregroundStyle(Ink.dim)
        }
        .padding(14)
        .background(Ink.panel)
    }

    // MARK: Legend

    private var ruleLegend: some View {
        VStack(alignment: .leading, spacing: 10) {
            Caption(text: "FOUR KINDS OF RULE")
            legendRow(glyph: "→", tint: Ink.alarm, name: "TRACE", note: "Deals damage to the record.")
            legendRow(glyph: "▤", tint: Ink.shield, name: "GUARD", note: "Blocks damage until your next turn.")
            legendRow(glyph: "◇", tint: Ink.latent, name: "TACTIC", note: "Draws, weakens, or moves the fight.")
            legendRow(glyph: "✦", tint: Ink.accent, name: "POWER", note: "Permanent for the rest of the run.")
        }
        .padding(14)
        .background(Ink.panel)
    }

    private func legendRow(glyph: String, tint: Color, name: String, note: String) -> some View {
        HStack(spacing: 10) {
            Text(glyph)
                .font(Face.mono(16, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 26, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(Face.mono(12, weight: .medium))
                    .foregroundStyle(Ink.body)
                Text(note)
                    .font(Face.mono(10))
                    .foregroundStyle(Ink.dim)
            }
            Spacer(minLength: 0)
        }
    }

    // MARK: Ladder

    private var ladderPreview: some View {
        VStack(alignment: .leading, spacing: 10) {
            Caption(text: "THE NINE RECORDS")
            ForEach(Ladder.nodes(), id: \.index) { node in
                HStack(spacing: 10) {
                    Text(String(format: "%02d", node.index + 1))
                        .font(Face.mono(11))
                        .foregroundStyle(Ink.dim)
                        .frame(width: 20, alignment: .leading)
                    Text(node.enemy.glyph)
                        .font(Face.mono(14, weight: .semibold))
                        .foregroundStyle(node.isFinal ? Ink.alarm : Ink.body)
                        .frame(width: 20, alignment: .leading)
                    Text(node.enemy.name)
                        .font(Face.mono(11, weight: node.isFinal ? .semibold : .regular))
                        .foregroundStyle(node.isFinal ? Ink.alarm : Ink.body)
                    Spacer(minLength: 0)
                    Text("\(node.enemy.hp) HP")
                        .font(Face.label(9))
                        .foregroundStyle(Ink.dim)
                }
                .padding(.vertical, 4)
                if node.index != Ladder.length - 1 { SheetRule() }
            }
        }
        .padding(14)
        .background(Ink.panel)
    }

    // MARK: Rules

    private var rules: some View {
        VStack(alignment: .leading, spacing: 8) {
            Caption(text: "HOW A RUN WORKS")
            ruleLine("1", "Draw five cards, get three patch points. Spend them on any cards you can afford.")
            ruleLine("2", "The record shows its next move. Brace before a heavy strike; every point of block absorbs one point of damage.")
            ruleLine("3", "Clear a record, take one card, heal a little. Nine records, then the archive is clean.")
        }
        .padding(14)
        .background(Ink.panel)
    }

    private func ruleLine(_ number: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text(number)
                .font(Face.mono(11, weight: .semibold))
                .foregroundStyle(Ink.accent)
                .frame(width: 14, alignment: .leading)
            Text(text)
                .font(Face.mono(10))
                .foregroundStyle(Ink.dim)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 6) {
            SheetRule()
            Text("OFFLINE · NO ACCOUNT · NO ADS · NO PURCHASES")
                .font(Face.label(9))
                .tracking(1.3)
                .foregroundStyle(Ink.dim)
            Text("A Compile Errors desk game")
                .font(Face.label(9))
                .tracking(1.1)
                .foregroundStyle(Ink.dim.opacity(0.7))
        }
        .padding(.top, 4)
    }
}
