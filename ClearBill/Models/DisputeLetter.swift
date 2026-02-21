import Foundation
import SwiftData

@Model
final class DisputeLetter {
    var id: UUID
    var bill: Bill?
    var templateTypeRaw: String
    var patientName: String
    var patientAddress: String?
    var letterContent: String
    var errorIds: [UUID]
    var sentDate: Date?
    var responseReceived: Bool
    var responseDate: Date?
    var outcomeRaw: String?
    var savedAmount: Double?
    var createdAt: Date

    var templateType: DisputeTemplateType {
        get { DisputeTemplateType(rawValue: templateTypeRaw) ?? .general }
        set { templateTypeRaw = newValue.rawValue }
    }

    var outcome: DisputeOutcome? {
        get { outcomeRaw.flatMap { DisputeOutcome(rawValue: $0) } }
        set { outcomeRaw = newValue?.rawValue }
    }

    init(
        templateType: DisputeTemplateType = .general,
        patientName: String = "",
        patientAddress: String? = nil,
        letterContent: String = "",
        errorIds: [UUID] = []
    ) {
        self.id = UUID()
        self.templateTypeRaw = templateType.rawValue
        self.patientName = patientName
        self.patientAddress = patientAddress
        self.letterContent = letterContent
        self.errorIds = errorIds
        self.responseReceived = false
        self.createdAt = Date()
    }
}
