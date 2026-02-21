import SwiftUI
import SwiftData

struct ErrorCheckerView: View {
    @Bindable var bill: Bill
    @Query private var profiles: [UserProfile]
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var detectedErrors: [DetectedError] = []
    @State private var hasRun = false

    var totalSavings: Double { detectedErrors.reduce(0) { $0 + $1.potentialSavings } }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if !hasRun {
                    runCheckPrompt
                } else if detectedErrors.isEmpty {
                    cleanBillView
                } else {
                    summaryCard
                    errorsList
                    disclaimer
                }
            }
            .padding()
        }
        .navigationTitle("Error Checker")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Done") { dismiss() }
            }
        }
    }

    private var runCheckPrompt: some View {
        VStack(spacing: 20) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 50))
                .foregroundStyle(ClearBillTheme.trustTeal)
            Text("Ready to Check for Errors")
                .font(.title2.bold())
            Text("We'll check your bill for duplicate charges, unbundling, overpriced items, quantity errors, and balance billing.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Button("Run Error Check") {
                runCheck()
            }
            .buttonStyle(.borderedProminent)
            .tint(ClearBillTheme.trustTeal)
            .controlSize(.large)
        }
        .padding(32)
    }

    private var cleanBillView: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 60))
                .foregroundStyle(ClearBillTheme.savingsGreen)
            Text("No common errors detected!")
                .font(.title2.bold())
            Text("Your bill looks clean. Remember, this checks for common patterns — if something still seems off, trust your instincts.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
        }
        .padding(32)
    }

    private var summaryCard: some View {
        VStack(spacing: 8) {
            Text("We found \(detectedErrors.count) potential error\(detectedErrors.count == 1 ? "" : "s")")
                .font(.headline)
                .foregroundStyle(.white)
            Text("worth up to $\(String(format: "%.0f", totalSavings))")
                .font(.system(size: 36, weight: .black))
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(ClearBillTheme.alertCoral.opacity(0.9))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var errorsList: some View {
        LazyVStack(spacing: 12) {
            ForEach(Array(detectedErrors.enumerated()), id: \.offset) { _, error in
                ErrorCardView(error: error)
            }
        }
    }

    private var disclaimer: some View {
        Text("These are potential errors based on common billing patterns. Always verify with your provider.")
            .font(.caption)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
            .padding()
    }

    private func runCheck() {
        let profile = profiles.first
        detectedErrors = ErrorCheckerService.checkBill(bill, profile: profile)

        // Clear old errors
        for error in bill.errors {
            modelContext.delete(error)
        }

        // Save new errors
        for detected in detectedErrors {
            let billError = BillError(
                errorType: detected.errorType,
                title: detected.title,
                description: detected.description,
                potentialSavings: detected.potentialSavings,
                relatedCptCodes: detected.relatedCptCodes,
                lineItemId: detected.lineItemId
            )
            billError.bill = bill
            modelContext.insert(billError)
        }

        bill.errorCheckRun = true
        bill.status = .reviewed
        bill.updatedAt = Date()
        hasRun = true
    }
}

struct ErrorCardView: View {
    let error: DetectedError
    @State private var isExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: error.errorType.icon)
                    .foregroundStyle(ClearBillTheme.alertCoral)
                Text(error.title)
                    .font(.subheadline.bold())
                Spacer()
                Text("$\(String(format: "%.0f", error.potentialSavings))")
                    .font(.subheadline.bold())
                    .foregroundStyle(ClearBillTheme.savingsGreen)
            }

            Text(error.errorType.rawValue)
                .font(.caption)
                .padding(.horizontal, 8)
                .padding(.vertical, 2)
                .background(ClearBillTheme.alertCoral.opacity(0.1))
                .foregroundStyle(ClearBillTheme.alertCoral)
                .clipShape(Capsule())

            if isExpanded {
                Text(error.description)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if !error.relatedCptCodes.isEmpty {
                    Text("Related CPT codes: \(error.relatedCptCodes.joined(separator: ", "))")
                        .font(.caption.monospaced())
                        .foregroundStyle(ClearBillTheme.trustTeal)
                }
            }

            Button(isExpanded ? "Show less" : "Learn more") {
                withAnimation { isExpanded.toggle() }
            }
            .font(.caption)
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 4)
    }
}
