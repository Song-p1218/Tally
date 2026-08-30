import Foundation

enum MoneyValidationError: LocalizedError, Equatable {
    case empty
    case invalidFormat
    case mustBePositive
    case tooLarge

    var errorDescription: String? {
        switch self {
        case .empty: "请输入金额"
        case .invalidFormat: "金额最多保留两位小数"
        case .mustBePositive: "金额必须大于 0"
        case .tooLarge: "金额超出支持范围"
        }
    }
}

enum Money {
    static func cents(from input: String) throws -> Int64 {
        let value = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { throw MoneyValidationError.empty }
        guard value.range(of: #"^\d+(\.\d{0,2})?$"#, options: .regularExpression) != nil else {
            throw MoneyValidationError.invalidFormat
        }
        guard let decimal = Decimal(string: value, locale: Locale(identifier: "en_US_POSIX")) else {
            throw MoneyValidationError.invalidFormat
        }
        guard decimal > 0 else { throw MoneyValidationError.mustBePositive }

        let centsNumber = NSDecimalNumber(decimal: decimal * 100)
        guard centsNumber != .notANumber,
              centsNumber.compare(NSDecimalNumber(value: Int64.max)) != .orderedDescending else {
            throw MoneyValidationError.tooLarge
        }
        return centsNumber.int64Value
    }

    static func decimal(cents: Int64) -> Decimal {
        Decimal(cents) / 100
    }

    static func editingString(cents: Int64) -> String {
        let decimal = decimal(cents: cents)
        return decimal.formatted(.number.precision(.fractionLength(0...2)).locale(Locale(identifier: "en_US_POSIX")))
    }
}
