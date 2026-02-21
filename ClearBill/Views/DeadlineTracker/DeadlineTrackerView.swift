import SwiftUI
import SwiftData

struct DeadlineTrackerView: View {
    @Query(sort: \Bill.createdAt, order: .reverse) private var bills: [Bill]
    @Environment(\.modelContext) private var modelContext

    private var billsWithDueDate: [Bill] {
        bills.filter { $0.dueDate != nil }.sorted { ($0.dueDate ?? .distantFuture) < ($1.dueDate ?? .distantFuture) }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if billsWithDueDate.isEmpty {
                    emptyState
                } else {
                    ForEach(billsWithDueDate, id: \.id) { bill in
                        deadlineCard(bill: bill)
                    }
                }
                rightsSection
            }
            .padding()
        }
        .navigationTitle("Payment Deadlines")
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "calendar").font(.system(size: 40)).foregroundStyle(ClearBillTheme.slateGray)
            Text("No due dates tracked").font(.headline)
            Text("Add due dates to your bills to track them here.").font(.callout).foregroundStyle(.secondary)
        }
        .padding(40)
    }

    private func deadlineCard(bill: Bill) -> some View {
        let days = Calendar.current.dateComponents([.day], from: Date(), to: bill.dueDate!).day ?? 0
        let color: Color = days < 0 ? ClearBillTheme.alertCoral : days < 14 ? ClearBillTheme.warningAmber : ClearBillTheme.savingsGreen
        let statusText = days < 0 ? "\(abs(days)) days overdue" : days == 0 ? "Due today" : "\(days) days remaining"

        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Circle().fill(color).frame(width: 12, height: 12)
                Text(bill.providerName).font(.headline)
                Spacer()
                Text(bill.status.rawValue)
                    .font(.caption.bold())
                    .padding(.horizontal, 8).padding(.vertical, 2)
                    .background(color.opacity(0.15))
                    .clipShape(Capsule())
            }
            HStack {
                Text("$\(String(format: "%.2f", bill.patientResponsibility))").font(.title3.bold())
                Spacer()
                VStack(alignment: .trailing) {
                    Text(bill.dueDate!, style: .date).font(.subheadline)
                    Text(statusText).font(.caption.bold()).foregroundStyle(color)
                }
            }
            HStack(spacing: 12) {
                Button("Mark Paid") {
                    bill.status = .paid
                    bill.updatedAt = Date()
                }
                .font(.caption).buttonStyle(.bordered).tint(ClearBillTheme.savingsGreen)

                Button("Disputed") {
                    bill.status = .disputed
                    bill.updatedAt = Date()
                }
                .font(.caption).buttonStyle(.bordered).tint(ClearBillTheme.warningAmber)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 4)
    }

    private var rightsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Know Your Rights").font(.headline)
            DisclosureGroup("How long can a provider wait to bill me?") { Text("Usually 1-2 years, varies by state.").font(.callout) }
            DisclosureGroup("How long do I have to pay?") { Text("Typically 30-60 days before late fees.").font(.callout) }
            DisclosureGroup("When can it go to collections?") { Text("Usually 90-180 days after first bill.").font(.callout) }
            DisclosureGroup("Can I dispute after paying?") { Text("Yes, within your state's statute of limitations.").font(.callout) }
            DisclosureGroup("What about payment plans?") { Text("Cannot go to collections while actively paying (most states).").font(.callout) }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 4)
    }
}
