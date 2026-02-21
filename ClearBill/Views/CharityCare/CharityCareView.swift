import SwiftUI
import SwiftData

struct CharityCareView: View {
    @Query private var profiles: [UserProfile]
    @State private var householdSize = 1
    @State private var income = ""
    @State private var state = ""
    @State private var result: CharityCareResult?
    @State private var showLetter = false
    @State private var letterText = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                infoCard
                calculatorSection
                if let result { resultSection(result) }
            }
            .padding()
        }
        .navigationTitle("Charity Care Finder")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if let p = profiles.first {
                householdSize = p.householdSize ?? 1
                income = p.householdIncome.map { String(format: "%.0f", $0) } ?? ""
                state = p.state ?? ""
            }
        }
        .sheet(isPresented: $showLetter) {
            NavigationStack {
                ScrollView {
                    Text(letterText).font(.system(.body, design: .monospaced)).padding()
                }
                .navigationTitle("Assistance Letter")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        HStack {
                            Button { UIPasteboard.general.string = letterText } label: { Image(systemName: "doc.on.clipboard") }
                            ShareLink(item: letterText) { Image(systemName: "square.and.arrow.up") }
                        }
                    }
                }
            }
        }
    }

    private var infoCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("💡 Did you know?").font(.headline)
            Text("Non-profit hospitals are REQUIRED to offer financial assistance programs. Many people qualify and don't know it — even with insurance.")
                .font(.callout).foregroundStyle(.secondary)
        }
        .padding()
        .background(ClearBillTheme.softTeal)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var calculatorSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("FPL Calculator").font(.headline)
            Stepper("Household size: \(householdSize)", value: $householdSize, in: 1...15)
            HStack { Text("$"); TextField("Annual income", text: $income).keyboardType(.decimalPad) }
                .textFieldStyle(.roundedBorder)
            TextField("State (e.g., NY, CA)", text: $state).textFieldStyle(.roundedBorder)

            Button("Check Eligibility") {
                guard let inc = Double(income) else { return }
                result = CharityCareService.checkEligibility(householdSize: householdSize, annualIncome: inc, state: state.isEmpty ? nil : state)
            }
            .buttonStyle(.borderedProminent)
            .tint(ClearBillTheme.trustTeal)
            .disabled(income.isEmpty)
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 4)
    }

    private func resultSection(_ result: CharityCareResult) -> some View {
        VStack(spacing: 16) {
            VStack(spacing: 8) {
                Text("Your income: \(result.fplPercentage)% of FPL")
                    .font(.title3.bold())
                fplBar(pct: result.fplPercentage)
            }

            let color: Color = result.eligibility == .likelyEligible ? ClearBillTheme.savingsGreen :
                result.eligibility == .possiblyEligible ? ClearBillTheme.warningAmber : ClearBillTheme.slateGray

            VStack(spacing: 8) {
                Text(result.message).font(.headline).foregroundStyle(color).multilineTextAlignment(.center)
                Text(result.details).font(.callout).foregroundStyle(.secondary).multilineTextAlignment(.center)
            }
            .padding()
            .background(color.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            if result.eligibility != .unlikelyEligible {
                Button("Generate Assistance Letter") {
                    letterText = DisputeLetterService.generateFinancialAssistanceLetter(
                        patientName: profiles.first?.patientName ?? "[Your Name]",
                        patientAddress: profiles.first?.patientAddress,
                        hospitalName: "[Hospital Name]",
                        accountNumber: nil,
                        householdSize: householdSize,
                        householdIncome: Double(income) ?? 0,
                        fplPercentage: result.fplPercentage
                    )
                    showLetter = true
                }
                .buttonStyle(.borderedProminent)
                .tint(ClearBillTheme.savingsGreen)
            }
        }
    }

    private func fplBar(pct: Int) -> some View {
        VStack(spacing: 4) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    HStack(spacing: 0) {
                        Rectangle().fill(ClearBillTheme.savingsGreen).frame(width: geo.size.width * 0.25)
                        Rectangle().fill(ClearBillTheme.savingsGreen.opacity(0.6)).frame(width: geo.size.width * 0.25)
                        Rectangle().fill(ClearBillTheme.warningAmber).frame(width: geo.size.width * 0.25)
                        Rectangle().fill(ClearBillTheme.slateGray.opacity(0.3)).frame(width: geo.size.width * 0.25)
                    }
                    .frame(height: 12)
                    .clipShape(RoundedRectangle(cornerRadius: 6))

                    let pos = min(CGFloat(pct) / 400.0, 1.0) * geo.size.width
                    Triangle()
                        .fill(ClearBillTheme.deepNavy)
                        .frame(width: 14, height: 10)
                        .offset(x: pos - 7, y: -8)
                }
            }
            .frame(height: 24)
            HStack {
                Text("100%").font(.caption2)
                Spacer()
                Text("200%").font(.caption2)
                Spacer()
                Text("300%").font(.caption2)
                Spacer()
                Text("400%").font(.caption2)
            }
            .foregroundStyle(.secondary)
        }
    }
}
