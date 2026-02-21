import SwiftUI
import SwiftData

struct SettingsView: View {
    @Query private var profiles: [UserProfile]
    @Query private var bills: [Bill]
    @Query private var savingsEntries: [SavingsEntry]
    @Environment(\.modelContext) private var modelContext
    @State private var showDeleteConfirm = false
    @State private var deleteText = ""

    private var profile: UserProfile? { profiles.first }

    // m9: Export data
    private var jsonExport: String {
        var export: [[String: Any]] = []
        for bill in bills {
            export.append([
                "provider": bill.providerName,
                "totalBilled": bill.totalBilled,
                "patientResponsibility": bill.patientResponsibility,
                "serviceDate": bill.serviceDate.ISO8601Format(),
                "status": bill.status.rawValue,
            ])
        }
        if let data = try? JSONSerialization.data(withJSONObject: export, options: .prettyPrinted),
           let str = String(data: data, encoding: .utf8) {
            return str
        }
        return "[]"
    }

    private var csvExport: String {
        var csv = "Provider,Total Billed,Patient Responsibility,Service Date,Status\n"
        for bill in bills {
            csv += "\"\(bill.providerName)\",\(bill.totalBilled),\(bill.patientResponsibility),\(bill.serviceDate.ISO8601Format()),\(bill.status.rawValue)\n"
        }
        return csv
    }

    var body: some View {
        Form {
            insuranceSection
            personalInfoSection
            charityCareSection
            appearanceSection
            notificationSection
            dataSection
            privacySection
            aboutSection
        }
        .navigationTitle("Settings")
        .alert("Delete All Data", isPresented: $showDeleteConfirm) {
            TextField("Type DELETE", text: $deleteText)
            Button("Delete", role: .destructive) {
                if deleteText == "DELETE" { clearAllData() }
            }
            Button("Cancel", role: .cancel) { deleteText = "" }
        } message: {
            Text("This will permanently delete all bills, letters, and savings. Type DELETE to confirm.")
        }
    }

    private var insuranceSection: some View {
        Section("🏥 Insurance Profile") {
            if let profile {
                Picker("Insurance Type", selection: Binding(
                    get: { profile.insuranceType ?? .other },
                    set: { profile.insuranceType = $0 }
                )) { ForEach(InsuranceType.allCases) { Text($0.rawValue).tag($0) } }

                Picker("Plan Type", selection: Binding(
                    get: { profile.planType ?? .unknown },
                    set: { profile.planType = $0 }
                )) { ForEach(PlanType.allCases) { Text($0.rawValue).tag($0) } }

                numberField("Annual Deductible", value: Binding(
                    get: { profile.annualDeductible.map { String(format: "%.0f", $0) } ?? "" },
                    set: { profile.annualDeductible = Double($0) }
                ))
                numberField("Out-of-Pocket Max", value: Binding(
                    get: { profile.outOfPocketMax.map { String(format: "%.0f", $0) } ?? "" },
                    set: { profile.outOfPocketMax = Double($0) }
                ))
                numberField("Coinsurance Rate (%)", value: Binding(
                    get: { profile.coinsuranceRate.map { String(format: "%.0f", $0 * 100) } ?? "20" },
                    set: { profile.coinsuranceRate = (Double($0) ?? 20) / 100 }
                ))

                TextField("Insurance Company", text: Binding(
                    get: { profile.insuranceCompany ?? "" },
                    set: { profile.insuranceCompany = $0.isEmpty ? nil : $0 }
                ))
                TextField("Member ID", text: Binding(
                    get: { profile.memberId ?? "" },
                    set: { profile.memberId = $0.isEmpty ? nil : $0 }
                ))
            }
        }
    }

