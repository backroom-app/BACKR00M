import SwiftUI
import UIKit

struct TrackerModuleBuilderView: View {
    enum Mode: String, CaseIterable, Identifiable {
        case form = "Form", json = "JSON"
        var id: String { rawValue }
    }

    @ObservedObject private var registry = ModuleRegistry.shared
    @State private var recipe: TrackerRecipe
    @State private var mode = Mode.form
    @State private var jsonText: String
    @State private var jsonProblem: String?
    @State private var hostsText: String
    @State private var site = ""
    @State private var testInput = ""
    @State private var testing = false
    @State private var run: TrackerRecipeTestRun?
    @State private var message: String?
    @State private var pending: ModuleRegistry.PendingModule?
    @State private var reviewed: ModuleRegistry.PendingModule?
    @State private var installed: UUID?

    init(recipe: TrackerRecipe = TrackerRecipe()) {
        _recipe = State(initialValue: recipe)
        _jsonText = State(initialValue: recipe.json)
        _hostsText = State(initialValue: recipe.hosts.joined(separator: ", "))
    }

    init(json: String) {
        let read = (try? TrackerRecipe.reading(json)) ?? TrackerRecipe()
        _recipe = State(initialValue: read)
        _jsonText = State(initialValue: json)
        _mode = State(initialValue: .json)
        _jsonProblem = State(initialValue: TrackerRecipe.readingProblem(json))
        _hostsText = State(initialValue: read.hosts.joined(separator: ", "))
    }

    private var problems: [String] { recipe.problems.map(\.line) }

