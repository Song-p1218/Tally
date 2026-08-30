import Foundation
import SwiftData

enum DefaultCategorySeeder {
    struct Definition: Sendable {
        let name: String
        let symbol: String
        let color: String
        let kind: TransactionKind
        let isUncategorized: Bool
    }

    static let definitions: [Definition] = [
        .init(name: "未分类", symbol: "questionmark.circle", color: "gray", kind: .expense, isUncategorized: true),
        .init(name: "餐饮", symbol: "fork.knife", color: "orange", kind: .expense, isUncategorized: false),
        .init(name: "交通", symbol: "car.fill", color: "blue", kind: .expense, isUncategorized: false),
        .init(name: "购物", symbol: "bag.fill", color: "pink", kind: .expense, isUncategorized: false),
        .init(name: "居住", symbol: "house.fill", color: "indigo", kind: .expense, isUncategorized: false),
        .init(name: "娱乐", symbol: "gamecontroller.fill", color: "purple", kind: .expense, isUncategorized: false),
        .init(name: "医疗", symbol: "cross.case.fill", color: "red", kind: .expense, isUncategorized: false),
        .init(name: "教育", symbol: "book.fill", color: "teal", kind: .expense, isUncategorized: false),
        .init(name: "其他", symbol: "ellipsis.circle", color: "gray", kind: .expense, isUncategorized: false),
        .init(name: "未分类", symbol: "questionmark.circle", color: "gray", kind: .income, isUncategorized: true),
        .init(name: "工资", symbol: "banknote.fill", color: "green", kind: .income, isUncategorized: false),
        .init(name: "奖金", symbol: "trophy.fill", color: "yellow", kind: .income, isUncategorized: false),
        .init(name: "兼职", symbol: "briefcase.fill", color: "blue", kind: .income, isUncategorized: false),
        .init(name: "理财", symbol: "chart.line.uptrend.xyaxis", color: "mint", kind: .income, isUncategorized: false),
        .init(name: "红包", symbol: "gift.fill", color: "red", kind: .income, isUncategorized: false),
        .init(name: "其他", symbol: "ellipsis.circle", color: "gray", kind: .income, isUncategorized: false),
    ]

    @MainActor
    static func seedIfNeeded(in context: ModelContext) throws {
        let existingCount = try context.fetchCount(FetchDescriptor<LedgerCategory>())
        guard existingCount == 0 else { return }

        for (index, definition) in definitions.enumerated() {
            context.insert(LedgerCategory(
                name: definition.name,
                symbolName: definition.symbol,
                colorName: definition.color,
                kind: definition.kind,
                isBuiltIn: true,
                isUncategorized: definition.isUncategorized,
                sortOrder: index
            ))
        }
        try context.save()
    }
}
