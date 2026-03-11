import SwiftUI

/// Settings window — manage repos and preferences.
struct SettingsView: View {
    @EnvironmentObject var manager: WorktreeManager

    var body: some View {
        TabView {
            ReposSettingsTab()
                .environmentObject(manager)
                .tabItem {
                    Label("Repos", systemImage: "folder")
                }

            GeneralSettingsTab()
                .tabItem {
                    Label("General", systemImage: "gear")
                }
        }
        .frame(width: 450, height: 300)
    }
}

/// Repos tab — add/remove tracked repositories.
struct ReposSettingsTab: View {
    @EnvironmentObject var manager: WorktreeManager

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Tracked Repositories")
                .font(.headline)

            List {
                ForEach(Array(manager.repos.enumerated()), id: \.element.id) { index, repo in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(repo.name)
                                .fontWeight(.medium)
                            Text(repo.path)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Picker("Editor", selection: .constant(repo.editor)) {
                            ForEach(RepoConfig.EditorChoice.allCases, id: \.self) { editor in
                                Text(editor.rawValue).tag(editor)
                            }
                        }
                        .labelsHidden()
                        .frame(width: 100)

                        Button(role: .destructive) {
                            manager.removeRepo(at: index)
                        } label: {
                            Image(systemName: "minus.circle")
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .frame(minHeight: 150)

            HStack {
                Button("Add Repository...") {
                    addRepo()
                }

                Spacer()

                Button("Refresh All") {
                    Task { await manager.refresh() }
                }
            }
        }
        .padding()
    }

    private func addRepo() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.message = "Choose a git repository"

        if panel.runModal() == .OK, let url = panel.url {
            manager.addRepo(path: url.path)
        }
    }
}

/// General tab — refresh interval, launch at login, etc.
struct GeneralSettingsTab: View {
    @AppStorage("limb.refreshInterval") private var refreshInterval = 30.0
    @AppStorage("limb.launchAtLogin") private var launchAtLogin = false

    var body: some View {
        Form {
            Section("Behavior") {
                Picker("Refresh interval", selection: $refreshInterval) {
                    Text("10 seconds").tag(10.0)
                    Text("30 seconds").tag(30.0)
                    Text("1 minute").tag(60.0)
                    Text("5 minutes").tag(300.0)
                }

                Toggle("Launch at login", isOn: $launchAtLogin)
            }

            Section("About") {
                LabeledContent("Version", value: "0.1.0")
                Link("GitHub", destination: URL(string: "https://github.com/BillChirico/Limb")!)
            }
        }
        .formStyle(.grouped)
        .padding()
    }
}
