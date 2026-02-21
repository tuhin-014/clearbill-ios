import Foundation
import SwiftData

@Model
final class ItemizedBillRequest {
    var id: UUID
    var bill: Bill?
    var sentDate: Date?
    var followUpDate: Date?
    var responseReceived: Bool
    var responseDate: Date?
    var createdAt: Date

    init() {
        self.id = UUID()
        self.responseReceived = false
        self.createdAt = Date()
    }
}
