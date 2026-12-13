# Compile Errors: Patch Deck

A deck-building fight through nine corrupted records, native SwiftUI, zero dependencies.

- Run: nine records, each with a visible intent. Clear a record, take one of three cards, heal a little.
- Cards: trace / guard / tactic / power, sixteen in the pool, eight in the starter deck.
- Daily record: seed is the date, same ladder and offers for everyone.
- Offline: no accounts, no network, no advertising, no purchases.

## Layout

- `Sources/Core/Models.swift` — cards, enemies, ladder, seeded RNG
- `Sources/Core/Engine.swift` — turn loop, draw/discard, reward flow, fixtures
- `Sources/Core/Progress.swift` — best record / runs / clears on device
- `Sources/UI/Theme.swift` — bench palette and small parts
- `Sources/UI/CardView.swift` — card face and readouts
- `Sources/UI/RunView.swift` — fight surface, reward and result overlays
- `Sources/App.swift` — entry, home, `--screen=` preview routes
- `docs/` — store landing page, privacy policy, support

## Build

```
brew install xcodegen && xcodegen generate
xcodebuild -project PatchDeck.xcodeproj -scheme PatchDeck -sdk iphonesimulator build
```

CI: `.github/workflows/build.yml` (simulator + device unsigned), `.github/workflows/shots.yml` (store screenshots).
