import SwiftUI

/// The main menubar dropdown view.
struct MenuBarView: View {
    @EnvironmentObject var manager: WorktreeManager

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Image(systemName: "tree.fill")
                    .foregroundStyle(.green)
                Text("Limb")
                    .font(.headline)
                Spacer()
                Button(action: { Task { await manager.refresh() } }) {
                    Image(systemName: "arrow.clockwise")
                        .font(.caption)
                }
                .buttonStyle(.plain)
                .opacity(manager.isLoading ? 0.5 : 1)
                .disabled(manager.isLoading)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)

            Divider()

            if manager.repos.isEmpty {
                EmptyStateView()
            } else {
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(manager.repos) { repo in
                            RepoSection(repo: repo)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                }
                .frame(maxHeight: 400)
            }

            Divider()

            // Footer
            HStack {
                Button("Add Repo...") {
                    addRepo()
                }
                .buttonStyle(.plain)
                .font(.caption)
                .foregroundStyle(.secondary)

                Spacer()

                SettingsLink {
                    Text("Settings")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)

                Button("Quit") {
                    NSApplication.shared.terminate(nil)
                }
                .buttonStyle(.plain)
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
        .frame(width: 320)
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

/// A single repo's worktree list.
struct RepoSection: View {
    @EnvironmentObject var manager: WorktreeManager
    let repo: RepoConfig

    var worktrees: [Worktree] {
        manager.worktrees[repo.path] ?? []
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            // Repo header
            HStack {
                Image(systemName: "folder.fill")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(repo.name)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                Spacer()
                Text("\(worktrees.count)")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }

            if worktrees.isEmpty {
                Text("No worktrees found")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .padding(.vertical, 4)
            } else {
                ForEach(worktrees) { wt in
                    WorktreeRow(worktree: wt, repo: repo)
                }
            }
        }
    }
}

/// A single worktree row in the dropdown.
struct WorktreeRow: View {
    @EnvironmentObject var manager: WorktreeManager
    let worktree: Worktree
    let repo: RepoConfig

    @State private var isHovered = false

    var body: some View {
        HStack(spacing: 8) {
            // Status dot
            Circle()
                .fill(worktree.isDirty ? Color.orange : Color.green)
                .frame(width: 6, height: 6)

            // Branch info
            VStack(alignment: .leading, spacing: 1) {
                Text(worktree.displayName)
                    .font(.system(.body, design: .monospaced))
                    .fontWeight(worktree.isMain ? .semibold : .regular)
                    .lineLimit(1)

                HStack(spacing: 4) {
                    Text(worktree.head)
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                    if let msg = worktree.lastCommitMessage {
                        Text("·")
                            .foregroundStyle(.tertiary)
                        Text(msg)
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                            .lineLimit(1)
                    }
                }
            }

            Spacer()

            // Time + actions
            VStack(alignment: .trailing, spacing: 2) {
                Text(worktree.relativeTime)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)

                if isHovered {
                    HStack(spacing: 4) {
                        Button(action: { manager.openInEditor(worktree, editor: repo.editor) }) {
                            Image(systemName: editorIcon(for: repo.editor))
                                .font(.caption)
                        }
                        .buttonStyle(.plain)
                        .help("Open in \(repo.editor.rawValue)")

                        if !worktree.isMain {
                            Button(action: {
                                Task { await manager.removeWorktree(repoPath: repo.path, worktree: worktree) }
                            }) {
                                Image(systemName: "trash")
                                    .font(.caption)
                                    .foregroundStyle(.red)
                            }
                            .buttonStyle(.plain)
                            .help("Remove worktree")
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(isHovered ? Color.primary.opacity(0.05) : Color.clear)
        .clipShape(RoundedRectangle(cornerRadius: 6))
        .onHover { isHovered = $0 }
    }

    private func editorIcon(for editor: RepoConfig.EditorChoice) -> String {
        switch editor {
        case .terminal: return "terminal"
        case .vscode, .cursor: return "curlybraces"
        case .xcode: return "hammer"
        case .finder: return "folder"
        }
    }
}

/// Empty state when no repos are configured.
struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "tree")
                .font(.largeTitle)
                .foregroundStyle(.tertiary)
            Text("No repos configured")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text("Click \"Add Repo\" to get started")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 24)
        .frame(maxWidth: .infinity)
    }
}
