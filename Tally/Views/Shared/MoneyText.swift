import SwiftUI

struct MoneyText: View {
    let cents: Int64
    var showSign = false

    var body: some View {
        Text(Money.decimal(cents: cents), format: .currency(code: "CNY"))
            .contentTransition(.numericText())
            .accessibilityLabel(accessibilityText)
    }

    private var accessibilityText: String {
        let prefix = showSign && cents > 0 ? "正" : ""
        return "\(prefix)\(Money.editingString(cents: cents))元"
    }
}
