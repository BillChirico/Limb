import Foundation

/// Executes git commands and parses worktree state.
actor GitService {

    // MARK: - Shell execution

    /// Run a shell command and return trimmed stdout.
    private func run(_ command: String, in directory: String? = nil) async throws -> String {
        let process = Process()
        let pipe = Pipe()

        process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        process.arguments = ["bash", "-c", command]
        process.standardOutput = pipe
        process.standardError = FileHandle.nullDevice

        if let dir = directory {
            process.currentDirectoryURL = URL(fileURLWithPath: dir)
        }

        try process.run()
        process.waitUntilExit()

        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        return String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }

    // MARK: - Worktree operations

    /// List all worktrees for a repo.
    func listWorktrees(repoPath: String) async throws -> [Worktree] {
        let raw = try await run("git worktree list --porcelain", in: repoPath)
        guard !raw.isEmpty else { return [] }

        var worktrees: [Worktree] = []
        var currentPath: String?
        var currentHead: String?
        var currentBranch: String?
        var isFirst = true

        for line in raw.components(separatedBy: "\n") {
            if line.hasPrefix("worktree ") {
                // Save previous worktree
                if let path = currentPath {
                    let wt = try await buildWorktree(
                        path: path,
                        head: currentHead ?? "unknown",
                        branch: currentBranch ?? "detached",
                        isMain: isFirst
                    )
                    worktrees.append(wt)
                    isFirst = false
                }
                currentPath = String(line.dropFirst("worktree ".count))
                currentHead = nil
                currentBranch = nil
            } else if line.hasPrefix("HEAD ") {
                currentHead = String(line.dropFirst("HEAD ".count).prefix(7))
            } else if line.hasPrefix("branch ") {
                currentBranch = String(line.dropFirst("branch ".count))
            }
        }

        // Don't forget the last one
        if let path = currentPath {
            let wt = try await buildWorktree(
                path: path,
                head: currentHead ?? "unknown",
                branch: currentBranch ?? "detached",
                isMain: worktrees.isEmpty
            )
            worktrees.append(wt)
        }

        return worktrees
    }

    /// Build a Worktree struct with status info.
    private func buildWorktree(path: String, head: String, branch: String, isMain: Bool) async throws -> Worktree {
        let isDirty = try await run("git status --porcelain", in: path).isEmpty == false

        let dateStr = try await run("git log -1 --format=%ci", in: path)
        let messageStr = try await run("git log -1 --format=%s", in: path)

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss Z"
        let date = formatter.date(from: dateStr)

        return Worktree(
            id: path,
            path: path,
            branch: branch.replacingOccurrences(of: "refs/heads/", with: ""),
            head: head,
            isMain: isMain,
            isDirty: isDirty,
            lastCommitDate: date,
            lastCommitMessage: messageStr.isEmpty ? nil : messageStr
        )
    }

    /// Create a new worktree with a new branch.
    func createWorktree(repoPath: String, branchName: String, baseBranch: String = "main", worktreeRoot: String) async throws {
        let worktreePath = "\(worktreeRoot)/\(branchName.replacingOccurrences(of: "/", with: "-"))"
        _ = try await run("git worktree add -b \(branchName) \(worktreePath) \(baseBranch)", in: repoPath)
    }

    /// Remove a worktree.
    func removeWorktree(repoPath: String, worktreePath: String) async throws {
        _ = try await run("git worktree remove --force \(worktreePath)", in: repoPath)
    }
}
