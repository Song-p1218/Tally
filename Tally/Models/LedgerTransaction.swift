import Foundation
import SwiftData

@Model
final class LedgerTransaction {
    @Attribute(.unique) var id: UUID
    var kind: TransactionKind
    var amountInCents: Int64
    var occurredAt: Date
    var note: String
    var createdAt: Date
    var updatedAt: Date
    var category: LedgerCategory?

    init(
        id: UUID = UUID(),
        kind: TransactionKind,
        amountInCents: Int64,
        occurredAt: Date = .now,
        note: String = "",
        category: LedgerCategory? = nil,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.kind = kind
        self.amountInCents = amountInCents
        self.occurredAt = occurredAt
        self.note = note
        self.category = category
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
