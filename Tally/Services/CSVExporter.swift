import Foundation
import CoreTransferable
import UniformTypeIdentifiers

struct CSVExportItem: Transferable, Sendable {
    let data: Data

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .commaSeparatedText) { item in
            item.data
        }
        .suggestedFileName("Tally-账目.csv")
    }
}

enum CSVExporter {
    static func data(for transactions: [LedgerTransaction]) -> Data {
        var rows = ["类型,金额,分类,时间,备注"]
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]

        for transaction in transactions.sorted(by: { $0.occurredAt > $1.occurredAt }) {
            let values = [
                transaction.kind == .expense ? "支出" : "收入",
                Money.editingString(cents: transaction.amountInCents),
                transaction.category?.name ?? "未分类",
                formatter.string(from: transaction.occurredAt),
                transaction.note,
            ]
            rows.append(values.map { value in escape(value) }.joined(separator: ","))
        }
        return Data(("\u{FEFF}" + rows.joined(separator: "\r\n")).utf8)
    }

    static func escape(_ value: String) -> String {
        guard value.contains(",") || value.contains("\"") || value.contains("\n") || value.contains("\r") else {
            return value
        }
        return "\"\(value.replacingOccurrences(of: "\"", with: "\"\""))\""
    }
}
