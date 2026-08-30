import SwiftUI
import SwiftData

struct TransactionEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    let transaction: LedgerTransaction
    let categories: [LedgerCategory]
    @State private var kind: TransactionKind
    @State private var amount: String
    @State private var categoryID: UUID?
    @State private var occurredAt: Date
    @State private var note: String
    @State private var errorMessage: String?
    @State private var confirmingDelete = false

    init(transaction: LedgerTransaction, categories: [LedgerCategory]) {
        self.transaction = transaction
        self.categories = categories
        _kind = State(initialValue: transaction.kind)
        _amount = State(initialValue: Money.editingString(cents: transaction.amountInCents))
        _categoryID = State(initialValue: transaction.category?.id)
        _occurredAt = State(initialValue: transaction.occurredAt)
        _note = State(initialValue: transaction.note)
    }

    var body: some View {
        NavigationStack {
            Form {
                Picker("类型", selection: $kind) {
                    ForEach(TransactionKind.allCases) { kind in Text(kind.title).tag(kind) }
                }
                .pickerStyle(.segmented)
                TextField("金额", text: $amount)
                    .keyboardType(.decimalPad)
                Picker("分类", selection: $categoryID) {
                    Text("未分类").tag(UUID?.none)
                    ForEach(availableCategories) { category in
                        Label(category.name, systemImage: category.symbolName).tag(Optional(category.id))
                    }
                }
                DatePicker("时间", selection: $occurredAt)
                TextField("备注（可选）", text: $note, axis: .vertical)
                if let errorMessage { Text(errorMessage).foregroundStyle(.red) }
                Button("删除这笔账", role: .destructive) { confirmingDelete = true }
            }
            .navigationTitle("编辑账目")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("保存", action: save) }
            }
            .confirmationDialog("确认删除这笔账？", isPresented: $confirmingDelete, titleVisibility: .visible) {
                Button("删除", role: .destructive, action: delete)
                Button("取消", role: .cancel) {}
            } message: {
                Text("删除后无法恢复。")
            }
            .onChange(of: kind) { _, _ in categoryID = nil }
        }
    }

    private var availableCategories: [LedgerCategory] {
        categories.filter { $0.kind == kind && !$0.isUncategorized }
    }

    private func save() {
        do {
            transaction.kind = kind
            transaction.amountInCents = try Money.cents(from: amount)
            transaction.occurredAt = occurredAt
            transaction.note = note.trimmingCharacters(in: .whitespacesAndNewlines)
            transaction.category = categories.first { $0.id == categoryID }
                ?? categories.first { $0.kind == kind && $0.isUncategorized }
            transaction.updatedAt = .now
            try modelContext.save()
            dismiss()
        } catch let error as MoneyValidationError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = "保存失败，请稍后重试"
        }
    }

    private func delete() {
        modelContext.delete(transaction)
        try? modelContext.save()
        dismiss()
    }
}
