import SwiftUI
import SwiftData

// M2/m10: Filter enum for dashboard including hasErrors and paid
enum BillFilter: String, CaseIterable {
    case all = "All"
    case new = "New"
    case reviewed = "Reviewed"
    case disputed = "Disputed"
    case resolved = "Resolved"
    case paid = "Paid"
    case hasErrors = "Has Errors"
}

struct DashboardView: View {
    @Query(sort: \Bill.createdAt, order: .reverse) private var bills: [Bill]
    @State private var billFilter: BillFilter = .all
    @State private var sortOption: SortOption = .newest
    @State private var showDeleteConfirm = false
    @State private var billToDelete: Bill?
    @State private var showAddBill = false

    enum SortOption: String, CaseIterable { case newest = "Newest", oldest = "Oldest", highestAmount = "Highest Amount", mostErrors = "Most Errors" }

    private var totalSavings: Double { bills.reduce(0) { $0 + $1.potentialSavings } }
    private var totalErrors: Int { bills.reduce(0) { $0 + $1.errorCount } }

    private var filteredBills: [Bill] {
        var result = bills
        switch billFilter {
        case .all: break
        case .new: result = result.filter { $0.status == .new }
        case .reviewed: result = result.filter { $0.status == .reviewed }
        case .disputed: result = result.filter { $0.status == .disputed }
        case .resolved: result = result.filter { $0.status == .resolved }
        case .paid: result = result.filter { $0.status == .paid }
        case .hasErrors: result = result.filter { $0.errorCount > 0 }
        }
        switch sortOption {
        case .newest: return result.sorted { $0.createdAt > $1.createdAt }
        case .oldest: return result.sorted { $0.createdAt < $1.createdAt }
        case .highestAmount: return result.sorted { $0.totalBilled > $1.totalBilled }
        case .mostErrors: return result.sorted { $0.errorCount > $1.errorCount }
        }
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            ScrollView {
                VStack(spacing: 16) {
                    savingsSummaryCard
                    quickStatsRow
                    filterBar
                    if filteredBills.isEmpty {
                        emptyState
                    } else {
                        billsList
                    }
                }
                .padding()
            }
            .navigationTitle("ClearBill")
            .alert("Delete Bill?", isPresented: $showDeleteConfirm) {
                Button("Delete", role: .destructive) {
                    if let b = billToDelete { deleteBill(b) }
                }
                Button("Cancel", role: .cancel) { }
            }

            // m2: Floating action button
            NavigationLink(destination: AddBillView { }) {
                Image(systemName: "plus")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                    .frame(width: 56, height: 56)
                    .background(ClearBillTheme.trustTeal)
                    .clipShape(Circle())
                    .shadow(color: ClearBillTheme.trustTeal.opacity(0.4), radius: 8, y: 4)
            }
            .padding(.trailing, 20)
            .padding(.bottom, 20)
        }
    }

    private var savingsSummaryCard: some View {
        VStack(spacing: 8) {
            if bills.isEmpty {
                Text("Add your first bill to start finding savings 💰")
                    .font(.headline)
                    .foregroundStyle(.white)
            } else {
                Text("Potential Savings Found")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.8))
                Text("$\(String(format: "%.0f", totalSavings))")
                    .font(.system(size: 42, weight: .black))
                    .foregroundStyle(.white)
                Text("Across \(bills.count) bills with \(totalErrors) errors detected")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.8))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(ClearBillTheme.tealGradient)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var quickStatsRow: some View {
        HStack(spacing: 12) {
            statCard(icon: "📋", label: "Bills", value: "\(bills.count)", color: ClearBillTheme.trustTeal)
            statCard(icon: "⚠️", label: "Errors", value: "\(totalErrors)", color: ClearBillTheme.alertCoral)
            statCard(icon: "💰", label: "Savings", value: "$\(String(format: "%.0f", totalSavings))", color: ClearBillTheme.savingsGreen)
        }
    }

    private func statCard(icon: String, label: String, value: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(icon)
            Text(value).font(.headline.bold()).foregroundStyle(color)
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 4)
    }

    private var filterBar: some View {
        HStack {
            Menu {
                ForEach(BillFilter.allCases, id: \.self) { f in
                    Button(f.rawValue) { billFilter = f }
                }
            } label: {
                Label(billFilter.rawValue, systemImage: "line.3.horizontal.decrease.circle")
                    .font(.subheadline)
            }
            Spacer()
            Menu {
                ForEach(SortOption.allCases, id: \.self) { o in
                    Button(o.rawValue) { sortOption = o }
                }
            } label: {
                Label(sortOption.rawValue, systemImage: "arrow.up.arrow.down")
                    .font(.subheadline)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Text("📋").font(.system(size: 50))
            Text("No bills yet!")
                .font(.title3.bold())
            Text("Add your first medical bill and we'll check it for common errors.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }

    private var billsList: some View {
        LazyVStack(spacing: 12) {
            ForEach(filteredBills, id: \.id) { bill in
                NavigationLink(destination: BillDetailView(bill: bill)) {
                    BillCardView(bill: bill)
                }
                .buttonStyle(.plain)
                .contextMenu {
                    Button("Delete", role: .destructive) {
                        billToDelete = bill
                        showDeleteConfirm = true
                    }
                }
            }
        }
    }

    @Environment(\.modelContext) private var modelContext
    private func deleteBill(_ bill: Bill) {
        modelContext.delete(bill)
    }
}

struct BillCardView: View {
    let bill: Bill

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(bill.providerName).font(.headline)
                Spacer()
                statusPill
            }
            HStack {
                Text(bill.serviceDate, style: .date).font(.caption).foregroundStyle(.secondary)
                Spacer()
                Text("$\(String(format: "%.2f", bill.totalBilled))").font(.title3.bold())
            }
            HStack {
                Text("You owe: $\(String(format: "%.2f", bill.patientResponsibility))").font(.subheadline).foregroundStyle(.secondary)
                Spacer()
                errorBadge
            }
            if let due = bill.dueDate {
                dueDateRow(due)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 4)
    }

    private var statusPill: some View {
        Text(bill.status.rawValue)
            .font(.caption.bold())
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .background(statusColor.opacity(0.15))
            .foregroundStyle(statusColor)
            .clipShape(Capsule())
    }

    private var statusColor: Color {
        switch bill.status {
        case .new: return ClearBillTheme.slateGray
        case .reviewed: return ClearBillTheme.trustTeal
        case .disputed: return ClearBillTheme.warningAmber
        case .resolved, .paid: return ClearBillTheme.savingsGreen
        }
    }

    @ViewBuilder
    private var errorBadge: some View {
        if !bill.errorCheckRun {
            Label("Not checked", systemImage: "clock")
                .font(.caption).foregroundStyle(ClearBillTheme.slateGray)
        } else if bill.errorCount > 0 {
            Label("\(bill.errorCount) errors", systemImage: "exclamationmark.triangle.fill")
                .font(.caption).foregroundStyle(ClearBillTheme.alertCoral)
        } else {
            Label("Looks good", systemImage: "checkmark.circle.fill")
                .font(.caption).foregroundStyle(ClearBillTheme.savingsGreen)
        }
    }

    private func dueDateRow(_ due: Date) -> some View {
        let days = Calendar.current.dateComponents([.day], from: Date(), to: due).day ?? 0
        let color: Color = days < 0 ? ClearBillTheme.alertCoral : days < 14 ? ClearBillTheme.warningAmber : ClearBillTheme.savingsGreen
        return HStack {
            Image(systemName: "calendar")
            Text("Due: \(due, style: .date)")
            if days < 0 { Text("(\(abs(days))d overdue)") }
            else { Text("(\(days)d remaining)") }
        }
        .font(.caption)
        .foregroundStyle(color)
    }
}
