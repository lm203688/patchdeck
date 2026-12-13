import Foundation
import Combine

final class PatchProgress: ObservableObject {
    private let store = UserDefaults.standard

    @Published var bestRecord: Int {
        didSet { store.set(bestRecord, forKey: "pd.bestRecord") }
    }
    @Published var runs: Int {
        didSet { store.set(runs, forKey: "pd.runs") }
    }
    @Published var clears: Int {
        didSet { store.set(clears, forKey: "pd.clears") }
    }
    @Published var lastSeed: String {
        didSet { store.set(lastSeed, forKey: "pd.lastSeed") }
    }

    init() {
        bestRecord = store.integer(forKey: "pd.bestRecord")
        runs = store.integer(forKey: "pd.runs")
        clears = store.integer(forKey: "pd.clears")
        lastSeed = store.string(forKey: "pd.lastSeed") ?? ""
    }

    func record(cleared: Bool, record: Int, seed: String) {
        runs += 1
        lastSeed = seed
        if cleared { clears += 1 }
        if record > bestRecord { bestRecord = record }
    }
}
