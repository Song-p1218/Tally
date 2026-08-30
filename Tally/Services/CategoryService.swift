import Foundation
import SwiftData

enum CategoryService {
    @MainActor
    static func delete(
        _ category: LedgerCategory,
        from categories: [LedgerCategory],
        in context: ModelContext
    ) throws {
        guard !category.isBuiltIn,
              let uncategorized = categories.first(where: {
                  $0.kind == category.kind && $0.isUncategorized
              }) else { return }

        for transaction in category.transactions {
            transaction.category = uncategorized
            transaction.updatedAt = .now
        }
        context.delete(category)
        try context.save()
    }
}
