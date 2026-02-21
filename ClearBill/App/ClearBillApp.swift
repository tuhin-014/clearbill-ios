import SwiftUI
import SwiftData

@main
struct ClearBillApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [
            Bill.self,
            LineItem.self,
            BillError.self,
            EOBEntry.self,
            EOBLineItem.self,
            DisputeLetter.self,
            ItemizedBillRequest.self,
            SavingsEntry.self,
            UserProfile.self,
        ])
    }
}
