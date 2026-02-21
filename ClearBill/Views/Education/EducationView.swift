import SwiftUI

struct EducationView: View {
    @State private var searchText = ""
    // M6: Persist bookmarks via @AppStorage
    @AppStorage("educationBookmarks") private var bookmarkedData: String = "[]"
    // m6: Helpful feedback storage
    @AppStorage("educationHelpful") private var helpfulData: String = "{}"

    private var bookmarked: Set<Int> {
        get {
            let ids = (try? JSONDecoder().decode([Int].self, from: Data(bookmarkedData.utf8))) ?? []
            return Set(ids)
        }
    }

    private func toggleBookmark(_ id: Int) {
        var set = bookmarked
        if set.contains(id) { set.remove(id) } else { set.insert(id) }
        if let data = try? JSONEncoder().encode(Array(set)), let str = String(data: data, encoding: .utf8) {
            bookmarkedData = str
        }
    }

    private var helpfulMap: [Int: Bool] {
        (try? JSONDecoder().decode([Int: Bool].self, from: Data(helpfulData.utf8))) ?? [:]
    }

    private func setHelpful(_ id: Int, _ value: Bool) {
        var map = helpfulMap
        map[id] = value
        if let data = try? JSONEncoder().encode(map), let str = String(data: data, encoding: .utf8) {
            helpfulData = str
        }
    }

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
                    EducationCardView(
                        card: card,
                        isBookmarked: bookmarked.contains(card.id),
                        helpfulVote: helpfulMap[card.id],
                        onBookmark: { toggleBookmark(card.id) },
                        onHelpful: { setHelpful(card.id, $0) }
                    )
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
    let helpfulVote: Bool?
    let onBookmark: () -> Void
    let onHelpful: (Bool) -> Void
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
                // m6: Was this helpful?
                HStack(spacing: 16) {
                    Text("Was this helpful?").font(.caption).foregroundStyle(.secondary)
                    Button { onHelpful(true) } label: {
                        Image(systemName: helpfulVote == true ? "hand.thumbsup.fill" : "hand.thumbsup")
                            .foregroundStyle(helpfulVote == true ? ClearBillTheme.savingsGreen : ClearBillTheme.slateGray)
                    }
                    Button { onHelpful(false) } label: {
                        Image(systemName: helpfulVote == false ? "hand.thumbsdown.fill" : "hand.thumbsdown")
                            .foregroundStyle(helpfulVote == false ? ClearBillTheme.alertCoral : ClearBillTheme.slateGray)
                    }
                    Spacer()
                    ShareLink(item: "\(card.title)\n\n\(card.content)\n\n— ClearBill") {
                        Label("Share this tip", systemImage: "square.and.arrow.up")
                            .font(.caption)
                    }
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
