import Foundation
import SwiftData

@Model
final class LineItem {
    var id: UUID
    var bill: Bill?
    var cptCode: String?
    var itemDescription: String
    var quantity: Int
    var unitCharge: Double
    var totalCharge: Double
    var revenueCode: String?
    var sortOrder: Int
    var createdAt: Date

    init(
        cptCode: String? = nil,
        description: String = "",
        quantity: Int = 1,
        unitCharge: Double = 0,
        revenueCode: String? = nil,
        sortOrder: Int = 0
    ) {
        self.id = UUID()
        self.cptCode = cptCode
        self.itemDescription = description
        self.quantity = quantity
        self.unitCharge = unitCharge
        self.totalCharge = Double(quantity) * unitCharge
        self.revenueCode = revenueCode
        self.sortOrder = sortOrder
        self.createdAt = Date()
    }
}
