import SwiftUI
import SwiftData
import Charts

struct SavingsDashboardView: View {
    @Query(sort: \SavingsEntry.date, order: .reverse) private var entries: [SavingsEntry]
    @Query(sort: \Bill.createdAt) private var bills: [Bill]
    @Environment(\.modelContext) private var modelContext

    @State private var showAddEntry = false
    @State private var manualProvider = ""
    @State private var manualOriginal = ""
    @State private var manualFinal = ""
    @State private var manualType: SavingsType = .other
    @State private var manualNotes = ""

    private var totalSavings: Double { entries.reduce(0) { $0 + $1.savingsAmount } }
    private var errorSavings: Double { entries.filter { $0.savingsType == .errorCorrection }.reduce(0) { $0 + $1.savingsAmount } }
    private var negotiationSavings: Double { entries.filter { $0.savingsType == .negotiation }.reduce(0) { $0 + $1.savingsAmount } }
    private var charitySavings: Double { entries.filter { $0.savingsType == .charityCare }.reduce(0) { $0 + $1.savingsAmount } }

    // M7: Monthly savings data
    private var monthlySavings: [(month: String, amount: Double)] {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM yy"
        var grouped: [String: Double] = [:]
        var monthDates: [String: Date] = [:]
        for entry in entries {
            let key = formatter.string(from: entry.date)
            grouped[key, default: 0] += entry.savingsAmount
            monthDates[key] = entry.date
        }
        return grouped.sorted { (monthDates[$0.key] ?? .distantPast) < (monthDates[$1.key] ?? .distantPast) }
            .map { (month: $0.key, amount: $0.value) }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                heroCard
                // M7: Monthly savings chart
                if !monthlySavings.isEmpty {
                    monthlySavingsChart
                }
                breakdownSection
                milestoneSection
                savingsLog
            }
            .padding()
        }
        .navigationTitle("Savings")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showAddEntry = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $showAddEntry) { addEntrySheet }
    }

    private var heroCard: some View {
        VStack(spacing: 8) {
            Text("Total Savings").font(.subheadline).foregroundStyle(.white.opacity(0.8))
            Text("$\(String(format: "%.0f", totalSavings))").font(.system(size: 48, weight: .black)).foregroundStyle(.white)
            Text("from \(bills.count) bills reviewed").font(.caption).foregroundStyle(.white.opacity(0.8))
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(ClearBillTheme.greenGradient)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // M7: Monthly savings chart view
    private var monthlySavingsChart: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Monthly Savings").font(.headline)
            Chart(monthlySavings, id: \.month) { item in
                BarMark(
                    x: .value("Month", item.month),
                    y: .value("Savings", item.amount)
                )
                .foregroundStyle(ClearBillTheme.savingsGreen.gradient)
                .cornerRadius(4)
            }
            .frame(height: 200)
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisValueLabel {
                        if let v = value.as(Double.self) {
                            Text("$\(String(format: "%.0f", v))")
                                .font(.caption2)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 4)
    }

    private var breakdownSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Breakdown").font(.headline)
            breakdownRow(label: "Errors Corrected", amount: errorSavings, color: ClearBillTheme.alertCoral)
            breakdownRow(label: "Negotiated", amount: negotiationSavings, color: ClearBillTheme.trustTeal)
            breakdownRow(label: "Charity Care", amount: charitySavings, color: ClearBillTheme.savingsGreen)
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 4)
    }

    private func breakdownRow(label: String, amount: Double, color: Color) -> some View {
        HStack {
            Circle().fill(color).frame(width: 10, height: 10)
            Text(label).font(.subheadline)
            Spacer()
            Text("$\(String(format: "%.0f", amount))").font(.subheadline.bold())
        }
    }

    private var milestoneSection: some View {
        let milestones: [(Double, String)] = [
            (100, "🎉 $100 saved! You're a bill-checking pro!"),
            (500, "🏆 $500 saved! That's a car payment!"),
            (1000, "🌟 $1,000 saved! ClearBill is paying for itself!"),
            (5000, "🔥 $5,000 saved! You should teach a class on this!"),
        ]
        let achieved = milestones.filter { totalSavings >= $0.0 }
        if achieved.isEmpty { return AnyView(EmptyView()) }
        return AnyView(
            VStack(alignment: .leading, spacing: 8) {
                Text("Milestones").font(.headline)
                ForEach(achieved, id: \.0) { m in
                    Text(m.1).font(.callout).padding(8).frame(maxWidth: .infinity, alignment: .leading)
                        .background(ClearBillTheme.warmGold.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
            .padding()
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.05), radius: 4)
        )
    }

    private var savingsLog: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Savings Log").font(.headline)
            if entries.isEmpty {
                Text("No savings recorded yet").font(.callout).foregroundStyle(.secondary)
            } else {
                ForEach(entries, id: \.id) { entry in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(entry.providerName).font(.subheadline.bold())
                            Text(entry.savingsType.rawValue).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        VStack(alignment: .trailing) {
                            Text("$\(String(format: "%.0f", entry.savingsAmount))").font(.subheadline.bold()).foregroundStyle(ClearBillTheme.savingsGreen)
                            Text(entry.date, style: .date).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                    Divider()
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 4)
    }

    private var addEntrySheet: some View {
        NavigationStack {
            Form {
                TextField("Provider", text: $manualProvider)
                HStack { Text("$"); TextField("Original Amount", text: $manualOriginal).keyboardType(.decimalPad) }
                HStack { Text("$"); TextField("Final Amount", text: $manualFinal).keyboardType(.decimalPad) }
                Picker("Type", selection: $manualType) { ForEach(SavingsType.allCases) { Text($0.rawValue).tag($0) } }
                TextField("Notes", text: $manualNotes)
                Button("Save") {
                    let entry = SavingsEntry(
                        providerName: manualProvider,
                        originalAmount: Double(manualOriginal) ?? 0,
                        finalAmount: Double(manualFinal) ?? 0,
                        savingsType: manualType,
                        notes: manualNotes.isEmpty ? nil : manualNotes
                    )
                    modelContext.insert(entry)
                    showAddEntry = false
                    manualProvider = ""; manualOriginal = ""; manualFinal = ""; manualNotes = ""
                }
                .disabled(manualProvider.isEmpty)
            }
            .navigationTitle("Add Savings")
            .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Cancel") { showAddEntry = false } } }
        }
    }
}
