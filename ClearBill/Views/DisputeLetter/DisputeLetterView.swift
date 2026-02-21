import SwiftUI
import SwiftData

struct DisputeLetterView: View {
    @Bindable var bill: Bill
    @Query private var profiles: [UserProfile]
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var templateType: DisputeTemplateType = .general
    @State private var patientName = ""
    @State private var patientAddress = ""
    @State private var generatedLetter = ""
    @State private var hasGenerated = false

    var body: some View {
        if hasGenerated {
            letterPreview
        } else {
            letterForm
        }
    }

    private var letterForm: some View {
        Form {
            Section("Letter Type") {
                Picker("Template", selection: $templateType) {
                    ForEach(DisputeTemplateType.allCases) { Text($0.rawValue).tag($0) }
                }
                if !bill.errors.isEmpty {
                    Text("Suggested: \(suggestedTemplate.rawValue) based on errors found")
                        .font(.caption).foregroundStyle(ClearBillTheme.trustTeal)
                }
            }
            Section("Your Details") {
                TextField("Your Name", text: $patientName)
                TextField("Your Address", text: $patientAddress, axis: .vertical)
            }
            Section {
                Button("Generate Letter") { generateLetter() }
                    .buttonStyle(.borderedProminent)
                    .tint(ClearBillTheme.trustTeal)
                    .disabled(patientName.isEmpty)
            }
        }
        .navigationTitle("Dispute Letter")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() } }
        }
        .onAppear {
            if let p = profiles.first {
                patientName = p.patientName ?? ""
                patientAddress = p.patientAddress ?? ""
            }
            templateType = suggestedTemplate
        }
    }

    private var letterPreview: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("Letter Preview").font(.headline)
                Text(generatedLetter)
                    .font(.system(.body, design: .monospaced))
                    .padding()
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                HStack(spacing: 12) {
                    Button {
                        UIPasteboard.general.string = generatedLetter
                    } label: {
                        Label("Copy", systemImage: "doc.on.clipboard")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(ClearBillTheme.trustTeal)

                    ShareLink(item: generatedLetter) {
                        Label("Share", systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(.bordered)
                }

                Button("Save Letter") { saveLetter() }
                    .buttonStyle(.borderedProminent)
                    .tint(ClearBillTheme.savingsGreen)
            }
            .padding()
        }
        .navigationTitle("Letter Preview")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() } }
        }
    }

    private var suggestedTemplate: DisputeTemplateType {
        let errorTypes = Set(bill.errors.map { $0.errorType })
        if errorTypes.contains(.balanceBilling) { return .balanceBilling }
        if errorTypes.contains(.overpriced) { return .overcharge }
        if errorTypes.contains(.duplicate) || errorTypes.contains(.unbundling) || errorTypes.contains(.quantity) { return .billingError }
        if bill.hasEOB { return .eobDiscrepancy }
        return .general
    }

    private func generateLetter() {
        generatedLetter = DisputeLetterService.generateLetter(
            templateType: templateType,
            bill: bill,
            errors: bill.errors,
            patientName: patientName,
            patientAddress: patientAddress.isEmpty ? nil : patientAddress,
            eob: bill.eobEntries.last
        )
        hasGenerated = true
    }

    private func saveLetter() {
        let letter = DisputeLetter(
            templateType: templateType,
            patientName: patientName,
            patientAddress: patientAddress.isEmpty ? nil : patientAddress,
            letterContent: generatedLetter,
            errorIds: bill.errors.map { $0.id }
        )
        letter.bill = bill
        modelContext.insert(letter)

        // Save patient info to profile
        if let profile = profiles.first {
            if profile.patientName == nil { profile.patientName = patientName }
            if profile.patientAddress == nil && !patientAddress.isEmpty { profile.patientAddress = patientAddress }
        }

        bill.status = .disputed
        dismiss()
    }
}
