import SwiftUI

struct CalendarHistory: View {
    let month: Date
    @Binding var selectedDay: Date
    let transactions: [LedgerTransaction]
    let edit: (LedgerTransaction) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                MonthGrid(month: month, selectedDay: $selectedDay, transactions: transactions)
                SelectedDaySection(
                    date: selectedDay,
                    transactions: selectedTransactions,
                    edit: edit
                )
            }
            .padding()
        }
        .onChange(of: month) { _, newValue in
            selectedDay = newValue
        }
    }

    private var selectedTransactions: [LedgerTransaction] {
        transactions.filter { Calendar.current.isDate($0.occurredAt, inSameDayAs: selectedDay) }
    }
}

private struct MonthGrid: View {
    let month: Date
    @Binding var selectedDay: Date
    let transactions: [LedgerTransaction]

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)

    var body: some View {
        VStack(spacing: 10) {
            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(Calendar.current.veryShortWeekdaySymbols, id: \.self) { weekday in
                    Text(weekday).font(.caption2).foregroundStyle(.secondary)
                }
                ForEach(days) { day in
                    CalendarDayCell(
                        day: day,
                        isSelected: day.date.map { Calendar.current.isDate($0, inSameDayAs: selectedDay) } ?? false,
                        hasTransactions: day.date.map(hasTransactions) ?? false,
                        select: { if let date = day.date { selectedDay = date } }
                    )
                }
            }
        }
        .padding(14)
        .glassEffect(.regular, in: .rect(cornerRadius: 24))
    }

    private var days: [CalendarDay] {
        let calendar = Calendar.current
        guard let interval = calendar.dateInterval(of: .month, for: month),
              let dayRange = calendar.range(of: .day, in: .month, for: month) else { return [] }
        let firstWeekday = calendar.component(.weekday, from: interval.start)
        let leading = (firstWeekday - calendar.firstWeekday + 7) % 7
        var result = (0..<leading).map { CalendarDay(id: "leading-\($0)", date: nil) }
        result += dayRange.compactMap { day in
            guard let date = calendar.date(bySetting: .day, value: day, of: interval.start) else { return nil }
            return CalendarDay(id: date.ISO8601Format(), date: date)
        }
        return result
    }

    private func hasTransactions(on date: Date) -> Bool {
        transactions.contains { Calendar.current.isDate($0.occurredAt, inSameDayAs: date) }
    }
}

private struct CalendarDay: Identifiable {
    let id: String
    let date: Date?
}

private struct CalendarDayCell: View {
    let day: CalendarDay
    let isSelected: Bool
    let hasTransactions: Bool
    let select: () -> Void

    var body: some View {
        Button(action: select) {
            VStack(spacing: 3) {
                Text(day.date.map { String(Calendar.current.component(.day, from: $0)) } ?? " ")
                    .font(.subheadline.monospacedDigit())
                Circle()
                    .fill(hasTransactions ? Color.accentColor : .clear)
                    .frame(width: 4, height: 4)
            }
            .frame(maxWidth: .infinity, minHeight: 42)
            .background(isSelected ? Color.accentColor.opacity(0.18) : .clear, in: RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .disabled(day.date == nil)
    }
}

private struct SelectedDaySection: View {
    let date: Date
    let transactions: [LedgerTransaction]
    let edit: (LedgerTransaction) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(date, format: .dateTime.month().day().weekday(.wide))
                .font(.headline)
            if transactions.isEmpty {
                Text("当天没有账目")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, minHeight: 80)
            } else {
                ForEach(transactions) { transaction in
                    TransactionRow(transaction: transaction)
                        .padding(12)
                        .background(.background.secondary, in: RoundedRectangle(cornerRadius: 16))
                        .onTapGesture { edit(transaction) }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
