import Foundation

enum TransactionKind: String, Codable, CaseIterable, Identifiable, Sendable {
    case expense
    case income

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .expense: "支出"
        case .income: "收入"
        }
    }

    var sign: Int64 {
        switch self {
        case .expense: -1
        case .income: 1
        }
    }
}
