import SwiftUI
import SwiftData

struct ItemizedBillRequestView: View {
    @Query(sort: \Bill.createdAt, order: .reverse) private var bills: [Bill]
    @Query private var profiles: [UserProfile]
    @Environment(\.modelContext) private var modelContext

    @State private var selectedBill: Bill?
    @State private var patientName = ""
    @State private var patientAddress = ""
    @State private var generatedLetter = ""
    @State private var showLetter = false

    var body: some View {
        if showLetter {
            letterPreview
        } else {
            Form {
                Section {
                    Text("Why request an itemized bill?")
                        .font(.headline)
                    Text("A summary bill just shows a total. An itemized bill shows every single charge — which is where errors hide.\n\nUnder HIPAA, you have the right to receive an itemized bill.\n\nTip: Simply requesting an itemized bill sometimes causes charges to drop — providers know you're paying attention.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }

                Section("Select a Bill") {
                    Picker("Bill", selection: $selectedBill) {
                        Text("Select...").tag(nil as Bill?)
                        ForEach(bills, id: \.id) { bill in
                            Text("\(bill.providerName) - $\(String(format: "%.0f", bill.totalBilled))").tag(bill as Bill?)
                        }
                    }
                }

                Section("Your Details") {
                    TextField("Your Name", text: $patientName)
                    TextField("Your Address", text: $patientAddress, axis: .vertical)
                }

                Section {
                    Button("Generate Letter") {
                        guard let bill = selectedBill else { return }
                        generatedLetter = DisputeLetterService.generateItemizedBillRequest(
                            bill: bill, patientName: patientName,
                            patientAddress: patientAddress.isEmpty ? nil : patientAddress
                        )
                        showLetter = true
                    }
                    .disabled(selectedBill == nil || patientName.isEmpty)
                }
            }
            .navigationTitle("Itemized Bill Request")
            .onAppear {
                if let p = profiles.first {
                    patientName = p.patientName ?? ""
                    patientAddress = p.patientAddress ?? ""
                }
            }
        }
    }

    private var letterPreview: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text(generatedLetter)
                    .font(.system(.body, design: .monospaced))
                    .padding()
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                HStack {
                    Button { UIPasteboard.general.string = generatedLetter } label: {
                        Label("Copy", systemImage: "doc.on.clipboard")
                    }.buttonStyle(.borderedProminent).tint(ClearBillTheme.trustTeal)
                    ShareLink(item: generatedLetter) { Label("Share", systemImage: "square.and.arrow.up") }.buttonStyle(.bordered)
                }
                Button("Mark as Sent") {
                    if let bill = selectedBill {
                        let req = ItemizedBillRequest()
                        req.sentDate = Date()
                        req.followUpDate = Calendar.current.date(byAdding: .day, value: 14, to: Date())
                        req.bill = bill
                        modelContext.insert(req)
                    }
                    showLetter = false
                }
                .buttonStyle(.borderedProminent).tint(ClearBillTheme.savingsGreen)
            }
            .padding()
        }
        .navigationTitle("Letter Preview")
    }
}
