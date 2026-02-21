import Foundation
import SwiftData

@Model
final class BillError {
    var id: UUID
    var bill: Bill?
    var lineItemId: UUID?
    var errorTypeRaw: String
    var title: String
    var errorDescription: String
    var potentialSavings: Double
    var relatedCptCodes: [String]
    var isResolved: Bool
    var resolution: String?
    var createdAt: Date

    var errorType: ErrorType {
        get { ErrorType(rawValue: errorTypeRaw) ?? .duplicate }
        set { errorTypeRaw = newValue.rawValue }
    }

    init(
        errorType: ErrorType,
        title: String,
        description: String,
        potentialSavings: Double = 0,
        relatedCptCodes: [String] = [],
        lineItemId: UUID? = nil
    ) {
        self.id = UUID()
        self.errorTypeRaw = errorType.rawValue
        self.title = title
        self.errorDescription = description
        self.potentialSavings = potentialSavings
        self.relatedCptCodes = relatedCptCodes
        self.lineItemId = lineItemId
        self.isResolved = false
        self.createdAt = Date()
    }
}
