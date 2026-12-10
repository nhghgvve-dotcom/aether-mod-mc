import Foundation
import Combine

struct LobbyPreset: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var name: String = "My Chaos Lobby"
    var speed: Double = 1.0
    var discussionSeconds: Int = 15
    var votingSeconds: Int = 120
    var confirmEjects: Bool = true
    var anonymousVotes: Bool = false
    var visualTasks: Bool = true
    var hidePlayerNames: Bool = false

    static let starter = LobbyPreset()
}

@MainActor
final class PresetStore: ObservableObject {
    @Published var presets: [LobbyPreset] = [] {
        didSet { save() }
    }

    private let key = "chaos-menu-presets-v1"

    init() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([LobbyPreset].self, from: data) else {
            presets = [.starter]
            return
        }
        presets = decoded
    }

    func addPreset() {
        presets.insert(LobbyPreset(name: "New Private Lobby"), at: 0)
    }

    func update(_ preset: LobbyPreset) {
        guard let index = presets.firstIndex(where: { $0.id == preset.id }) else { return }
        presets[index] = preset
    }

    func delete(at offsets: IndexSet) {
        presets.remove(atOffsets: offsets)
        if presets.isEmpty { presets = [.starter] }
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(presets) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }
}
