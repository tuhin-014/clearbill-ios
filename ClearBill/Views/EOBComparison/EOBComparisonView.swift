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
    // M5: EOB line items
    @State private var eobLineItemDrafts: [EOBLineItemDraft] = []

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
            // M5: Line item entry
            Section("EOB Line Items (Optional)") {
                Text("Add line items from your EOB for detailed comparison")
                    .font(.caption).foregroundStyle(.secondary)
                ForEach($eobLineItemDrafts) { $draft in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            TextField("CPT", text: $draft.cptCode)
                                .frame(width: 80).textFieldStyle(.roundedBorder).font(.caption.monospaced())
                            TextField("Description", text: $draft.description)
                                .textFieldStyle(.roundedBorder)
                        }
                        HStack {
                            Text("$"); TextField("Billed", text: $draft.billed).keyboardType(.decimalPad).frame(width: 70)
                            Text("$"); TextField("Allowed", text: $draft.allowed).keyboardType(.decimalPad).frame(width: 70)
                            Text("$"); TextField("You Owe", text: $draft.patientOwes).keyboardType(.decimalPad).frame(width: 70)
                        }
                        .textFieldStyle(.roundedBorder)
                        Button("Remove", role: .destructive) {
                            eobLineItemDrafts.removeAll { $0.id == draft.id }
                        }.font(.caption)
                    }
                    .padding(.vertical, 4)
                }
                Button("➕ Add EOB Line Item") {
                    eobLineItemDrafts.append(EOBLineItemDraft(sortOrder: eobLineItemDrafts.count))
                }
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

                // M5: Per-line-item comparison
                if !eob.lineItems.isEmpty {
                    lineItemComparison(eob: eob)
                }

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

    // M5: Line item comparison view
    private func lineItemComparison(eob: EOBEntry) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Line Item Comparison").font(.headline)

            let billItems = bill.lineItems.sorted { $0.sortOrder < $1.sortOrder }
            let eobItems = eob.lineItems.sorted { $0.sortOrder < $1.sortOrder }

            ForEach(Array(eobItems.enumerated()), id: \.offset) { idx, eobItem in
                let matchingBillItem = billItems.first { $0.cptCode == eobItem.cptCode }
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        if let code = eobItem.cptCode {
                            Text(code).font(.caption.monospaced()).foregroundStyle(ClearBillTheme.trustTeal)
                        }
                        Text(eobItem.itemDescription).font(.subheadline.bold())
                        Spacer()
                    }
                    HStack {
                        Text("EOB Billed:").font(.caption).foregroundStyle(.secondary)
                        Text("$\(String(format: "%.2f", eobItem.billedAmount))").font(.caption)
                        Spacer()
                        if let billItem = matchingBillItem {
                            Text("Bill:").font(.caption).foregroundStyle(.secondary)
                            Text("$\(String(format: "%.2f", billItem.totalCharge))").font(.caption)
                            let match = abs(billItem.totalCharge - eobItem.billedAmount) < 1
                            Image(systemName: match ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                                .font(.caption)
                                .foregroundStyle(match ? ClearBillTheme.savingsGreen : ClearBillTheme.alertCoral)
                        } else {
                            Text("No match in bill").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    HStack {
                        Text("Allowed: $\(String(format: "%.2f", eobItem.allowedAmount))").font(.caption)
                        Spacer()
                        Text("Ins Paid: $\(String(format: "%.2f", eobItem.insurancePaid))").font(.caption)
                        Spacer()
                        Text("You Owe: $\(String(format: "%.2f", eobItem.patientResponsibility))").font(.caption.bold())
                    }
                    .foregroundStyle(.secondary)
                    if let denial = eobItem.denialReason, !denial.isEmpty {
                        Text("⚠️ \(denial)").font(.caption).foregroundStyle(ClearBillTheme.alertCoral)
                    }
                }
                .padding(10)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 4)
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

        // M5: Save EOB line items
        for draft in eobLineItemDrafts {
            let item = EOBLineItem(
                cptCode: draft.cptCode.isEmpty ? nil : draft.cptCode,
                description: draft.description,
                billedAmount: Double(draft.billed) ?? 0,
                allowedAmount: Double(draft.allowed) ?? 0,
                insurancePaid: (Double(draft.billed) ?? 0) - (Double(draft.allowed) ?? 0),
                patientResponsibility: Double(draft.patientOwes) ?? 0,
                sortOrder: draft.sortOrder
            )
            item.eobEntry = eob
            modelContext.insert(item)
        }

        bill.hasEOB = true
        showResults = true
    }
}

// M5: Draft model for EOB line item entry
struct EOBLineItemDraft: Identifiable {
    let id = UUID()
    var cptCode = ""
    var description = ""
    var billed = ""
    var allowed = ""
    var patientOwes = ""
    var sortOrder: Int
}
