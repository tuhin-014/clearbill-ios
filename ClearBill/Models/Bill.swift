import Foundation
import SwiftData

@Model
final class Bill {
    var id: UUID
    var providerName: String
    var providerTypeRaw: String
    var facilityName: String?
    var serviceDate: Date
    var billDate: Date
    var billNumber: String?
    var totalBilled: Double
    var insuranceAdjustment: Double
    var insurancePaid: Double
    var patientResponsibility: Double
    var dueDate: Date?
    var networkStatusRaw: String
    var isEmergency: Bool?
    var surpriseBillNotice: Bool?
    var hasEOB: Bool
    var notes: String?
    var tags: [String]
    var statusRaw: String
    var errorCheckRun: Bool
    var createdAt: Date
    var updatedAt: Date

    @Relationship(deleteRule: .cascade, inverse: \LineItem.bill)
    var lineItems: [LineItem]

    @Relationship(deleteRule: .cascade, inverse: \BillError.bill)
    var errors: [BillError]

    @Relationship(deleteRule: .cascade, inverse: \EOBEntry.bill)
    var eobEntries: [EOBEntry]

    @Relationship(deleteRule: .cascade, inverse: \DisputeLetter.bill)
    var disputeLetters: [DisputeLetter]

    @Relationship(deleteRule: .cascade, inverse: \ItemizedBillRequest.bill)
    var itemizedBillRequests: [ItemizedBillRequest]

    @Relationship(deleteRule: .cascade, inverse: \SavingsEntry.bill)
    var savingsEntries: [SavingsEntry]

    var providerType: ProviderType {
        get { ProviderType(rawValue: providerTypeRaw) ?? .other }
        set { providerTypeRaw = newValue.rawValue }
    }

    var networkStatus: NetworkStatus {
        get { NetworkStatus(rawValue: networkStatusRaw) ?? .unknown }
        set { networkStatusRaw = newValue.rawValue }
    }

    var status: BillStatus {
        get { BillStatus(rawValue: statusRaw) ?? .new }
        set { statusRaw = newValue.rawValue }
    }

    var calculatedResponsibility: Double {
        totalBilled - insuranceAdjustment - insurancePaid
    }

    var errorCount: Int { errors.count }
    var potentialSavings: Double { errors.reduce(0) { $0 + $1.potentialSavings } }

    var dueDateUrgency: DueDateUrgency {
        guard let dueDate else { return .none }
        let days = Calendar.current.dateComponents([.day], from: Date(), to: dueDate).day ?? 0
        if days < 0 { return .overdue }
        if days < 14 { return .soon }
        return .plenty
    }

    enum DueDateUrgency {
        case none, plenty, soon, overdue
    }

    init(
        providerName: String,
        providerType: ProviderType = .other,
        facilityName: String? = nil,
        serviceDate: Date,
        billDate: Date = Date(),
        billNumber: String? = nil,
        totalBilled: Double = 0,
        insuranceAdjustment: Double = 0,
        insurancePaid: Double = 0,
        patientResponsibility: Double = 0,
        dueDate: Date? = nil,
        networkStatus: NetworkStatus = .unknown,
        isEmergency: Bool? = nil,
        surpriseBillNotice: Bool? = nil,
        hasEOB: Bool = false,
        notes: String? = nil,
        tags: [String] = [],
        status: BillStatus = .new
    ) {
        self.id = UUID()
        self.providerName = providerName
        self.providerTypeRaw = providerType.rawValue
        self.facilityName = facilityName
        self.serviceDate = serviceDate
        self.billDate = billDate
        self.billNumber = billNumber
        self.totalBilled = totalBilled
        self.insuranceAdjustment = insuranceAdjustment
        self.insurancePaid = insurancePaid
        self.patientResponsibility = patientResponsibility
        self.dueDate = dueDate
        self.networkStatusRaw = networkStatus.rawValue
        self.isEmergency = isEmergency
        self.surpriseBillNotice = surpriseBillNotice
        self.hasEOB = hasEOB
        self.notes = notes
        self.tags = tags
        self.statusRaw = status.rawValue
        self.errorCheckRun = false
        self.createdAt = Date()
        self.updatedAt = Date()
        self.lineItems = []
        self.errors = []
        self.eobEntries = []
        self.disputeLetters = []
        self.itemizedBillRequests = []
        self.savingsEntries = []
    }
}
