import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("appLockEnabled") private var appLockEnabled = false
    @State private var selectedTab: AppTab = .entry
    @State private var isLocked = false
    @State private var lockError: String?

    var body: some View {
        ZStack {
            TabView(selection: $selectedTab) {
                Tab("记账", systemImage: "plus.circle.fill", value: .entry) {
                    EntryView()
                }
                Tab("流水", systemImage: "list.bullet.rectangle", value: .history) {
                    HistoryView()
                }
                Tab("我的", systemImage: "person.crop.circle", value: .settings) {
                    SettingsView(appLockEnabled: $appLockEnabled)
                }
            }
            .blur(radius: isLocked ? 18 : 0)
            .allowsHitTesting(!isLocked)

            if isLocked {
                LockScreen(errorMessage: lockError, unlock: authenticate)
                    .transition(.opacity)
            }
        }
        .task {
            do {
                try DefaultCategorySeeder.seedIfNeeded(in: modelContext)
            } catch {
                assertionFailure("Failed to seed categories: \(error)")
            }
            if appLockEnabled {
                isLocked = true
                await authenticate()
            }
        }
        .onChange(of: scenePhase) { _, phase in
            guard appLockEnabled else { return }
            if phase != .active {
                isLocked = true
                lockError = nil
            } else if isLocked {
                Task { await authenticate() }
            }
        }
        .onChange(of: appLockEnabled) { _, enabled in
            if !enabled {
                isLocked = false
                lockError = nil
            }
        }
    }

    @MainActor
    private func authenticate() async {
        guard appLockEnabled else {
            isLocked = false
            return
        }
        do {
            try await AppLockAuthenticator.authenticate()
            withAnimation { isLocked = false }
            lockError = nil
        } catch {
            lockError = "验证未完成，请重试"
        }
    }
}

private enum AppTab: Hashable {
    case entry
    case history
    case settings
}

#Preview {
    ContentView()
        .modelContainer(for: [LedgerTransaction.self, LedgerCategory.self], inMemory: true)
}
