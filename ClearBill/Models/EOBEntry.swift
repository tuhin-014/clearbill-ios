import Foundation
import SwiftData

@Model
final class EOBEntry {
    var id: UUID
    var bill: Bill?
    var eobDate: Date
    var claimNumber: String?
    var totalBilled: Double
    var totalAllowed: Double
    var totalInsurancePaid: Double
    var totalPatientResponsibility: Double
    var createdAt: Date

    @Relationship(deleteRule: .cascade, inverse: \EOBLineItem.eobEntry)
    var lineItems: [EOBLineItem]

    init(
        eobDate: Date = Date(),
        claimNumber: String? = nil,
        totalBilled: Double = 0,
        totalAllowed: Double = 0,
        totalInsurancePaid: Double = 0,
        totalPatientResponsibility: Double = 0
    ) {
        self.id = UUID()
        self.eobDate = eobDate
        self.claimNumber = claimNumber
        self.totalBilled = totalBilled
        self.totalAllowed = totalAllowed
        self.totalInsurancePaid = totalInsurancePaid
        self.totalPatientResponsibility = totalPatientResponsibility
        self.createdAt = Date()
        self.lineItems = []
    }
}

@Model
final class EOBLineItem {
    var id: UUID
    var eobEntry: EOBEntry?
    var lineItemId: UUID?
    var cptCode: String?
    var itemDescription: String
    var billedAmount: Double
    var allowedAmount: Double
    var insurancePaid: Double
    var patientResponsibility: Double
    var denialCode: String?
    var denialReason: String?
    var sortOrder: Int

    init(
        cptCode: String? = nil,
        description: String = "",
        billedAmount: Double = 0,
        allowedAmount: Double = 0,
        insurancePaid: Double = 0,
        patientResponsibility: Double = 0,
        denialCode: String? = nil,
        denialReason: String? = nil,
        sortOrder: Int = 0
    ) {
        self.id = UUID()
        self.cptCode = cptCode
        self.itemDescription = description
        self.billedAmount = billedAmount
        self.allowedAmount = allowedAmount
        self.insurancePaid = insurancePaid
        self.patientResponsibility = patientResponsibility
        self.denialCode = denialCode
        self.denialReason = denialReason
        self.sortOrder = sortOrder
    }
}
