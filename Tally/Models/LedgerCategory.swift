import Foundation
import SwiftData

@Model
final class LedgerCategory {
    @Attribute(.unique) var id: UUID
    var name: String
    var symbolName: String
    var colorName: String
    var kind: TransactionKind
    var isBuiltIn: Bool
    var isUncategorized: Bool
    var sortOrder: Int

    @Relationship(deleteRule: .nullify, inverse: \LedgerTransaction.category)
    var transactions: [LedgerTransaction]

    init(
        id: UUID = UUID(),
        name: String,
        symbolName: String,
        colorName: String,
        kind: TransactionKind,
        isBuiltIn: Bool = false,
        isUncategorized: Bool = false,
        sortOrder: Int
    ) {
        self.id = id
        self.name = name
        self.symbolName = symbolName
        self.colorName = colorName
        self.kind = kind
        self.isBuiltIn = isBuiltIn
        self.isUncategorized = isUncategorized
        self.sortOrder = sortOrder
        self.transactions = []
    }
}
