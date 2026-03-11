import SwiftUI

@main
struct LimbApp: App {
    @StateObject private var worktreeManager = WorktreeManager()

    var body: some Scene {
        MenuBarExtra("Limb", systemImage: "tree.fill") {
            MenuBarView()
                .environmentObject(worktreeManager)
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView()
                .environmentObject(worktreeManager)
        }
    }
}
