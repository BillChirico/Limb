# 🌿 Limb

A native macOS menubar app for managing git worktrees.

**Stop juggling terminal commands.** Limb gives you a visual overview of all your worktrees — create, switch, clean up, and track PRs from your menubar.

![macOS](https://img.shields.io/badge/macOS-14.0%2B-blue?logo=apple)
![Swift](https://img.shields.io/badge/Swift-6.0-orange?logo=swift)
![License](https://img.shields.io/badge/license-MIT-green)

## Features

### Phase 1 — Menubar (Current)
- 🖥️ **Menubar app** — lives in your menubar, no dock icon clutter
- 🌳 **Worktree list** — see all worktrees for your repos at a glance
- 🔴🟢 **Status indicators** — dirty/clean, last commit age
- ⚡ **Quick actions** — open in Terminal, editor, or Finder
- ➕ **Create worktrees** — new branch + worktree in one click
- 🗑️ **Cleanup** — remove worktrees for merged branches

### Phase 2 — GitHub Integration
- 🔗 PR number + review status per worktree
- ✅ CI pass/fail indicators
- 🌐 One-click open PR on GitHub

### Phase 3 — Full Window
- 📊 Detailed worktree view with diff stats
- 🧹 Cleanup assistant for stale branches
- 📁 Multi-repo support

## Requirements

- macOS 14.0+ (Sonoma)
- Git installed
- Xcode 16+ (for building from source)

## Building

```bash
git clone https://github.com/BillChirico/Limb.git
cd Limb
open Limb.xcodeproj
```

Build and run in Xcode (⌘R).

## Tech Stack

- **SwiftUI** — native macOS UI
- **Swift 6** — modern concurrency
- **git CLI** — worktree operations via `Process`
- **gh CLI** — GitHub API integration (Phase 2)

## License

MIT — see [LICENSE](LICENSE) for details.
