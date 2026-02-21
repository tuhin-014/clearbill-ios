import SwiftUI
import SwiftData

struct AddBillView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let onSave: () -> Void

    // Basic Info
    @State private var providerName = ""
    @State private var providerType: ProviderType = .other
    @State private var facilityName = ""
    @State private var serviceDate = Date()
    @State private var billDate = Date()
    @State private var billNumber = ""

    // Amounts
    @State private var totalBilled = ""
    @State private var insuranceAdjustment = ""
    @State private var insurancePaid = ""
    @State private var patientResponsibility = ""
    @State private var dueDate: Date?
    @State private var hasDueDate = false

    // Line Items
    @State private var lineItems: [LineItemDraft] = []

    // Insurance Details
    @State private var networkStatus: NetworkStatus = .unknown
    @State private var isEmergency: Bool? = nil
    @State private var surpriseBillNotice: Bool? = nil
    @State private var hasEOB = false

    // Notes
    @State private var notes = ""
    @State private var selectedTags: Set<String> = []

    @State private var showErrorChecker = false
    @State private var savedBill: Bill?

    @State private var showCPTInfo = false
    let availableTags = ["ER visit", "Surgery", "Lab work", "Imaging", "Preventive", "Maternity", "Mental health", "Other"]

    var body: some View {
        Form {
            basicInfoSection
            amountsSection
            lineItemsSection
            insuranceSection
            notesSection
            saveSection
        }
        .navigationTitle("Add Bill")
        .sheet(isPresented: $showErrorChecker) {
            if let bill = savedBill {
                NavigationStack { ErrorCheckerView(bill: bill) }
            }
        }
    }

    private var basicInfoSection: some View {
        Section("Basic Info") {
            TextField("Provider Name *", text: $providerName)
            Picker("Provider Type", selection: $providerType) {
                ForEach(ProviderType.allCases) { Text($0.rawValue).tag($0) }
            }
            TextField("Facility Name", text: $facilityName)
            DatePicker("Service Date", selection: $serviceDate, displayedComponents: .date)
            DatePicker("Bill Date", selection: $billDate, displayedComponents: .date)
            TextField("Bill / Account Number", text: $billNumber)
        }
    }

    private var amountsSection: some View {
        Section("Amounts") {
            HStack {
                Text("$")
                TextField("Total Billed *", text: $totalBilled).keyboardType(.decimalPad)
            }
            HStack {
                Text("$")
                TextField("Insurance Adjustment", text: $insuranceAdjustment).keyboardType(.decimalPad)
            }
            HStack {
                Text("$")
                TextField("Insurance Paid", text: $insurancePaid).keyboardType(.decimalPad)
            }
            HStack {
                Text("$")
                TextField("Your Responsibility", text: $patientResponsibility).keyboardType(.decimalPad)
            }
            if calculatedResponsibility > 0 && patientResponsibility.isEmpty {
                Text("Calculated: $\(String(format: "%.2f", calculatedResponsibility))")
                    .font(.caption).foregroundStyle(ClearBillTheme.trustTeal)
            }
            Toggle("Has Due Date", isOn: $hasDueDate)
            if hasDueDate {
                DatePicker("Due Date", selection: Binding(get: { dueDate ?? Date() }, set: { dueDate = $0 }), displayedComponents: .date)
            }
        }
    }

    private var calculatedResponsibility: Double {
        let total = Double(totalBilled) ?? 0
        let adj = Double(insuranceAdjustment) ?? 0
        let paid = Double(insurancePaid) ?? 0
        return total - adj - paid
    }

    private var lineItemsSection: some View {
        Section {
            HStack {
                Text("Add line items for more accurate error checking")
                    .font(.caption).foregroundStyle(.secondary)
                Spacer()
                // m3: CPT code tooltip
                Button { showCPTInfo = true } label: {
                    Image(systemName: "questionmark.circle")
                        .foregroundStyle(ClearBillTheme.trustTeal)
                }
                .popover(isPresented: $showCPTInfo) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Where do I find CPT codes?").font(.headline)
                        Text("CPT codes are 5-digit numbers found on your itemized bill or Explanation of Benefits (EOB). They identify specific medical procedures.")
                        Text("• Look for columns labeled \"CPT\", \"HCPCS\", or \"Procedure Code\"")
                        Text("• Call your provider's billing department and ask for an itemized bill with CPT codes")
                        Text("• Your EOB from insurance will also list them")
                    }
                    .font(.callout)
                    .padding()
                    .frame(maxWidth: 320)
                    .presentationCompactAdaptation(.popover)
                }
            }
            ForEach($lineItems) { $item in
                LineItemEditRow(item: $item, onDelete: {
                    lineItems.removeAll { $0.id == item.id }
                })
            }
            Button("➕ Add Line Item") {
                lineItems.append(LineItemDraft(sortOrder: lineItems.count))
            }
        } header: {
            Text("Line Items")
        }
    }

    private var insuranceSection: some View {
        Section("Insurance Details") {
            Picker("Network Status", selection: $networkStatus) {
                ForEach(NetworkStatus.allCases) { Text($0.rawValue).tag($0) }
            }
            Picker("Emergency?", selection: Binding(
                get: { isEmergency.map { $0 ? "Yes" : "No" } ?? "Not sure" },
                set: { isEmergency = $0 == "Yes" ? true : $0 == "No" ? false : nil }
            )) {
                Text("Yes").tag("Yes")
                Text("No").tag("No")
                Text("Not sure").tag("Not sure")
            }
            Toggle("EOB Received", isOn: $hasEOB)
        }
    }

    private var notesSection: some View {
        Section("Notes & Tags") {
            TextField("Notes", text: $notes, axis: .vertical).lineLimit(3...6)
            FlowLayout(spacing: 8) {
                ForEach(availableTags, id: \.self) { tag in
                    TagChip(tag: tag, isSelected: selectedTags.contains(tag)) {
                        if selectedTags.contains(tag) { selectedTags.remove(tag) }
                        else { selectedTags.insert(tag) }
                    }
                }
            }
        }
    }

    private var saveSection: some View {
        Section {
            Button("Save Bill") { saveBill(andCheck: false) }
                .disabled(providerName.isEmpty || totalBilled.isEmpty)
            Button("Save & Check for Errors") { saveBill(andCheck: true) }
                .disabled(providerName.isEmpty || totalBilled.isEmpty)
                .foregroundStyle(ClearBillTheme.trustTeal)
        }
    }

    private func saveBill(andCheck: Bool) {
        let bill = Bill(
            providerName: providerName,
            providerType: providerType,
            facilityName: facilityName.isEmpty ? nil : facilityName,
            serviceDate: serviceDate,
            billDate: billDate,
            billNumber: billNumber.isEmpty ? nil : billNumber,
            totalBilled: Double(totalBilled) ?? 0,
            insuranceAdjustment: Double(insuranceAdjustment) ?? 0,
            insurancePaid: Double(insurancePaid) ?? 0,
            patientResponsibility: Double(patientResponsibility) ?? calculatedResponsibility,
            dueDate: hasDueDate ? (dueDate ?? Date()) : nil,
            networkStatus: networkStatus,
            isEmergency: isEmergency,
            surpriseBillNotice: surpriseBillNotice,
            hasEOB: hasEOB,
            notes: notes.isEmpty ? nil : notes,
            tags: Array(selectedTags)
        )
        modelContext.insert(bill)

        for draft in lineItems {
            let item = LineItem(
                cptCode: draft.cptCode.isEmpty ? nil : draft.cptCode,
                description: draft.description,
                quantity: draft.quantity,
                unitCharge: Double(draft.unitCharge) ?? 0,
                revenueCode: draft.revenueCode.isEmpty ? nil : draft.revenueCode,
                sortOrder: draft.sortOrder
            )
            item.totalCharge = Double(draft.quantity) * (Double(draft.unitCharge) ?? 0)
            item.bill = bill
            modelContext.insert(item)
        }

        // M8: Schedule notifications for due date
        if let due = bill.dueDate {
            // c1: Request notification permission on first bill save with due date
            NotificationService.requestPermission()
            for daysBefore in [30, 14, 7, 3, 1] {
                NotificationService.scheduleBillReminder(
                    billId: bill.id,
                    providerName: bill.providerName,
                    amount: bill.patientResponsibility,
                    dueDate: due,
                    daysBefore: daysBefore
                )
            }
        }

        if andCheck {
            savedBill = bill
            showErrorChecker = true
        } else {
            onSave()
        }
    }
}

