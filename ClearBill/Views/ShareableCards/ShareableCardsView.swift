import SwiftUI
import SwiftData

struct ShareableCardsView: View {
    @Query private var savingsEntries: [SavingsEntry]
    @Query private var bills: [Bill]

    private var totalSavings: Double { savingsEntries.reduce(0) { $0 + $1.savingsAmount } }
    private var totalErrors: Int { bills.reduce(0) { $0 + $1.errorCount } }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("Share Your Wins").font(.headline)
                Text("Tap a card to share it").font(.caption).foregroundStyle(.secondary)

                savingsCard
                didYouKnowCard
                billCheckedCard
            }
            .padding()
        }
        .navigationTitle("Shareable Cards")
    }

    private var savingsCard: some View {
        let card = VStack(spacing: 12) {
            Text("I Saved").font(.headline).foregroundStyle(.white.opacity(0.8))
            Text("$\(String(format: "%.0f", totalSavings))").font(.system(size: 48, weight: .black)).foregroundStyle(.white)
            Text("on my medical bills").font(.subheadline).foregroundStyle(.white.opacity(0.8))
            Divider().background(.white.opacity(0.3))
            Text("ClearBill — Medical Bill Error Detector").font(.caption).foregroundStyle(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding(32)
        .background(ClearBillTheme.tealGradient)
        .clipShape(RoundedRectangle(cornerRadius: 20))

        return ShareLink(item: "I saved $\(String(format: "%.0f", totalSavings)) on my medical bills using ClearBill! Check your bills for errors too.") {
            card
        }
    }

    private var didYouKnowCard: some View {
        let card = VStack(spacing: 12) {
            Text("Did You Know?").font(.title3.bold()).foregroundStyle(.white)
            Text("80% of medical bills contain errors").font(.system(size: 24, weight: .bold)).foregroundStyle(.white)
            Text("I check mine with ClearBill").font(.subheadline).foregroundStyle(.white.opacity(0.8))
            Divider().background(.white.opacity(0.3))
            Text("ClearBill — Medical Bill Error Detector").font(.caption).foregroundStyle(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding(32)
        .background(LinearGradient(colors: [ClearBillTheme.deepNavy, Color(hex: "1E293B")], startPoint: .topLeading, endPoint: .bottomTrailing))
        .clipShape(RoundedRectangle(cornerRadius: 20))

        return ShareLink(item: "Did you know 80% of medical bills contain errors? I check mine with ClearBill.") {
            card
        }
    }

    private var billCheckedCard: some View {
        let card = VStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill").font(.system(size: 40)).foregroundStyle(ClearBillTheme.trustTeal)
            Text("Bill Checked ✅").font(.title3.bold())
            Text("\(totalErrors) errors found → $\(String(format: "%.0f", totalSavings)) saved").font(.headline).foregroundStyle(ClearBillTheme.savingsGreen)
            Text("Have you checked yours?").font(.subheadline).foregroundStyle(.secondary)
            Divider()
            Text("ClearBill — Medical Bill Error Detector").font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(32)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.1), radius: 8)

        return ShareLink(item: "Just checked my medical bills: \(totalErrors) errors found, $\(String(format: "%.0f", totalSavings)) saved with ClearBill!") {
            card
        }
    }
}
