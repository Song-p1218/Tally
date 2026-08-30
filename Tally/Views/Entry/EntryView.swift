import SwiftUI
import SwiftData

struct EntryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \LedgerCategory.sortOrder) private var categories: [LedgerCategory]
    @State private var kind: TransactionKind = .expense
    @State private var amount = ""
    @State private var selectedCategoryID: UUID?
    @State private var occurredAt = Date.now
    @State private var note = ""
    @State private var errorMessage: String?
    @State private var savedFeedback = false
    @FocusState private var amountFocused: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    EntryKindPicker(kind: $kind)
                    AmountEntryField(amount: $amount, focused: $amountFocused)
                    EntryDetailsSection(
                        categories: visibleCategories,
                        selectedCategoryID: $selectedCategoryID,
                        occurredAt: $occurredAt,
                        note: $note
                    )
                    if let errorMessage {
                        Label(errorMessage, systemImage: "exclamationmark.circle.fill")
                            .font(.footnote)
                            .foregroundStyle(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    Button(action: save) {
                        Label(savedFeedback ? "已保存" : "保存这笔账", systemImage: savedFeedback ? "checkmark" : "arrow.down.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.glassProminent)
                    .controlSize(.large)
                    .disabled(amount.isEmpty)
                    .accessibilityHint("保存当前输入的账目")
                }
                .padding(20)
            }
            .background {
                LinearGradient(
                    colors: [Color.accentColor.opacity(0.12), .clear],
                    startPoint: .topLeading,
                    endPoint: .center
                )
                .ignoresSafeArea()
            }
            .navigationTitle("记账")
            .onAppear { amountFocused = true }
            .onChange(of: kind) { _, _ in selectedCategoryID = nil }
        }
    }

    private var visibleCategories: [LedgerCategory] {
        categories.filter { $0.kind == kind && !$0.isUncategorized }
    }

    private func save() {
        do {
            let cents = try Money.cents(from: amount)
            let category = categories.first { $0.id == selectedCategoryID }
                ?? categories.first { $0.kind == kind && $0.isUncategorized }
            modelContext.insert(LedgerTransaction(
                kind: kind,
                amountInCents: cents,
                occurredAt: occurredAt,
                note: note.trimmingCharacters(in: .whitespacesAndNewlines),
                category: category
            ))
            try modelContext.save()
            amount = ""
            selectedCategoryID = nil
            occurredAt = .now
            note = ""
            errorMessage = nil
            savedFeedback = true
            amountFocused = true
            Task {
                try? await Task.sleep(for: .seconds(1.2))
                savedFeedback = false
            }
        } catch let error as MoneyValidationError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = "保存失败，请稍后重试"
        }
    }
}

private struct EntryKindPicker: View {
    @Binding var kind: TransactionKind

    var body: some View {
        Picker("收支类型", selection: $kind) {
            ForEach(TransactionKind.allCases) { kind in
                Text(kind.title).tag(kind)
            }
        }
        .pickerStyle(.segmented)
    }
}

private struct AmountEntryField: View {
    @Binding var amount: String
    var focused: FocusState<Bool>.Binding

    var body: some View {
        VStack(spacing: 6) {
            Text("金额")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("¥")
                    .font(.title.bold())
                    .foregroundStyle(.secondary)
                TextField("0.00", text: $amount)
                    .font(.system(.largeTitle, design: .rounded, weight: .bold))
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.center)
                    .focused(focused)
                    .accessibilityLabel("金额")
            }
        }
        .padding(.vertical, 28)
        .padding(.horizontal, 20)
        .glassEffect(.regular, in: .rect(cornerRadius: 28))
    }
}

private struct EntryDetailsSection: View {
    let categories: [LedgerCategory]
    @Binding var selectedCategoryID: UUID?
    @Binding var occurredAt: Date
    @Binding var note: String

    var body: some View {
        VStack(spacing: 0) {
            CategoryPickerRow(categories: categories, selectedCategoryID: $selectedCategoryID)
            Divider().padding(.leading, 48)
            DatePicker("时间", selection: $occurredAt)
                .padding()
            Divider().padding(.leading, 48)
            TextField("备注（可选）", text: $note, axis: .vertical)
                .lineLimit(1...3)
                .padding()
        }
        .background(.background.secondary, in: RoundedRectangle(cornerRadius: 22))
    }
}

private struct CategoryPickerRow: View {
    let categories: [LedgerCategory]
    @Binding var selectedCategoryID: UUID?

    var body: some View {
        Picker("分类", selection: $selectedCategoryID) {
            Text("未分类").tag(UUID?.none)
            ForEach(categories) { category in
                Label(category.name, systemImage: category.symbolName)
                    .tag(Optional(category.id))
            }
        }
        .padding()
    }
}
