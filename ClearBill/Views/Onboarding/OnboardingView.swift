import SwiftUI
import SwiftData

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    @State private var currentPage = 0
    @State private var selectedInsuranceType: InsuranceType?
    @State private var selectedPlanType: PlanType?
    @State private var deductible = ""
    @State private var oopMax = ""
    @State private var coinsurance = "20"
    @State private var showSkipToast = false
    let onComplete: () -> Void

    var body: some View {
        ZStack {
            TabView(selection: $currentPage) {
                welcomePage.tag(0)
                howItWorksPage.tag(1)
                insurancePage.tag(2)
                readyPage.tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))

            // m1: Skip toast
            if showSkipToast {
                VStack {
                    Spacer()
                    Text("You can add insurance info later in Settings")
                        .font(.callout)
                        .padding()
                        .background(.ultraThinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding(.bottom, 80)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                .animation(.easeInOut, value: showSkipToast)
            }
        }
    }

    private var welcomePage: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "magnifyingglass")
                .font(.system(size: 60))
                .foregroundStyle(ClearBillTheme.trustTeal)
            Text("Medical bills have errors.\nLet's find yours. 🔍")
                .font(.title.bold())
                .multilineTextAlignment(.center)
            Text("80% of medical bills contain mistakes. ClearBill helps you catch them — no account needed, everything stays on your phone.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            HStack {
                Text("Average savings when errors are found:")
                Text("$2,000")
                    .font(.title3.bold())
                    .foregroundStyle(ClearBillTheme.savingsGreen)
            }
            Spacer()
            Button("Let's go →") { currentPage = 1 }
                .buttonStyle(.borderedProminent)
                .tint(ClearBillTheme.trustTeal)
                .controlSize(.large)
            Spacer().frame(height: 40)
        }
        .padding()
    }

    private var howItWorksPage: some View {
        VStack(spacing: 32) {
            Spacer()
            Text("How It Works")
                .font(.title.bold())
            VStack(alignment: .leading, spacing: 24) {
                stepRow(icon: "pencil.and.list.clipboard", number: "1", title: "Enter your bill details")
                stepRow(icon: "magnifyingglass", number: "2", title: "We check for common errors")
                stepRow(icon: "dollarsign.circle", number: "3", title: "Get dispute letters & save money")
            }
            .padding(.horizontal, 32)
            Text("No camera needed. No cloud. No AI.\nJust smart rules that catch what most people miss.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Spacer()
            Button("Next →") { currentPage = 2 }
                .buttonStyle(.borderedProminent)
                .tint(ClearBillTheme.trustTeal)
                .controlSize(.large)
            Spacer().frame(height: 40)
        }
        .padding()
    }

    private func stepRow(icon: String, number: String, title: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(ClearBillTheme.trustTeal)
                .frame(width: 40)
            Text(title)
                .font(.body)
        }
    }

    private var insurancePage: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("Insurance Basics")
                    .font(.title.bold())
                Text("Helps us check for more errors (optional)")
                    .foregroundStyle(.secondary)

                VStack(alignment: .leading, spacing: 16) {
                    Text("Insurance Type").font(.headline)
                    Picker("Insurance Type", selection: $selectedInsuranceType) {
                        Text("Select...").tag(nil as InsuranceType?)
                        ForEach(InsuranceType.allCases) { Text($0.rawValue).tag($0 as InsuranceType?) }
                    }.pickerStyle(.menu)

                    Text("Plan Type").font(.headline)
                    Picker("Plan Type", selection: $selectedPlanType) {
                        Text("Select...").tag(nil as PlanType?)
                        ForEach(PlanType.allCases) { Text($0.rawValue).tag($0 as PlanType?) }
                    }.pickerStyle(.menu)

                    Text("Annual Deductible").font(.headline)
                    TextField("$0", text: $deductible).keyboardType(.decimalPad).textFieldStyle(.roundedBorder)

                    Text("Out-of-Pocket Maximum").font(.headline)
                    TextField("$0", text: $oopMax).keyboardType(.decimalPad).textFieldStyle(.roundedBorder)

                    Text("Coinsurance Rate (%)").font(.headline)
                    TextField("20", text: $coinsurance).keyboardType(.decimalPad).textFieldStyle(.roundedBorder)
                }
                .padding()

                Button("Next →") { saveInsuranceInfo(); currentPage = 3 }
                    .buttonStyle(.borderedProminent)
                    .tint(ClearBillTheme.trustTeal)
                    .controlSize(.large)

                Button("Skip for now") {
                    // m1: Visual feedback on skip
                    withAnimation { showSkipToast = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        withAnimation { showSkipToast = false }
                    }
                    currentPage = 3
                }
                .foregroundStyle(.secondary)
            }
            .padding()
        }
    }

    private var readyPage: some View {
        VStack(spacing: 24) {
            Spacer()
            Text("🎉").font(.system(size: 60))
            Text("You're all set!")
                .font(.title.bold())
            Text("Add your first bill to start finding errors and saving money.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Text("ClearBill checks for 5 types of billing errors, compares prices across regions, and generates dispute letters — all on your device.")
                .font(.callout)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            Spacer()
            Button("Add My First Bill →") { onComplete() }
                .buttonStyle(.borderedProminent)
                .tint(ClearBillTheme.trustTeal)
                .controlSize(.large)
            Button("Explore first →") { onComplete() }
                .foregroundStyle(ClearBillTheme.trustTeal)
            Spacer().frame(height: 40)
        }
        .padding()
        .onAppear {
            // M1: Save insurance info when user swipes to completion page
            saveInsuranceInfo()
        }
    }

    private func saveInsuranceInfo() {
        guard let profile = profiles.first else { return }
        profile.insuranceType = selectedInsuranceType
        profile.planType = selectedPlanType
        profile.annualDeductible = Double(deductible)
        profile.outOfPocketMax = Double(oopMax)
        if let rate = Double(coinsurance) { profile.coinsuranceRate = rate / 100.0 }
    }
}
