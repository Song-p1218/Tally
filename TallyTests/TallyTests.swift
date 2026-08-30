import Foundation
import SwiftData
import Testing
@testable import Tally

struct MoneyTests {
    @Test func rejectsInvalidAmounts() {
        #expect(throws: MoneyValidationError.empty) { try Money.cents(from: "") }
        #expect(throws: MoneyValidationError.mustBePositive) { try Money.cents(from: "0") }
        #expect(throws: MoneyValidationError.invalidFormat) { try Money.cents(from: "-1") }
        #expect(throws: MoneyValidationError.invalidFormat) { try Money.cents(from: "1.234") }
    }

    @Test func convertsAmountsExactly() throws {
        #expect(try Money.cents(from: "12") == 1_200)
        #expect(try Money.cents(from: "12.30") == 1_230)
        #expect(try Money.cents(from: "0.01") == 1)
        #expect(Money.decimal(cents: 1_230) == Decimal(string: "12.3"))
    }
}

@MainActor
struct PersistenceTests {
    @Test func seedsCategoriesOnlyOnce() throws {
        let container = try makeContainer()
        let context = container.mainContext
        try DefaultCategorySeeder.seedIfNeeded(in: context)
        let firstCount = try context.fetchCount(FetchDescriptor<LedgerCategory>())
        try DefaultCategorySeeder.seedIfNeeded(in: context)
        let secondCount = try context.fetchCount(FetchDescriptor<LedgerCategory>())
        #expect(firstCount == DefaultCategorySeeder.definitions.count)
        #expect(secondCount == firstCount)
    }

    @Test func deletingCategoryMovesTransactionsToUncategorized() throws {
        let container = try makeContainer()
        let context = container.mainContext
        try DefaultCategorySeeder.seedIfNeeded(in: context)
        let categories = try context.fetch(FetchDescriptor<LedgerCategory>())
        let uncategorized = try #require(categories.first { $0.kind == .expense && $0.isUncategorized })
        let custom = LedgerCategory(name: "咖啡", symbolName: "cup.and.saucer.fill", colorName: "brown", kind: .expense, sortOrder: 100)
        let transaction = LedgerTransaction(kind: .expense, amountInCents: 2_500, category: custom)
        context.insert(custom)
        context.insert(transaction)
        try context.save()

        try CategoryService.delete(custom, from: categories + [custom], in: context)

        #expect(transaction.category?.id == uncategorized.id)
        #expect(try context.fetchCount(FetchDescriptor<LedgerTransaction>()) == 1)
    }

    private func makeContainer() throws -> ModelContainer {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        return try ModelContainer(
            for: LedgerTransaction.self,
            LedgerCategory.self,
            configurations: configuration
        )
    }
}

@MainActor
struct AnalyticsTests {
    @Test func calculatesSummaryAndFilters() throws {
        let calendar = Calendar(identifier: .gregorian)
        let august = try #require(calendar.date(from: DateComponents(year: 2026, month: 8, day: 10)))
        let october = try #require(calendar.date(from: DateComponents(year: 2026, month: 10, day: 1)))
        let food = LedgerCategory(name: "餐饮", symbolName: "fork.knife", colorName: "orange", kind: .expense, sortOrder: 1)
        let transactions = [
            LedgerTransaction(kind: .expense, amountInCents: 2_000, occurredAt: august, category: food),
            LedgerTransaction(kind: .income, amountInCents: 10_000, occurredAt: august),
            LedgerTransaction(kind: .expense, amountInCents: 500, occurredAt: october),
        ]

        let augustTransactions = LedgerAnalytics.transactions(transactions, in: august, kind: nil, categoryID: nil, calendar: calendar)
        let summary = LedgerAnalytics.summary(for: augustTransactions)
        #expect(augustTransactions.count == 2)
        #expect(summary.incomeInCents == 10_000)
        #expect(summary.expenseInCents == 2_000)
        #expect(summary.balanceInCents == 8_000)

        let expenseOnly = LedgerAnalytics.transactions(transactions, in: august, kind: .expense, categoryID: food.id, calendar: calendar)
        #expect(expenseOnly.count == 1)
        #expect(LedgerAnalytics.groupedByDay(augustTransactions, calendar: calendar).count == 1)
    }
}

@MainActor
struct CSVExporterTests {
    @Test func escapesSpecialCharactersAndKeepsChinese() throws {
        let category = LedgerCategory(name: "餐饮,咖啡", symbolName: "cup.and.saucer", colorName: "orange", kind: .expense, sortOrder: 1)
        let transaction = LedgerTransaction(kind: .expense, amountInCents: 1_234, note: "他说\"好\"\n第二行", category: category)
        let data = CSVExporter.data(for: [transaction])
        let csv = try #require(String(data: data, encoding: .utf8))

        #expect(data.starts(with: [0xEF, 0xBB, 0xBF]))
        #expect(csv.hasPrefix("类型,金额,分类,时间,备注"))
        #expect(csv.contains("12.34"))
        #expect(csv.contains("\"餐饮,咖啡\""))
        #expect(csv.contains("\"他说\"\"好\"\"\n第二行\""))
    }
}
