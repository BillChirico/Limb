import Foundation

/// A configured repository to track worktrees for.
struct RepoConfig: Identifiable, Codable, Hashable {
    var id: String { path }
    let path: String        // absolute path to main repo
    let name: String        // display name
    let editor: EditorChoice

    /// Supported editors for "Open in..." action.
    enum EditorChoice: String, Codable, CaseIterable {
        case terminal = "Terminal"
        case vscode = "VS Code"
        case cursor = "Cursor"
        case xcode = "Xcode"
        case finder = "Finder"

        var bundleIdentifier: String? {
            switch self {
            case .terminal: return "com.apple.Terminal"
            case .vscode: return "com.microsoft.VSCode"
            case .cursor: return "com.todesktop.230313mzl4w4u92"
            case .xcode: return "com.apple.dt.Xcode"
            case .finder: return "com.apple.finder"
            }
        }
    }
}
