import SwiftUI
import SwiftData

struct MoreView: View {
    var body: some View {
        List {
            NavigationLink(destination: SettingsView()) {
                Label("Settings", systemImage: "gearshape.fill")
            }
            NavigationLink(destination: SavingsDashboardView()) {
                Label("Savings Dashboard", systemImage: "chart.pie")
            }
            NavigationLink(destination: ShareableCardsView()) {
                Label("Shareable Cards", systemImage: "square.and.arrow.up")
            }
            NavigationLink(destination: AllBillsView()) {
                Label("All Bills", systemImage: "list.bullet.rectangle")
            }
            NavigationLink(destination: AllDisputeLettersView()) {
                Label("All Dispute Letters", systemImage: "envelope.open")
            }
            Section("About") {
                Label("Your data never leaves this device", systemImage: "lock.shield")
                    .foregroundStyle(ClearBillTheme.savingsGreen)
                HStack { Text("Version"); Spacer(); Text("1.0.0").foregroundStyle(.secondary) }
                HStack { Text("Publisher"); Spacer(); Text("VertexLab Solutions").foregroundStyle(.secondary) }
            }
        }
        .navigationTitle("More")
    }
}

struct AllBillsView: View {
    @Query(sort: \Bill.createdAt, order: .reverse) private var bills: [Bill]

    var body: some View {
        List(bills, id: \.id) { bill in
            NavigationLink(destination: BillDetailView(bill: bill)) {
                VStack(alignment: .leading) {
                    Text(bill.providerName).font(.headline)
                    HStack {
                        Text(bill.serviceDate, style: .date).font(.caption)
                        Spacer()
                        Text("$\(String(format: "%.2f", bill.totalBilled))").font(.subheadline.bold())
                    }
                }
            }
        }
        .navigationTitle("All Bills")
        .overlay {
            if bills.isEmpty {
                ContentUnavailableView("No Bills", systemImage: "doc.text", description: Text("Add your first bill to get started"))
            }
        }
    }
}

struct AllDisputeLettersView: View {
    @Query(sort: \DisputeLetter.createdAt, order: .reverse) private var letters: [DisputeLetter]

    var body: some View {
        List(letters, id: \.id) { letter in
            NavigationLink(destination: LetterDetailView(letter: letter)) {
                VStack(alignment: .leading) {
                    Text(letter.templateType.rawValue).font(.headline)
                    Text(letter.patientName).font(.subheadline).foregroundStyle(.secondary)
                    Text(letter.createdAt, style: .date).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("Dispute Letters")
        .overlay {
            if letters.isEmpty {
                ContentUnavailableView("No Letters", systemImage: "envelope", description: Text("Generate your first dispute letter"))
            }
        }
    }
}

struct LetterDetailView: View {
    let letter: DisputeLetter

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text(letter.letterContent)
                    .font(.system(.body, design: .monospaced))
                    .padding()
                HStack {
                    Button { UIPasteboard.general.string = letter.letterContent } label: {
                        Label("Copy", systemImage: "doc.on.clipboard")
                    }.buttonStyle(.borderedProminent).tint(ClearBillTheme.trustTeal)
                    ShareLink(item: letter.letterContent) {
                        Label("Share", systemImage: "square.and.arrow.up")
                    }.buttonStyle(.bordered)
                }
            }
            .padding()
        }
        .navigationTitle(letter.templateType.rawValue)
    }
}
