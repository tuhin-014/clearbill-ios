import SwiftUI

struct NoSurprisesView: View {
    @State private var step = 0
    @State private var insuranceType: String?
    @State private var isEmergency: String?
    @State private var facilityInNetwork: String?
    @State private var oonProviderAtInNetwork: String?
    @State private var signedConsent: String?
    @State private var receivedGFE: String?
    @State private var billOverGFE: String?

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                if step <= 6 {
                    questionnaireView
                } else if step >= 7 {
                    resultsView
                }
                educationSection
            }
            .padding()
        }
        .navigationTitle("No Surprises Act")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private var questionnaireView: some View {
        VStack(spacing: 16) {
            ProgressView(value: Double(step), total: 6)
                .tint(ClearBillTheme.trustTeal)

            switch step {
            case 0: questionCard(title: "What type of insurance?", options: ["Employer-sponsored", "Marketplace (ACA)", "Medicare", "Medicaid", "Uninsured / Self-pay", "Other"], selection: $insuranceType, next: 1)
            case 1: questionCard(title: "Was this an emergency?", options: ["Yes, ER or ambulance", "No, planned visit", "Not sure"], selection: $isEmergency, next: 2)
            case 2: questionCard(title: "Was the facility in-network?", options: ["Yes", "No", "Don't know", "N/A (uninsured)"], selection: $facilityInNetwork, next: 3)
            case 3: questionCard(title: "Any out-of-network providers at an in-network facility?", options: ["Yes", "No", "Not sure", "N/A"], selection: $oonProviderAtInNetwork, next: 4)
            case 4: questionCard(title: "Did you sign a written consent form BEFORE the service?", options: ["Yes", "No", "Don't remember", "N/A (emergency)"], selection: $signedConsent, next: 5)
            case 5:
                if insuranceType == "Uninsured / Self-pay" {
                    questionCard(title: "Were you given a Good Faith Estimate?", options: ["Yes", "No", "Didn't know about this"], selection: $receivedGFE, next: 6)
                } else {
                    Color.clear.onAppear { step = 7 }
                }
            // m5: Q7 - bill over GFE by $400+
            case 6:
                if receivedGFE == "Yes" {
                    questionCard(title: "Is your bill more than $400 over the Good Faith Estimate?", options: ["Yes", "No", "Not sure"], selection: $billOverGFE, next: 7)
                } else {
                    Color.clear.onAppear { step = 7 }
                }
            default: EmptyView()
            }
        }
    }

    private func questionCard(title: String, options: [String], selection: Binding<String?>, next: Int) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(.title3.bold())
            ForEach(options, id: \.self) { option in
                Button {
                    selection.wrappedValue = option
                    withAnimation { step = next }
                } label: {
                    HStack {
                        Text(option)
                        Spacer()
                        if selection.wrappedValue == option {
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(ClearBillTheme.trustTeal)
                        }
                    }
                    .padding()
                    .background(selection.wrappedValue == option ? ClearBillTheme.softTeal : Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)
            }
        }
    }

    @ViewBuilder
    private var resultsView: some View {
        let result = evaluateNSA()
        VStack(spacing: 16) {
            Text(result.icon).font(.system(size: 50))
            Text(result.title).font(.title2.bold()).multilineTextAlignment(.center)
            Text(result.detail)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            ForEach(result.nextSteps, id: \.self) { step in
                HStack(alignment: .top) {
                    Image(systemName: "arrow.right.circle.fill").foregroundStyle(ClearBillTheme.trustTeal)
                    Text(step).font(.callout)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            Button("Start Over") { resetQuestionnaire() }
                .buttonStyle(.bordered)
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 4)
    }

    private struct NSAResult {
        let icon: String
        let title: String
        let detail: String
        let nextSteps: [String]
    }

    private func evaluateNSA() -> NSAResult {
        let isUninsured = insuranceType == "Uninsured / Self-pay"
        let emergency = isEmergency == "Yes, ER or ambulance"
        let inNetworkFacility = facilityInNetwork == "Yes"
        let oonProvider = oonProviderAtInNetwork == "Yes"
        let noConsent = signedConsent == "No" || signedConsent == "N/A (emergency)"

        if isUninsured {
            if receivedGFE == "No" || receivedGFE == "Didn't know about this" {
                return NSAResult(icon: "✅", title: "You Have Good Faith Estimate Rights!", detail: "As an uninsured patient, providers MUST give you a cost estimate before treatment. If your bill is $400+ over the estimate, you can dispute it.", nextSteps: ["Request a Good Faith Estimate for your service", "If bill exceeds estimate by $400+, initiate Patient-Provider Dispute Resolution", "Contact CMS at 1-800-985-3059"])
            }
            // m5: Bill over GFE by $400+
            if billOverGFE == "Yes" {
                return NSAResult(icon: "✅", title: "You Can Dispute This Bill!", detail: "Your bill exceeds the Good Faith Estimate by more than $400. You have the right to initiate the Patient-Provider Dispute Resolution process.", nextSteps: ["Gather your Good Faith Estimate and final bill", "File a dispute within 120 days of the bill", "Contact CMS at 1-800-985-3059 or visit cms.gov/nosurprises", "A third-party arbiter will review your case"])
            }
            if billOverGFE == "No" {
                return NSAResult(icon: "ℹ️", title: "Bill Within Estimate Range", detail: "Your bill is within $400 of the Good Faith Estimate. The formal dispute process requires a $400+ difference, but you can still negotiate directly.", nextSteps: ["Contact the provider's billing department to discuss the charges", "Ask for an itemized bill to verify all charges", "Consider using ClearBill's error checker"])
            }
        }

        if emergency || (inNetworkFacility && oonProvider && noConsent) {
            return NSAResult(icon: "✅", title: "NSA Likely Applies — You Have Protections!", detail: "The No Surprises Act protects you. You should only be responsible for your in-network cost-sharing amount.", nextSteps: ["Contact your insurer and cite the No Surprises Act", "You should only pay your in-network copay/coinsurance", "File a complaint with CMS if the provider doesn't comply", "Consider generating a dispute letter with NSA citation"])
        }

        if inNetworkFacility && oonProvider {
            return NSAResult(icon: "⚠️", title: "NSA May Apply — More Info Needed", detail: "The NSA may protect you, but it depends on whether you signed a valid consent form. If you weren't properly notified, protections apply.", nextSteps: ["Review any consent forms you signed", "Contact your insurance for clarification", "If no valid consent was given, NSA protections apply"])
        }

        return NSAResult(icon: "❌", title: "NSA Likely Doesn't Apply", detail: "Based on your answers, the No Surprises Act may not apply to your situation. But you still have options.", nextSteps: ["Negotiate directly with the provider", "Check charity care eligibility", "Generate a dispute letter for billing errors", "Consider a payment plan"])
    }

    private func resetQuestionnaire() {
        step = 0; insuranceType = nil; isEmergency = nil; facilityInNetwork = nil
        oonProviderAtInNetwork = nil; signedConsent = nil; receivedGFE = nil; billOverGFE = nil
    }

    private var educationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("About the No Surprises Act").font(.headline)
            DisclosureGroup("What is it?") {
                Text("Passed in 2022, it protects patients from surprise out-of-network bills in certain situations, particularly emergencies and when out-of-network providers treat you at in-network facilities.").font(.callout)
            }
            DisclosureGroup("What does it cover?") {
                Text("Emergency services, non-emergency services at in-network facilities from out-of-network providers, and air ambulance services from out-of-network providers.").font(.callout)
            }
            DisclosureGroup("What doesn't it cover?") {
                Text("Ground ambulance services, planned out-of-network care where you signed a valid waiver, and certain state-regulated insurance plans.").font(.callout)
            }
            DisclosureGroup("Uninsured patient rights") {
                Text("Uninsured and self-pay patients have the right to Good Faith Estimates before treatment. If the bill exceeds the estimate by $400 or more, you can dispute through the Patient-Provider Dispute Resolution process.").font(.callout)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 4)
    }
}
