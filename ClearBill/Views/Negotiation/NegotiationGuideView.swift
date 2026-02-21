import SwiftUI

struct NegotiationGuideView: View {
    var body: some View {
        List(NegotiationGuideData.guides) { guide in
            NavigationLink(destination: GuideDetailView(guide: guide)) {
                Label(guide.title, systemImage: guide.icon)
            }
        }
        .navigationTitle("Negotiation Guide")
    }
}

struct GuideDetailView: View {
    let guide: NegotiationGuide

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ForEach(guide.steps) { step in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(step.title).font(.headline)
                        Text(step.detail).font(.body).foregroundStyle(.secondary)
                        if let script = step.script {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Script:").font(.caption.bold()).foregroundStyle(ClearBillTheme.trustTeal)
                                Text("\"\(script)\"")
                                    .font(.body)
                                    .italic()
                                    .padding()
                                    .background(ClearBillTheme.softTeal)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                Button {
                                    UIPasteboard.general.string = script
                                } label: {
                                    Label("Copy Script", systemImage: "doc.on.clipboard")
                                        .font(.caption)
                                }
                            }
                        }
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .shadow(color: .black.opacity(0.05), radius: 4)
                }
            }
            .padding()
        }
        .navigationTitle(guide.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
