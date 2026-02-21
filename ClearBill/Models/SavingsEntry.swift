import Foundation
import SwiftData

@Model
final class SavingsEntry {
    var id: UUID
    var bill: Bill?
    var disputeLetterId: UUID?
    var providerName: String
    var originalAmount: Double
    var finalAmount: Double
    var savingsAmount: Double
    var savingsTypeRaw: String
    var date: Date
    var notes: String?
    var createdAt: Date

    var savingsType: SavingsType {
        get { SavingsType(rawValue: savingsTypeRaw) ?? .other }
        set { savingsTypeRaw = newValue.rawValue }
    }

    init(
        providerName: String = "",
        originalAmount: Double = 0,
        finalAmount: Double = 0,
        savingsType: SavingsType = .other,
        date: Date = Date(),
        notes: String? = nil
    ) {
        self.id = UUID()
        self.providerName = providerName
        self.originalAmount = originalAmount
        self.finalAmount = finalAmount
        self.savingsAmount = originalAmount - finalAmount
        self.savingsTypeRaw = savingsType.rawValue
        self.date = date
        self.notes = notes
        self.createdAt = Date()
    }
}
