import Foundation
import SwiftUI
import AppKit

/// Main state manager — loads repos, refreshes worktrees, handles actions.
@MainActor
class WorktreeManager: ObservableObject {
    @Published var repos: [RepoConfig] = []
    @Published var worktrees: [String: [Worktree]] = [:]  // repoPath → worktrees
    @Published var isLoading = false
    @Published var error: String?

    private let git = GitService()
    private let defaults = UserDefaults.standard
    private let reposKey = "limb.repos"
    private var refreshTimer: Timer?

    init() {
        loadRepos()
        startAutoRefresh()
    }

    // MARK: - Repo management

    func addRepo(path: String, editor: RepoConfig.EditorChoice = .terminal) {
        let name = URL(fileURLWithPath: path).lastPathComponent
        let config = RepoConfig(path: path, name: name, editor: editor)
        if !repos.contains(where: { $0.path == path }) {
            repos.append(config)
            saveRepos()
            Task { await refresh() }
        }
    }

    func removeRepo(at index: Int) {
        let repo = repos[index]
        repos.remove(at: index)
        worktrees.removeValue(forKey: repo.path)
        saveRepos()
    }

    // MARK: - Refresh

    func refresh() async {
        isLoading = true
        error = nil

        for repo in repos {
            do {
                let wts = try await git.listWorktrees(repoPath: repo.path)
                worktrees[repo.path] = wts
            } catch {
                self.error = "Failed to load \(repo.name): \(error.localizedDescription)"
            }
        }

        isLoading = false
    }

    // MARK: - Actions

    func openInEditor(_ worktree: Worktree, editor: RepoConfig.EditorChoice) {
        let url = URL(fileURLWithPath: worktree.path)

        switch editor {
        case .terminal:
            // Open Terminal at the worktree path
            let script = "tell application \"Terminal\" to do script \"cd \(worktree.path)\""
            if let appleScript = NSAppleScript(source: script) {
                var error: NSDictionary?
                appleScript.executeAndReturnError(&error)
            }
        case .finder:
            NSWorkspace.shared.open(url)
        default:
            if let bundleId = editor.bundleIdentifier,
               let appURL = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleId) {
                NSWorkspace.shared.open(
                    [url],
                    withApplicationAt: appURL,
                    configuration: NSWorkspace.OpenConfiguration()
                )
            }
        }
    }

    func createWorktree(repoPath: String, branchName: String, worktreeRoot: String) async {
        do {
            try await git.createWorktree(
                repoPath: repoPath,
                branchName: branchName,
                worktreeRoot: worktreeRoot
            )
            await refresh()
        } catch {
            self.error = "Failed to create worktree: \(error.localizedDescription)"
        }
    }

    func removeWorktree(repoPath: String, worktree: Worktree) async {
        do {
            try await git.removeWorktree(repoPath: repoPath, worktreePath: worktree.path)
            await refresh()
        } catch {
            self.error = "Failed to remove worktree: \(error.localizedDescription)"
        }
    }

    // MARK: - Persistence

    private func saveRepos() {
        if let data = try? JSONEncoder().encode(repos) {
            defaults.set(data, forKey: reposKey)
        }
    }

    private func loadRepos() {
        if let data = defaults.data(forKey: reposKey),
           let saved = try? JSONDecoder().decode([RepoConfig].self, from: data) {
            repos = saved
        }
    }

    // MARK: - Auto-refresh

    private func startAutoRefresh() {
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                await self?.refresh()
            }
        }
        // Initial refresh
        Task { await refresh() }
    }
}