    private var personalInfoSection: some View {
        Section("👤 Personal Info (for letters)") {
            if let profile {
                TextField("Name", text: Binding(get: { profile.patientName ?? "" }, set: { profile.patientName = $0.isEmpty ? nil : $0 }))
                TextField("Address", text: Binding(get: { profile.patientAddress ?? "" }, set: { profile.patientAddress = $0.isEmpty ? nil : $0 }))
                TextField("Phone", text: Binding(get: { profile.patientPhone ?? "" }, set: { profile.patientPhone = $0.isEmpty ? nil : $0 }))
                TextField("Email", text: Binding(get: { profile.patientEmail ?? "" }, set: { profile.patientEmail = $0.isEmpty ? nil : $0 }))
            }
        }
    }

    private var charityCareSection: some View {
        Section("💰 Charity Care Profile") {
            if let profile {
                Stepper("Household Size: \(profile.householdSize ?? 1)", value: Binding(
                    get: { profile.householdSize ?? 1 },
                    set: { profile.householdSize = $0 }
                ), in: 1...15)
                numberField("Annual Income", value: Binding(
                    get: { profile.householdIncome.map { String(format: "%.0f", $0) } ?? "" },
                    set: { profile.householdIncome = Double($0) }
                ))
                TextField("State", text: Binding(
                    get: { profile.state ?? "" },
                    set: { profile.state = $0.isEmpty ? nil : $0 }
                ))
            }
        }
    }

    private var appearanceSection: some View {
        Section("🎨 Appearance") {
            if let profile {
                Picker("Theme", selection: Binding(get: { profile.theme }, set: { profile.theme = $0 })) {
                    ForEach(AppTheme.allCases) { Text($0.rawValue).tag($0) }
                }
            }
        }
    }

    private var notificationSection: some View {
        Section("🔔 Notifications") {
            if let profile {
                Toggle("Notifications Enabled", isOn: Binding(get: { profile.notificationsEnabled }, set: { profile.notificationsEnabled = $0 }))
                Toggle("Bill Due Reminders", isOn: Binding(get: { profile.billDueReminders }, set: { profile.billDueReminders = $0 }))
                Toggle("Dispute Follow-ups", isOn: Binding(get: { profile.disputeFollowUps }, set: { profile.disputeFollowUps = $0 }))
                Toggle("Savings Milestones", isOn: Binding(get: { profile.savingsMilestones }, set: { profile.savingsMilestones = $0 }))
                Toggle("Weekly Tips", isOn: Binding(get: { profile.weeklyTips }, set: { profile.weeklyTips = $0 }))
            }
        }
    }

    // m9: Export with ShareLink + CSV option
    private var dataSection: some View {
        Section("💾 Data") {
            ShareLink("Export as JSON", item: jsonExport, preview: SharePreview("ClearBill Data (JSON)"))
            ShareLink("Export as CSV", item: csvExport, preview: SharePreview("ClearBill Data (CSV)"))
            Button("Clear All Data", role: .destructive) { showDeleteConfirm = true }
        }
    }

    // c3: Privacy policy link
    private var privacySection: some View {
        Section("🔒 Privacy") {
            Label("Your data never leaves this device", systemImage: "lock.shield")
                .foregroundStyle(ClearBillTheme.savingsGreen)
            Text("ClearBill collects no data. Everything stays on your device. We don't know who you are, what bills you have, or how much you save.")
                .font(.caption)
                .foregroundStyle(.secondary)
            Link(destination: URL(string: "https://vertexlabsolutions.com/clearbill/privacy")!) {
                Label("Privacy Policy", systemImage: "doc.text")
            }
        }
    }

    private var aboutSection: some View {
        Section("ℹ️ About") {
            HStack { Text("Version"); Spacer(); Text("1.0.0").foregroundStyle(.secondary) }
            HStack { Text("Publisher"); Spacer(); Text("VertexLab Solutions").foregroundStyle(.secondary) }
        }
    }

    private func numberField(_ label: String, value: Binding<String>) -> some View {
        HStack { Text("$"); TextField(label, text: value).keyboardType(.decimalPad) }
    }

    private func clearAllData() {
        for bill in bills { modelContext.delete(bill) }
        for entry in savingsEntries { modelContext.delete(entry) }
    }
}
