import SwiftUI
import SwiftData

struct EOBComparisonView: View {
    @Bindable var bill: Bill
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var eobDate = Date()
    @State private var claimNumber = ""
    @State private var eobTotalBilled = ""
    @State private var eobTotalAllowed = ""
    @State private var eobInsurancePaid = ""
    @State private var eobPatientResponsibility = ""
    @State private var showResults = false

    var body: some View {
        if showResults, let eob = bill.eobEntries.last {
            comparisonResults(eob: eob)
        } else {
            eobEntryForm
        }
    }

    private var eobEntryForm: some View {
        Form {
            Section("EOB Details") {
                DatePicker("EOB Date", selection: $eobDate, displayedComponents: .date)
                TextField("Claim Number", text: $claimNumber)
                Text("Provider: \(bill.providerName)").foregroundStyle(.secondary)
                Text("Service Date: \(bill.serviceDate.formatted(date: .abbreviated, time: .omitted))").foregroundStyle(.secondary)
            }
            Section("EOB Amounts") {
                HStack { Text("$"); TextField("Total Billed", text: $eobTotalBilled).keyboardType(.decimalPad) }
                HStack { Text("$"); TextField("Total Allowed", text: $eobTotalAllowed).keyboardType(.decimalPad) }
                HStack { Text("$"); TextField("Insurance Paid", text: $eobInsurancePaid).keyboardType(.decimalPad) }
                HStack { Text("$"); TextField("Your Responsibility (per EOB)", text: $eobPatientResponsibility).keyboardType(.decimalPad) }
            }
            Section {
                Button("Compare") { saveAndCompare() }
                    .buttonStyle(.borderedProminent)
                    .tint(ClearBillTheme.trustTeal)
                    .disabled(eobPatientResponsibility.isEmpty)
            }
        }
        .navigationTitle("Bill vs EOB")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() } }
        }
    }

    private func comparisonResults(eob: EOBEntry) -> some View {
        ScrollView {
            VStack(spacing: 16) {
                let diff = bill.patientResponsibility - eob.totalPatientResponsibility
                if diff > 0 {
                    VStack(spacing: 8) {
                        Text("⚠️ Discrepancy Found").font(.headline).foregroundStyle(.white)
                        Text("$\(String(format: "%.0f", diff)) OVERCHARGE").font(.system(size: 36, weight: .black)).foregroundStyle(.white)
                        Text("Your bill charges more than your EOB says you owe").font(.caption).foregroundStyle(.white.opacity(0.8))
                    }
                    .frame(maxWidth: .infinity).padding(24)
                    .background(ClearBillTheme.alertCoral).clipShape(RoundedRectangle(cornerRadius: 16))
                } else {
                    VStack(spacing: 8) {
                        Text("✅ Amounts Match").font(.headline).foregroundStyle(.white)
                        Text("Your bill matches your EOB").font(.caption).foregroundStyle(.white.opacity(0.8))
                    }
                    .frame(maxWidth: .infinity).padding(24)
                    .background(ClearBillTheme.savingsGreen).clipShape(RoundedRectangle(cornerRadius: 16))
                }

                comparisonTable(eob: eob)

                if diff > 0 {
                    Text("Your bill shows a patient responsibility of $\(String(format: "%.2f", bill.patientResponsibility)) but your EOB says you owe $\(String(format: "%.2f", eob.totalPatientResponsibility)). The provider may not have applied your insurance adjustment.")
                        .font(.callout)
                        .padding()
                        .background(ClearBillTheme.softTeal)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding()
        }
        .navigationTitle("Comparison Results")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() } }
        }
    }

    private func comparisonTable(eob: EOBEntry) -> some View {
        VStack(spacing: 0) {
            compRow(label: "Total Billed", bill: bill.totalBilled, eob: eob.totalBilled)
            Divider()
            compRow(label: "Adjustments", bill: bill.insuranceAdjustment, eob: eob.totalBilled - eob.totalAllowed)
            Divider()
            compRow(label: "Insurance Paid", bill: bill.insurancePaid, eob: eob.totalInsurancePaid)
            Divider()
            compRow(label: "You Owe", bill: bill.patientResponsibility, eob: eob.totalPatientResponsibility, highlight: true)
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 4)
    }

    private func compRow(label: String, bill: Double, eob: Double, highlight: Bool = false) -> some View {
        HStack {
            Text(label).font(highlight ? .headline : .subheadline).frame(width: 100, alignment: .leading)
            Spacer()
            Text("$\(String(format: "%.0f", bill))").font(highlight ? .headline.bold() : .subheadline).frame(width: 80)
            Text("$\(String(format: "%.0f", eob))").font(highlight ? .headline.bold() : .subheadline).frame(width: 80)
            let match = abs(bill - eob) < 1
            Image(systemName: match ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                .foregroundStyle(match ? ClearBillTheme.savingsGreen : ClearBillTheme.alertCoral)
        }
        .padding(.vertical, 8)
    }

    private func saveAndCompare() {
        let eob = EOBEntry(
            eobDate: eobDate,
            claimNumber: claimNumber.isEmpty ? nil : claimNumber,
            totalBilled: Double(eobTotalBilled) ?? 0,
            totalAllowed: Double(eobTotalAllowed) ?? 0,
            totalInsurancePaid: Double(eobInsurancePaid) ?? 0,
            totalPatientResponsibility: Double(eobPatientResponsibility) ?? 0
        )
        eob.bill = bill
        modelContext.insert(eob)
        bill.hasEOB = true
        showResults = true
    }
}
