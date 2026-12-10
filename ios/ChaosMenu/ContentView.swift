import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject private var store: PresetStore
    @State private var selectedID: UUID?
    @State private var exportPreset: LobbyPreset?
    @State private var showingExport = false

    private var selectedPreset: LobbyPreset? {
        store.presets.first(where: { $0.id == selectedID }) ?? store.presets.first
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(colors: [Color(red: 0.035, green: 0.025, blue: 0.10), Color(red: 0.12, green: 0.045, blue: 0.22)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        header
                        presetPicker
                        if let preset = selectedPreset {
                            PresetEditor(preset: preset, onChange: store.update)
                            Button {
                                exportPreset = selectedPreset
                                showingExport = true
                            } label: {
                                Label("Export ruleset", systemImage: "square.and.arrow.up")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 15)
                                    .background(Color.purple.gradient, in: RoundedRectangle(cornerRadius: 16))
                            }
                            .buttonStyle(.plain)
                        }
                        disclaimer
                    }
                    .padding(20)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .fileExporter(
                isPresented: $showingExport,
                document: JSONDocument(preset: exportPreset ?? .starter),
                contentType: .json,
                defaultFilename: safeFilename(exportPreset?.name ?? "chaos-lobby")
            ) { _ in }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "sparkles")
                    .font(.title2)
                    .foregroundStyle(.purple)
                Text("CHAOS MENU")
                    .font(.system(size: 25, weight: .black, design: .rounded))
                    .tracking(1.4)
                Spacer()
                Text("PRIVATE LOBBIES")
                    .font(.system(size: 9, weight: .bold))
                    .tracking(1)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 6)
                    .background(.purple.opacity(0.22), in: Capsule())
            }
            Text("Build a ruleset. Share it with your crew.")
                .foregroundStyle(.white.opacity(0.68))
        }
        .padding(.top, 12)
    }

    private var presetPicker: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("YOUR PRESETS").font(.caption.bold()).tracking(1.2).foregroundStyle(.white.opacity(0.55))
                Spacer()
                Button {
                    store.addPreset()
                    selectedID = store.presets.first?.id
                } label: {
                    Label("New", systemImage: "plus").font(.subheadline.weight(.semibold))
                }
            }
            ForEach(store.presets) { preset in
                Button { selectedID = preset.id } label: {
                    HStack {
                        Image(systemName: "person.3.fill").foregroundStyle(.purple)
                        Text(preset.name).lineLimit(1)
                        Spacer()
                        if selectedPreset?.id == preset.id {
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(.purple)
                        }
                    }
                    .padding(14)
                    .background(.white.opacity(selectedPreset?.id == preset.id ? 0.13 : 0.07), in: RoundedRectangle(cornerRadius: 14))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var disclaimer: some View {
        Text("Independent companion app. These settings are saved and exported as a ruleset; they do not connect to, modify, or control Among Us.")
            .font(.footnote)
            .foregroundStyle(.white.opacity(0.48))
            .padding(.top, 4)
    }

    private func safeFilename(_ name: String) -> String {
        let cleaned = name.lowercased().map { $0.isLetter || $0.isNumber ? $0 : "-" }
        return String(cleaned).trimmingCharacters(in: CharacterSet(charactersIn: "-"))
    }
}

private struct PresetEditor: View {
    @State var preset: LobbyPreset
    let onChange: (LobbyPreset) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("LOBBY RULES").font(.caption.bold()).tracking(1.2).foregroundStyle(.white.opacity(0.55))

            VStack(alignment: .leading, spacing: 8) {
                Text("Preset name").font(.subheadline.weight(.semibold))
                TextField("Name your preset", text: binding(\.name))
                    .textFieldStyle(.roundedBorder)
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Player speed")
                    Spacer()
                    Text(String(format: "%.1fx", preset.speed)).monospacedDigit().foregroundStyle(.purple)
                }
                Slider(value: binding(\.speed), in: 0.5...3.0, step: 0.25)
                    .tint(.purple)
            }

            Stepper("Discussion: \(preset.discussionSeconds) sec", value: binding(\.discussionSeconds), in: 0...120, step: 5)
            Stepper("Voting: \(preset.votingSeconds) sec", value: binding(\.votingSeconds), in: 15...300, step: 15)

            Toggle("Confirm ejects", isOn: binding(\.confirmEjects))
            Toggle("Anonymous votes", isOn: binding(\.anonymousVotes))
            Toggle("Visual tasks", isOn: binding(\.visualTasks))
            Toggle("Hide player names (house rule)", isOn: binding(\.hidePlayerNames))
        }
        .padding(18)
        .background(.white.opacity(0.075), in: RoundedRectangle(cornerRadius: 20))
        .onChange(of: preset) { _, newValue in onChange(newValue) }
    }

    private func binding<Value>(_ keyPath: WritableKeyPath<LobbyPreset, Value>) -> Binding<Value> {
        Binding(get: { preset[keyPath: keyPath] }, set: { preset[keyPath: keyPath] = $0 })
    }
}

private struct JSONDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    let preset: LobbyPreset

    init(preset: LobbyPreset) { self.preset = preset }

    init(configuration: ReadConfiguration) throws {
        throw CocoaError(.fileReadUnsupported)
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return FileWrapper(regularFileWithContents: try encoder.encode(preset))
    }
}
