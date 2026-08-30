import SwiftUI

struct CategoryEditor: View {
    @Environment(\.dismiss) private var dismiss
    let kind: TransactionKind
    let existingNames: [String]
    let save: (String, String, String) -> Void
    @State private var name: String
    @State private var symbol: String
    @State private var color: String
    @State private var errorMessage: String?

    private let symbols = ["tag.fill", "cart.fill", "cup.and.saucer.fill", "figure.walk", "heart.fill", "star.fill", "briefcase.fill", "gift.fill"]
    private let colors = ["red", "orange", "yellow", "green", "mint", "teal", "blue", "indigo", "purple", "pink"]

    init(
        kind: TransactionKind,
        initialName: String = "",
        initialSymbol: String = "tag.fill",
        initialColor: String = "blue",
        existingNames: [String],
        save: @escaping (String, String, String) -> Void
    ) {
        self.kind = kind
        self.existingNames = existingNames
        self.save = save
        _name = State(initialValue: initialName)
        _symbol = State(initialValue: initialSymbol)
        _color = State(initialValue: initialColor)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("名称") {
                    TextField("分类名称", text: $name)
                }
                Section("图标") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4)) {
                        ForEach(symbols, id: \.self) { candidate in
                            Button { symbol = candidate } label: {
                                Image(systemName: candidate)
                                    .font(.title2)
                                    .frame(width: 44, height: 44)
                                    .background(symbol == candidate ? Color.accentColor.opacity(0.2) : .clear, in: Circle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                Section("颜色") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5)) {
                        ForEach(colors, id: \.self) { candidate in
                            Button { color = candidate } label: {
                                Circle()
                                    .fill(CategoryAppearance.color(named: candidate))
                                    .frame(width: 30, height: 30)
                                    .overlay {
                                        if color == candidate { Image(systemName: "checkmark").foregroundStyle(.white).font(.caption.bold()) }
                                    }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                if let errorMessage {
                    Section { Text(errorMessage).foregroundStyle(.red) }
                }
            }
            .navigationTitle(kind == .expense ? "支出分类" : "收入分类")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("保存", action: validateAndSave) }
            }
        }
    }

    private func validateAndSave() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            errorMessage = "请输入分类名称"
            return
        }
        guard !existingNames.contains(where: { $0.localizedCaseInsensitiveCompare(trimmed) == .orderedSame }) else {
            errorMessage = "该分类名称已经存在"
            return
        }
        save(trimmed, symbol, color)
        dismiss()
    }
}
