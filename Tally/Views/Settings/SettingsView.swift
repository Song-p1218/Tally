import SwiftUI
import SwiftData

struct SettingsView: View {
    @Query(sort: \LedgerTransaction.occurredAt, order: .reverse)
    private var transactions: [LedgerTransaction]
    @Binding var appLockEnabled: Bool
    @State private var lockError: String?

    var body: some View {
        NavigationStack {
            List {
                Section("账本") {
                    NavigationLink {
                        CategoryManagementView()
                    } label: {
                        Label("分类管理", systemImage: "square.grid.2x2")
                    }
                    ShareLink(
                        item: CSVExportItem(data: CSVExporter.data(for: transactions)),
                        preview: SharePreview("Tally 账目", image: Image(systemName: "tablecells"))
                    ) {
                        Label("导出 CSV", systemImage: "square.and.arrow.up")
                    }
                    .disabled(transactions.isEmpty)
                }
                Section {
                    Toggle(isOn: lockBinding) {
                        Label("应用锁", systemImage: "faceid")
                    }
                    if let lockError {
                        Text(lockError).font(.footnote).foregroundStyle(.red)
                    }
                } header: {
                    Text("隐私")
                } footer: {
                    Text("开启后，Tally 每次回到前台都会要求 Face ID、Touch ID 或设备密码验证。")
                }
                Section("关于数据") {
                    LabeledContent("存储位置", value: "仅本机")
                    Text("卸载 App 可能会删除全部账目。CSV 导出属于手动备份，不会自动恢复数据。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("我的")
        }
    }

    private var lockBinding: Binding<Bool> {
        Binding(
            get: { appLockEnabled },
            set: { enabled in
                if enabled && !AppLockAuthenticator.canUseBiometrics() {
                    lockError = "此设备未设置可用的生物识别"
                    appLockEnabled = false
                } else {
                    lockError = nil
                    appLockEnabled = enabled
                }
            }
        )
    }
}
