import SwiftUI

struct LearnHubView: View {
    var body: some View {
        List {
            NavigationLink(destination: EducationView()) {
                Label("Medical Billing Education", systemImage: "book.fill")
            }
            NavigationLink(destination: NegotiationGuideView()) {
                Label("Negotiation Guide", systemImage: "text.bubble")
            }
            NavigationLink(destination: NoSurprisesView()) {
                Label("No Surprises Act Checker", systemImage: "shield.checkered")
            }
            NavigationLink(destination: CharityCareView()) {
                Label("Charity Care Finder", systemImage: "heart.text.square")
            }
            NavigationLink(destination: ItemizedBillRequestView()) {
                Label("Itemized Bill Requester", systemImage: "doc.richtext")
            }
            NavigationLink(destination: FairPriceLookupView()) {
                Label("Fair Price Lookup", systemImage: "chart.bar")
            }
            NavigationLink(destination: DeadlineTrackerView()) {
                Label("Payment Deadline Tracker", systemImage: "calendar.badge.clock")
            }
        }
        .navigationTitle("Learn & Tools")
    }
}
