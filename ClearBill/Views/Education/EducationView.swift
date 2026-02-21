import SwiftUI

struct EducationView: View {
    @State private var searchText = ""
    @State private var bookmarked: Set<Int> = []

    private var filteredCards: [EducationCard] {
        if searchText.isEmpty { return EducationData.cards }
        let q = searchText.lowercased()
        return EducationData.cards.filter { $0.title.lowercased().contains(q) || $0.content.lowercased().contains(q) }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                TextField("Search topics...", text: $searchText)
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal)

                ForEach(filteredCards) { card in
                    EducationCardView(card: card, isBookmarked: bookmarked.contains(card.id)) {
                        if bookmarked.contains(card.id) { bookmarked.remove(card.id) }
                        else { bookmarked.insert(card.id) }
                    }
                }
            }
            .padding(.vertical)
        }
        .navigationTitle("Education")
    }
}

struct EducationCardView: View {
    let card: EducationCard
    let isBookmarked: Bool
    let onBookmark: () -> Void
    @State private var isExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: card.icon)
                    .font(.title2)
                    .foregroundStyle(ClearBillTheme.trustTeal)
                Text(card.title)
                    .font(.headline)
                Spacer()
                Button(action: onBookmark) {
                    Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
                        .foregroundStyle(isBookmarked ? ClearBillTheme.warmGold : ClearBillTheme.slateGray)
                }
            }

            Text(card.content)
                .font(.body)
                .foregroundStyle(.secondary)
                .lineLimit(isExpanded ? nil : 3)

            Button(isExpanded ? "Show less" : "Read more") {
                withAnimation { isExpanded.toggle() }
            }
            .font(.caption)
            .foregroundStyle(ClearBillTheme.trustTeal)

            if isExpanded {
                ShareLink(item: "\(card.title)\n\n\(card.content)\n\n— ClearBill") {
                    Label("Share this tip", systemImage: "square.and.arrow.up")
                        .font(.caption)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 4)
        .padding(.horizontal)
    }
}
