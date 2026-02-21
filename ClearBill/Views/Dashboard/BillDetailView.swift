import SwiftUI
import SwiftData

struct BillDetailView: View {
    @Bindable var bill: Bill
    @Query private var profiles: [UserProfile]
    @Environment(\.modelContext) private var modelContext
    @State private var showErrorChecker = false
    @State private var showEOBComparison = false
    @State private var showDisputeLetter = false
    @State private var showFairPrice = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                infoSection
                amountsSection
                lineItemsSection
                actionsSection
                if !bill.errors.isEmpty { errorsSection }
                if let notes = bill.notes, !notes.isEmpty { notesSection(notes) }
            }
            .padding()
        }
        .navigationTitle(bill.providerName)
        .navigationBarTitleDisplayMode(.large)
        .sheet(isPresented: $showErrorChecker) {
            NavigationStack { ErrorCheckerView(bill: bill) }
        }
        .sheet(isPresented: $showEOBComparison) {
            NavigationStack { EOBComparisonView(bill: bill) }
        }
        .sheet(isPresented: $showDisputeLetter) {
            NavigationStack { DisputeLetterView(bill: bill) }
        }
        .sheet(isPresented: $showFairPrice) {
            NavigationStack { FairPriceLookupView(bill: bill) }
        }
    }

    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            DetailRow(label: "Provider Type", value: bill.providerType.rawValue)
            if let facility = bill.facilityName { DetailRow(label: "Facility", value: facility) }
            DetailRow(label: "Service Date", value: bill.serviceDate.formatted(date: .abbreviated, time: .omitted))
            DetailRow(label: "Bill Date", value: bill.billDate.formatted(date: .abbreviated, time: .omitted))
            if let num = bill.billNumber { DetailRow(label: "Bill #", value: num) }
            DetailRow(label: "Network", value: bill.networkStatus.rawValue)
            DetailRow(label: "Status", value: bill.status.rawValue)
            if !bill.tags.isEmpty {
                HStack {
                    Text("Tags:").font(.subheadline).foregroundStyle(.secondary)
                    ForEach(bill.tags, id: \.self) { tag in
                        Text(tag).font(.caption).padding(.horizontal, 8).padding(.vertical, 2)
                            .background(ClearBillTheme.softTeal)
                            .clipShape(Capsule())
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 4)
    }

    private var amountsSection: some View {
        VStack(spacing: 8) {
            AmountRow(label: "Total Billed", amount: bill.totalBilled)
            if bill.insuranceAdjustment > 0 { AmountRow(label: "Insurance Adjustment", amount: -bill.insuranceAdjustment, color: ClearBillTheme.savingsGreen) }
            if bill.insurancePaid > 0 { AmountRow(label: "Insurance Paid", amount: -bill.insurancePaid, color: ClearBillTheme.savingsGreen) }
            Divider()
            AmountRow(label: "Your Responsibility", amount: bill.patientResponsibility, isTotal: true)
            if let due = bill.dueDate {
                HStack {
                    Image(systemName: "calendar").foregroundStyle(ClearBillTheme.warningAmber)
                    Text("Due: \(due, style: .date)").font(.subheadline)
                    Spacer()
                    // M8: Schedule reminders button
                    Button {
                        NotificationService.requestPermission()
                        for daysBefore in [30, 14, 7, 3, 1] {
                            NotificationService.scheduleBillReminder(
                                billId: bill.id,
                                providerName: bill.providerName,
                                amount: bill.patientResponsibility,
                                dueDate: due,
                                daysBefore: daysBefore
                            )
                        }
                    } label: {
                        Label("Set Reminders", systemImage: "bell.badge")
                            .font(.caption)
                    }
                    .buttonStyle(.bordered)
                    .tint(ClearBillTheme.warningAmber)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 4)
    }

    private var lineItemsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Line Items (\(bill.lineItems.count))").font(.headline)
            if bill.lineItems.isEmpty {
                Text("No line items added").font(.subheadline).foregroundStyle(.secondary)
            } else {
                ForEach(bill.lineItems.sorted { $0.sortOrder < $1.sortOrder }, id: \.id) { item in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            if let code = item.cptCode { Text(code).font(.caption.monospaced()).foregroundStyle(ClearBillTheme.trustTeal) }
                            Text(item.itemDescription).font(.subheadline)
                            Spacer()
                            Text("$\(String(format: "%.2f", item.totalCharge))").font(.subheadline.bold())
                        }
                        if item.quantity > 1 {
                            Text("Qty: \(item.quantity) × $\(String(format: "%.2f", item.unitCharge))").font(.caption).foregroundStyle(.secondary)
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

    private var actionsSection: some View {
        VStack(spacing: 10) {
            actionButton(title: "Check for Errors", icon: "magnifyingglass", color: ClearBillTheme.trustTeal) { showErrorChecker = true }
            actionButton(title: "Compare Fair Prices", icon: "chart.bar", color: ClearBillTheme.savingsGreen) { showFairPrice = true }
            actionButton(title: "Compare with EOB", icon: "doc.on.doc", color: ClearBillTheme.warmGold) { showEOBComparison = true }
            actionButton(title: "Generate Dispute Letter", icon: "envelope", color: ClearBillTheme.alertCoral) { showDisputeLetter = true }
        }
    }

    private func actionButton(title: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .frame(maxWidth: .infinity)
                .padding(12)
                .background(color.opacity(0.1))
                .foregroundStyle(color)
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }

    private var errorsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(ClearBillTheme.alertCoral)
                Text("\(bill.errors.count) Errors Found").font(.headline)
                Spacer()
                Text("$\(String(format: "%.0f", bill.potentialSavings)) potential savings").font(.subheadline).foregroundStyle(ClearBillTheme.savingsGreen)
            }
            ForEach(bill.errors, id: \.id) { error in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Image(systemName: error.errorType.icon)
                        Text(error.title).font(.subheadline.bold())
                    }
                    .foregroundStyle(ClearBillTheme.alertCoral)
                    Text(error.errorDescription).font(.caption).foregroundStyle(.secondary)
                    Text("Potential savings: $\(String(format: "%.2f", error.potentialSavings))").font(.caption.bold()).foregroundStyle(ClearBillTheme.savingsGreen)
                }
                .padding(10)
                .background(ClearBillTheme.alertCoral.opacity(0.05))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 4)
    }

    private func notesSection(_ notes: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Notes").font(.headline)
            Text(notes).font(.body).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 4)
    }
}

struct DetailRow: View {
    let label: String
    let value: String
    var body: some View {
        HStack {
            Text(label).font(.subheadline).foregroundStyle(.secondary)
            Spacer()
            Text(value).font(.subheadline)
        }
    }
}

struct AmountRow: View {
    let label: String
    let amount: Double
    var color: Color = .primary
    var isTotal: Bool = false
    var body: some View {
        HStack {
            Text(label).font(isTotal ? .headline : .subheadline)
            Spacer()
            Text("$\(String(format: "%.2f", abs(amount)))").font(isTotal ? .title2.bold() : .subheadline).foregroundStyle(color)
        }
    }
}
