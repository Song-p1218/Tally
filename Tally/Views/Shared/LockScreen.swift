import SwiftUI

struct LockScreen: View {
    let errorMessage: String?
    let unlock: () async -> Void

    var body: some View {
        ZStack {
            Rectangle()
                .fill(.ultraThinMaterial)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                Image(systemName: "lock.shield.fill")
                    .font(.system(.largeTitle, design: .rounded, weight: .semibold))
                    .foregroundStyle(.tint)
                    .accessibilityHidden(true)
                Text("Tally 已锁定")
                    .font(.title2.bold())
                if let errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Button("解锁") {
                    Task { await unlock() }
                }
                .buttonStyle(.glassProminent)
            }
            .padding(32)
            .glassEffect(.regular, in: .rect(cornerRadius: 28))
        }
    }
}
