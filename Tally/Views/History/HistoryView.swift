import SwiftUI
import SwiftData

struct HistoryView: View {
    @Query(sort: \LedgerTransaction.occurredAt, order: .reverse)
    private var transactions: [LedgerTransaction]
    @Query(sort: \LedgerCategory.sortOrder)
    private var categories: [LedgerCategory]
    @State private var month = Date.now
    @State private var displayMode: HistoryDisplayMode = .list
    @State private var kindFilter: TransactionKind?
    @State private var categoryFilterID: UUID?
    @State private var selectedDay = Date.now
    @State private var editingTransaction: LedgerTransaction?

    var body: some View {
        NavigationStack {
            HistoryContent(
                transactions: filteredTransactions,
                categories: categories,
                month: $month,
                displayMode: $displayMode,
                kindFilter: $kindFilter,
                categoryFilterID: $categoryFilterID,
                selectedDay: $selectedDay,
                edit: { editingTransaction = $0 }
            )
            .navigationTitle("流水")
            .sheet(item: $editingTransaction) { transaction in
                TransactionEditor(transaction: transaction, categories: categories)
            }
        }
    }

    private var filteredTransactions: [LedgerTransaction] {
        LedgerAnalytics.transactions(
            transactions,
            in: month,
            kind: kindFilter,
            categoryID: categoryFilterID
        )
    }
}

private enum HistoryDisplayMode: String, CaseIterable, Identifiable {
    case list
    case calendar

    var id: String { rawValue }
    var title: LocalizedStringResource { self == .list ? "列表" : "月历" }
    var symbol: String { self == .list ? "list.bullet" : "calendar" }
}

private struct HistoryContent: View {
    let transactions: [LedgerTransaction]
    let categories: [LedgerCategory]
    @Binding var month: Date
    @Binding var displayMode: HistoryDisplayMode
    @Binding var kindFilter: TransactionKind?
    @Binding var categoryFilterID: UUID?
    @Binding var selectedDay: Date
    let edit: (LedgerTransaction) -> Void

    var body: some View {
        VStack(spacing: 0) {
            HistorySummaryCard(summary: LedgerAnalytics.summary(for: transactions))
                .padding(.horizontal)
                .padding(.bottom, 12)
            HistoryControls(
                month: $month,
                displayMode: $displayMode,
                kindFilter: $kindFilter,
                categoryFilterID: $categoryFilterID,
                categories: categories
            )
            if displayMode == .list {
                TransactionList(transactions: transactions, edit: edit)
            } else {
                CalendarHistory(
                    month: month,
                    selectedDay: $selectedDay,
                    transactions: transactions,
                    edit: edit
                )
            }
        }
        .background(Color(.systemGroupedBackground))
    }
}

private struct HistorySummaryCard: View {
    let summary: LedgerSummary

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("本月结余")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            MoneyText(cents: summary.balanceInCents, showSign: true)
                .font(.system(.title, design: .rounded, weight: .bold))
            HStack {
                SummaryMetric(title: "收入", cents: summary.incomeInCents, color: .green)
                Spacer()
                SummaryMetric(title: "支出", cents: summary.expenseInCents, color: .orange)
            }
        }
        .padding(20)
        .glassEffect(.regular, in: .rect(cornerRadius: 26))
    }
}

private struct SummaryMetric: View {
    let title: LocalizedStringResource
    let cents: Int64
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            MoneyText(cents: cents).font(.headline).foregroundStyle(color)
        }
    }
}

private struct HistoryControls: View {
    @Binding var month: Date
    @Binding var displayMode: HistoryDisplayMode
    @Binding var kindFilter: TransactionKind?
    @Binding var categoryFilterID: UUID?
    let categories: [LedgerCategory]

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Button { changeMonth(-1) } label: {
                    Image(systemName: "chevron.left")
                }
                .buttonStyle(.glass)
                Spacer()
                Text(month, format: .dateTime.year().month(.wide))
                    .font(.headline)
                Spacer()
                Button { changeMonth(1) } label: {
                    Image(systemName: "chevron.right")
                }
                .buttonStyle(.glass)
            }
            Picker("显示方式", selection: $displayMode) {
                ForEach(HistoryDisplayMode.allCases) { mode in
                    Label(mode.title, systemImage: mode.symbol).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            HStack {
                Menu {
                    Button("全部类型") { kindFilter = nil }
                    ForEach(TransactionKind.allCases) { kind in
                        Button { kindFilter = kind } label: { Text(kind.title) }
                    }
                } label: {
                    Label(kindFilter?.title ?? "全部类型", systemImage: "arrow.up.arrow.down")
                }
                Menu {
                    Button("全部分类") { categoryFilterID = nil }
                    ForEach(availableCategories) { category in
                        Button(category.name) { categoryFilterID = category.id }
                    }
                } label: {
                    Label(selectedCategoryName, systemImage: "line.3.horizontal.decrease")
                }
                Spacer()
            }
            .font(.subheadline)
        }
        .padding(.horizontal)
        .padding(.bottom, 8)
    }

    private var availableCategories: [LedgerCategory] {
        categories.filter { kindFilter == nil || $0.kind == kindFilter }
    }

    private var selectedCategoryName: String {
        categories.first { $0.id == categoryFilterID }?.name ?? "全部分类"
    }

    private func changeMonth(_ offset: Int) {
        if let newMonth = Calendar.current.date(byAdding: .month, value: offset, to: month) {
            month = newMonth
        }
    }
}

private struct TransactionList: View {
    let transactions: [LedgerTransaction]
    let edit: (LedgerTransaction) -> Void

    var body: some View {
        if transactions.isEmpty {
            ContentUnavailableView("暂无账目", systemImage: "tray", description: Text("记下第一笔收入或支出后，会显示在这里。"))
                .frame(maxHeight: .infinity)
        } else {
            List {
                ForEach(LedgerAnalytics.groupedByDay(transactions), id: \.date) { group in
                    Section {
                        ForEach(group.transactions) { transaction in
                            TransactionRow(transaction: transaction)
                                .contentShape(Rectangle())
                                .onTapGesture { edit(transaction) }
                        }
                    } header: {
                        Text(group.date, format: .dateTime.month().day().weekday(.wide))
                    }
                }
            }
            .listStyle(.insetGrouped)
        }
    }
}

struct TransactionRow: View {
    let transaction: LedgerTransaction

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: transaction.category?.symbolName ?? "questionmark.circle")
                .foregroundStyle(CategoryAppearance.color(named: transaction.category?.colorName ?? "gray"))
                .frame(width: 38, height: 38)
                .background(.thinMaterial, in: Circle())
            VStack(alignment: .leading, spacing: 3) {
                Text(transaction.category?.name ?? "未分类")
                    .font(.body.weight(.medium))
                Text(transaction.note.isEmpty ? transaction.occurredAt.formatted(date: .omitted, time: .shortened) : transaction.note)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer()
            HStack(spacing: 2) {
                Text(transaction.kind == .expense ? "−" : "+")
                MoneyText(cents: transaction.amountInCents)
            }
            .font(.headline.monospacedDigit())
            .foregroundStyle(
                transaction.kind == .expense
                    ? AnyShapeStyle(.primary)
                    : AnyShapeStyle(.green)
            )
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}