    var body: some View {
        Form {
            Section {
                Picker("Edit as", selection: Binding(get: { mode }, set: switchMode)) {
                    ForEach(Mode.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
            } footer: {
                Text("Describe where your site keeps its artists and trackers. Backroom writes the module; nobody writes code.")
            }

            if mode == .form { formSections } else { jsonSection }

            if !problems.isEmpty || jsonProblem != nil {
                Section("To Fix") {
                    ForEach([jsonProblem].compactMap { $0 } + problems, id: \.self) { line in
                        Text(line).font(.subheadline)
                    }
                }
            }

            agentSection
            testSection

            ListActionSection(footer: message) {
                Button("Install Module", icon: "puzzlepiece.extension") { install() }
                    .buttonStyle(.universal)
                    .disabled(!problems.isEmpty || jsonProblem != nil || registry.isBusy)
            }
        }
        .listBoxGap()
        .navigationTitle(recipe.name.isEmpty ? "Tracker Module" : recipe.name)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $pending, onDismiss: dropPending) { module in
            ModuleReviewSheet(module: module) { confirm(module) }
        }
    }

    @ViewBuilder private var formSections: some View {
        Section("Module") {
            TextField("Name people see", text: $recipe.name)
            plainField("id, like mytracker", text: $recipe.id)
            TextField("Made by", text: optional(\.author))
            TextField("What it does", text: optional(\.description))
        }
        Section {
            plainField("api.mysite.net, cdn.mysite.net", text: $hostsText)
                .onChange(of: hostsText) { _, text in
                    recipe.hosts = text.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
                }
        } header: {
            Text("Servers")
        } footer: {
            Text("Every server the module reads or plays from. Backroom blocks every other one, and shows this list before the module is added.")
        }
        Section {
            Toggle("The site lists its artists", isOn: Binding(
                get: { recipe.artists != nil },
                set: { recipe.artists = $0 ? (recipe.artists ?? .init()) : nil }))
            if recipe.artists != nil {
                plainField("https://api.mysite.net/artists", text: artists(\.url, empty: ""))
                formatPicker(artists(\.format))
                plainField("Where the list is (data.artists)", text: artists(\.list))
                plainField("Name field (name)", text: artists(\.name))
                plainField("ID field (id)", text: artists(\.id))
                plainField("Picture field", text: artists(\.image))
            }
        } header: {
            Text("Artists")
        } footer: {
            Text("Each artist's ID goes where {id} is in the tracker address.")
        }
        Section {
            plainField("https://api.mysite.net/trackers/{id}", text: $recipe.tracker.url)
            formatPicker(tracker(\.format))
            plainField("Tracker name field", text: tracker(\.title))
            Picker("Songs are", selection: Binding(
                get: { recipe.tracker.tracks != nil ? 1 : 0 },
                set: { one in
                    recipe.tracker.tracks = one == 1 ? (recipe.tracker.tracks ?? "") : nil
                    recipe.tracker.eras = one == 1 ? nil : (recipe.tracker.eras ?? "eras")
                })) {
                Text("In eras").tag(0)
                Text("In one list").tag(1)
            }
            .tint(.white)
            if recipe.tracker.tracks != nil {
                plainField("Where the songs are (\"\" for all)", text: tracker(\.tracks, empty: ""))
                plainField("Era field of each song", text: song(\.era))
            } else {
                plainField("Where the eras are (eras)", text: tracker(\.eras))
                plainField("Era name field (name)", text: era(\.name))
                plainField("Era songs field (tracks)", text: era(\.tracks))
                plainField("Era description field", text: era(\.description))
                plainField("Era cover field", text: era(\.image))
            }
        } header: {
            Text("Tracker")
        } footer: {
            Text("Fields are names in the JSON (dots for inside: meta.title), or column headers in a CSV.")
        }
        Section("Songs") {
            plainField("Name field (name)", text: song(\.name))
            plainField("Notes field", text: song(\.notes))
            plainField("Length field", text: song(\.length))
            plainField("Leak date field", text: song(\.leakDate))
            plainField("Quality field", text: song(\.quality))
            plainField("Type field", text: song(\.type))
            plainField("Links field (links)", text: song(\.links))
            plainField("Address inside each link (url)", text: song(\.link))
        }
        Section {
            ForEach(Array((recipe.links ?? []).indices), id: \.self) { index in
                VStack(alignment: .leading, spacing: Design.Space.s) {
                    plainField("Pattern: ^https://mysite\\.net/f/(\\w+)$", text: rule(index, \.match))
                    plainField("Plays from: https://cdn.mysite.net/{1}.mp3", text: rule(index, \.play))
                }
                .deleteSwipeAction { recipe.links?.remove(at: index) }
            }
        } header: {
            Text("Playable Links")
        }
        ListActionSection(footer: "How a song's link becomes a file Backroom can play. {1}, {2}… are the parts the pattern found; {0} plays the link itself.") {
            Button("Add Link Rule", icon: "plus") { recipe.links = (recipe.links ?? []) + [.init()] }
                .buttonStyle(.universal)
        }
    }

    private var jsonSection: some View {
        Section {
            TextEditor(text: $jsonText)
                .font(.footnote.monospaced())
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .frame(minHeight: Design.Settings.recipeEditorHeight)
                .onChange(of: jsonText) { _, text in readJSON(text) }
        } header: {
            Text("Recipe")
        } footer: {
            Text("The same recipe as the form. Paste one from a site or an agent here.")
        }
    }

    @ViewBuilder private var agentSection: some View {
        Section {
            plainField("The site, like https://mysite.net", text: $site)
        } header: {
            Text("Ask an Agent")
        }
        ListActionSection(footer: "The brief explains the recipe, the problems left and the last test. An agent that can open links can also hand the recipe straight to Backroom.") {
            VStack(spacing: Design.Space.m) {
                Button("Copy Brief for an Agent", icon: "doc.on.doc") {
                    UIPasteboard.general.string = TrackerRecipeBrief.text(site: site, recipe: recipe, problems: problems,
                                                                           report: run?.text)
                    Toast.show("Copied. Paste it into any AI agent.")
                }
                .buttonStyle(.universal)
                Button("Paste Agent's Answer", icon: "doc.on.clipboard") { pasteAnswer() }
                    .buttonStyle(.universal)
            }
        }
    }

    @ViewBuilder private var testSection: some View {
        Section {
            plainField("Artist ID or link (optional)", text: $testInput)
            if let run {
                SettingRow(title: run.worked ? "Works" : "Not yet") {
                    Text(run.text).font(.footnote).foregroundStyle(.secondary).textSelection(.enabled)
                }
            }
        } header: {
            Text("Test")
        }
        ListActionSection(footer: "Reads the site with this recipe before anything is installed, only from the servers listed.") {
            Button(testing ? "Testing…" : "Test", icon: "checkmark.circle") { test() }
                .buttonStyle(.universal)
                .disabled(testing || !problems.isEmpty || jsonProblem != nil)
        }
    }

    private func plainField(_ prompt: String, text: Binding<String>) -> some View {
        TextField(prompt, text: text)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
    }

    private func formatPicker(_ selection: Binding<String>) -> some View {
        Picker("Format", selection: Binding(get: { selection.wrappedValue.isEmpty ? "json" : selection.wrappedValue },
                                            set: { selection.wrappedValue = $0 })) {
            Text("JSON").tag("json")
            Text("CSV").tag("csv")
        }
        .tint(.white)
    }

    private func optional(_ path: WritableKeyPath<TrackerRecipe, String?>) -> Binding<String> {
        Binding(get: { recipe[keyPath: path] ?? "" }, set: { recipe[keyPath: path] = $0.isEmpty ? nil : $0 })
    }

    private func tracker(_ path: WritableKeyPath<TrackerRecipe.Tracker, String?>, empty: String? = nil) -> Binding<String> {
        Binding(get: { recipe.tracker[keyPath: path] ?? "" },
                set: { recipe.tracker[keyPath: path] = $0.isEmpty ? empty : $0 })
    }

    private func artists(_ path: WritableKeyPath<TrackerRecipe.Artists, String?>) -> Binding<String> {
        Binding(get: { recipe.artists?[keyPath: path] ?? "" },
                set: { value in recipe.artists?[keyPath: path] = value.isEmpty ? nil : value })
    }

    private func artists(_ path: WritableKeyPath<TrackerRecipe.Artists, String>, empty: String) -> Binding<String> {
        Binding(get: { recipe.artists?[keyPath: path] ?? empty }, set: { recipe.artists?[keyPath: path] = $0 })
    }

    private func era(_ path: WritableKeyPath<TrackerRecipe.Era, String?>) -> Binding<String> {
        Binding(get: { recipe.tracker.era?[keyPath: path] ?? "" }, set: { value in
            var era = recipe.tracker.era ?? .init()
            era[keyPath: path] = value.isEmpty ? nil : value
            recipe.tracker.era = era
        })
    }

    private func song(_ path: WritableKeyPath<TrackerRecipe.Track, String?>) -> Binding<String> {
        Binding(get: { recipe.tracker.track?[keyPath: path] ?? "" }, set: { value in
            var track = recipe.tracker.track ?? .init()
            track[keyPath: path] = value.isEmpty ? nil : value
            recipe.tracker.track = track
        })
    }

    private func rule(_ index: Int, _ path: WritableKeyPath<TrackerRecipe.LinkRule, String>) -> Binding<String> {
        Binding(get: { recipe.links?.indices.contains(index) == true ? recipe.links?[index][keyPath: path] ?? "" : "" },
                set: { value in
                    guard recipe.links?.indices.contains(index) == true else { return }
                    recipe.links?[index][keyPath: path] = value
                })
    }

    private func switchMode(_ next: Mode) {
        if next == .json { jsonText = recipe.json; jsonProblem = nil }
        if next == .form, jsonProblem != nil { return }
        if next == .form { hostsText = recipe.hosts.joined(separator: ", ") }
        mode = next
    }

    private func readJSON(_ text: String) {
        jsonProblem = TrackerRecipe.readingProblem(text)
        if jsonProblem == nil, let read = try? TrackerRecipe.reading(text) { recipe = read }
    }

    private func pasteAnswer() {
        guard let json = UIPasteboard.general.string.flatMap(TrackerRecipe.fromReply) else {
            message = "The clipboard has no recipe. Copy the agent's whole answer and try again."
            return
        }
        jsonText = json
        readJSON(json)
        mode = .json
        message = jsonProblem == nil ? "Pasted the agent's recipe." : nil
    }

    private func test() {
        testing = true
        let recipe = recipe
        let input = testInput
        Task {
            run = await TrackerRecipes.testRun(recipe, input: input)
            testing = false
        }
    }

    private func install() {
        message = nil
        do {
            let module = try registry.reviewBuilt(recipe)
            reviewed = module
            pending = module
        } catch {
            message = ErrorNotice.text(error)
        }
    }

    private func confirm(_ module: ModuleRegistry.PendingModule) {
        do {
            let info = try registry.install(module)
            TrackerRecipes.keep(recipe)
            message = "Installed \(info.name). It's in Settings › Modules, and its artists show in Trackers."
        } catch {
            message = ErrorNotice.text(error)
        }
        installed = module.id
        pending = nil
    }

    private func dropPending() {
        if let module = reviewed, module.id != installed { registry.cancel(module) }
        reviewed = nil
    }
}
