import SwiftUI
import SwiftData

struct FairPriceLookupView: View {
    var bill: Bill? = nil
    @Query private var profiles: [UserProfile]
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var selectedRegion: USRegion = .southeast
    @State private var searchResults: [FairPriceEntry] = []
    @State private var comparisons: [FairPriceComparison] = []

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                searchSection
                if bill != nil, !comparisons.isEmpty {
                    billComparisonSection
                }
                if !searchResults.isEmpty {
                    searchResultsSection
                }
            }
                coverageDisclaimer
            .padding()
        }
        .navigationTitle("Fair Price Lookup")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Done") { dismiss() }
            }
        }
        .onAppear {
            if let r = profiles.first?.region { selectedRegion = r }
            if let bill {
                comparisons = FairPriceService.compareLineItems(bill.lineItems, region: selectedRegion)
            }
        }
    }

    private var searchSection: some View {
        VStack(spacing: 12) {
            TextField("Search by CPT code or procedure name", text: $searchText)
                .textFieldStyle(.roundedBorder)
                .onChange(of: searchText) { _, newValue in
                    if newValue.count >= 2 {
                        searchResults = FairPriceService.search(query: newValue)
                    } else {
                        searchResults = []
                    }
                }
            Picker("Region", selection: $selectedRegion) {
                ForEach(USRegion.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
        }
    }

    @ViewBuilder
    private var billComparisonSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Bill Price Comparison").font(.headline)
            ForEach(Array(comparisons.enumerated()), id: \.offset) { _, comp in
                PriceComparisonCard(comparison: comp)
            }
        }
    }

    // M4: Coverage disclaimer
    private var coverageDisclaimer: some View {
        HStack(spacing: 8) {
            Image(systemName: "info.circle")
                .foregroundStyle(ClearBillTheme.warningAmber)
            Text("Fair price data currently covers common procedures. Coverage is expanding — more procedures are added regularly.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(ClearBillTheme.warmGold.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private var searchResultsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Search Results").font(.headline)
            ForEach(Array(searchResults.enumerated()), id: \.offset) { _, entry in
                if let result = FairPriceService.lookup(cptCode: entry.cptCode, region: selectedRegion) {
                    FairPriceCard(result: result, billedAmount: nil)
                }
            }
        }
    }
}

struct PriceComparisonCard: View {
    let comparison: FairPriceComparison

    var statusColor: Color {
        switch comparison.status {
        case .belowAverage: return ClearBillTheme.savingsGreen
        case .nearAverage: return ClearBillTheme.warningAmber
        case .aboveAverage: return ClearBillTheme.alertCoral
        }
    }

    var statusText: String {
        switch comparison.status {
        case .belowAverage: return "BELOW AVERAGE ✅"
        case .nearAverage: return "NEAR AVERAGE"
        case .aboveAverage: return "ABOVE AVERAGE ⚠️"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(comparison.fairPrice.cptCode).font(.caption.monospaced()).foregroundStyle(ClearBillTheme.trustTeal)
                Text(comparison.fairPrice.description).font(.subheadline)
            }
            PriceRangeBar(low: comparison.fairPrice.low, average: comparison.fairPrice.average, high: comparison.fairPrice.high, current: comparison.lineItem.totalCharge)
            HStack {
                Text("Your bill: $\(String(format: "%.0f", comparison.lineItem.totalCharge))")
                    .font(.subheadline.bold())
                Spacer()
                Text(statusText)
                    .font(.caption.bold())
                    .foregroundStyle(statusColor)
            }
            if comparison.potentialSavings > 0 {
                Text("Potential savings: ~$\(String(format: "%.0f", comparison.potentialSavings))")
                    .font(.caption.bold())
                    .foregroundStyle(ClearBillTheme.savingsGreen)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 4)
    }
}

struct FairPriceCard: View {
    let result: FairPriceResult
    var billedAmount: Double?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(result.cptCode).font(.caption.monospaced()).foregroundStyle(ClearBillTheme.trustTeal)
                Text(result.description).font(.subheadline.bold())
            }
            Text("Region: \(result.region.rawValue)").font(.caption).foregroundStyle(.secondary)
            PriceRangeBar(low: result.low, average: result.average, high: result.high, current: billedAmount)
            HStack {
                Text("$\(String(format: "%.0f", result.low))").font(.caption)
                Spacer()
                Text("$\(String(format: "%.0f", result.average)) avg").font(.caption.bold())
                Spacer()
                Text("$\(String(format: "%.0f", result.high))").font(.caption)
            }
            .foregroundStyle(.secondary)
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 4)
    }
}

struct PriceRangeBar: View {
    let low: Double
    let average: Double
    let high: Double
    var current: Double?

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                // Background bar
                RoundedRectangle(cornerRadius: 4)
                    .fill(LinearGradient(colors: [ClearBillTheme.savingsGreen, ClearBillTheme.warningAmber, ClearBillTheme.alertCoral], startPoint: .leading, endPoint: .trailing))
                    .frame(height: 8)

                // Average marker
                let avgPos = positionFor(value: average, in: geo.size.width)
                Circle()
                    .fill(Color.white)
                    .frame(width: 12, height: 12)
                    .offset(x: avgPos - 6)

                // Current marker
                if let current {
                    let curPos = positionFor(value: current, in: geo.size.width)
                    Triangle()
                        .fill(ClearBillTheme.deepNavy)
                        .frame(width: 12, height: 10)
                        .offset(x: curPos - 6, y: -12)
                }
            }
        }
        .frame(height: 30)
    }

    private func positionFor(value: Double, in width: CGFloat) -> CGFloat {
        let range = high - low
        guard range > 0 else { return width / 2 }
        let pct = min(max((value - low) / range, 0), 1)
        return CGFloat(pct) * width
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: rect.midX, y: rect.maxY))
            p.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            p.closeSubpath()
        }
    }
}
