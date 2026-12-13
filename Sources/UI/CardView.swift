import SwiftUI

// MARK: - A printed rule card

struct CardFace: View {
    let card: Card
    var playable: Bool = true
    var compact: Bool = false

    private var tint: Color {
        switch card.kind {
        case .trace: return Ink.alarm
        case .brace: return Ink.shield
        case .tactic: return Ink.latent
        case .power: return Ink.accent
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top) {
                Text("\(card.cost)")
                    .font(Face.mono(13, weight: .semibold))
                    .foregroundStyle(Ink.ground)
                    .frame(width: 20, height: 20)
                    .background(tint)
                    .clipShape(RoundedRectangle(cornerRadius: 2))
                Spacer(minLength: 2)
                Text(card.glyph)
                    .font(Face.mono(13))
                    .foregroundStyle(tint)
            }

            Text(card.name)
                .font(Face.mono(compact ? 10 : 11, weight: .semibold))
                .tracking(0.8)
                .foregroundStyle(Ink.body)
                .lineLimit(2)
                .minimumScaleFactor(0.85)

            Spacer(minLength: 2)

            Text(card.text)
                .font(Face.mono(compact ? 9 : 10))
                .foregroundStyle(Ink.dim)
                .lineLimit(4)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(compact ? 8 : 9)
        .frame(width: compact ? 92 : 104, height: compact ? 122 : 138, alignment: .topLeading)
        .background(Ink.panel.opacity(playable ? 0.96 : 0.6))
        .overlay(
            RoundedRectangle(cornerRadius: 3)
                .stroke(playable ? tint.opacity(0.55) : Ink.rule, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 3))
        .opacity(playable ? 1 : 0.45)
    }
}

struct CardButton: View {
    let card: Card
    var playable: Bool = true
    var compact: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            CardFace(card: card, playable: playable, compact: compact)
        }
        .buttonStyle(.plain)
        .disabled(!playable)
    }
}

// MARK: - Small readouts

struct StatCell: View {
    let label: String
    let value: String
    var tint: Color = Ink.body

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label.uppercased())
                .font(Face.label(9))
                .tracking(1.3)
                .foregroundStyle(Ink.dim)
            Text(value)
                .font(Face.mono(20, weight: .medium))
                .foregroundStyle(tint)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 10)
        .padding(.horizontal, 11)
        .background(Ink.panel)
        .overlay(Rectangle().stroke(Ink.rule, lineWidth: 1))
    }
}

struct EnergyPips: View {
    let filled: Int
    let total: Int

    var body: some View {
        HStack(spacing: 5) {
            ForEach(0..<total, id: \.self) { index in
                Circle()
                    .fill(index < filled ? Ink.accent : Ink.rule)
                    .frame(width: 8, height: 8)
            }
        }
    }
}