struct LineItemDraft: Identifiable {
    let id = UUID()
    var cptCode = ""
    var description = ""
    var quantity = 1
    var unitCharge = ""
    var revenueCode = ""
    var sortOrder: Int
}

struct LineItemEditRow: View {
    @Binding var item: LineItemDraft
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                TextField("CPT Code", text: $item.cptCode)
                    .frame(width: 100)
                    .textFieldStyle(.roundedBorder)
                    .font(.caption.monospaced())
                TextField("Description", text: $item.description)
                    .textFieldStyle(.roundedBorder)
            }
            HStack {
                Stepper("Qty: \(item.quantity)", value: $item.quantity, in: 1...99)
                Spacer()
                Text("$")
                TextField("Unit $", text: $item.unitCharge)
                    .keyboardType(.decimalPad)
                    .frame(width: 80)
                    .textFieldStyle(.roundedBorder)
            }
            let total = Double(item.quantity) * (Double(item.unitCharge) ?? 0)
            if total > 0 {
                Text("Total: $\(String(format: "%.2f", total))").font(.caption).foregroundStyle(ClearBillTheme.trustTeal)
            }
            Button("Remove", role: .destructive, action: onDelete).font(.caption)
        }
        .padding(.vertical, 4)
    }
}

struct TagChip: View {
    let tag: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(tag)
                .font(.caption)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(isSelected ? ClearBillTheme.trustTeal : Color(.systemGray5))
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = flowLayout(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = flowLayout(proposal: ProposedViewSize(width: bounds.width, height: bounds.height), subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }

    private func flowLayout(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth && x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
        }

        return (CGSize(width: maxWidth, height: y + rowHeight), positions)
    }
}
