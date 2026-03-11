import Foundation

/// Represents a single git worktree.
struct Worktree: Identifiable, Hashable {
    let id: String       // absolute path
    let path: String     // absolute path to worktree
    let branch: String   // branch name (e.g., "feat/channel-modes")
    let head: String     // short commit hash
    let isMain: Bool     // is this the main worktree?
    let isDirty: Bool    // has uncommitted changes
    let lastCommitDate: Date?
    let lastCommitMessage: String?

    /// Display name — branch without prefix
    var displayName: String {
        if isMain { return branch }
        return branch
            .replacingOccurrences(of: "refs/heads/", with: "")
    }

    /// Relative time since last commit (e.g., "2m ago", "3h ago")
    var relativeTime: String {
        guard let date = lastCommitDate else { return "unknown" }
        let interval = Date().timeIntervalSince(date)
        if interval < 60 { return "just now" }
        if interval < 3600 { return "\(Int(interval / 60))m ago" }
        if interval < 86400 { return "\(Int(interval / 3600))h ago" }
        return "\(Int(interval / 86400))d ago"
    }
}
