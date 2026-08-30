import Foundation

struct LedgerSummary: Equatable, Sendable {
    let incomeInCents: Int64
    let expenseInCents: Int64

    var balanceInCents: Int64 { incomeInCents - expenseInCents }
}

enum LedgerAnalytics {
    static func summary(for transactions: [LedgerTransaction]) -> LedgerSummary {
        var income: Int64 = 0
        var expense: Int64 = 0
        for transaction in transactions {
            switch transaction.kind {
            case .income: income += transaction.amountInCents
            case .expense: expense += transaction.amountInCents
            }
        }
        return LedgerSummary(incomeInCents: income, expenseInCents: expense)
    }

    static func transactions(
        _ transactions: [LedgerTransaction],
        in month: Date,
        kind: TransactionKind?,
        categoryID: UUID?,
        calendar: Calendar = .current
    ) -> [LedgerTransaction] {
        guard let interval = calendar.dateInterval(of: .month, for: month) else { return [] }
        return transactions.filter { transaction in
            interval.contains(transaction.occurredAt)
                && (kind == nil || transaction.kind == kind)
                && (categoryID == nil || transaction.category?.id == categoryID)
        }
    }

    static func groupedByDay(
        _ transactions: [LedgerTransaction],
        calendar: Calendar = .current
    ) -> [(date: Date, transactions: [LedgerTransaction])] {
        let groups = Dictionary(grouping: transactions) { calendar.startOfDay(for: $0.occurredAt) }
        return groups.keys.sorted(by: >).map { date in
            (date, groups[date, default: []].sorted { $0.occurredAt > $1.occurredAt })
        }
    }
}
