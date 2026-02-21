import Foundation
import SwiftData

@Model
final class UserProfile {
    var id: UUID
    var insuranceTypeRaw: String?
    var planTypeRaw: String?
    var annualDeductible: Double?
    var outOfPocketMax: Double?
    var coinsuranceRate: Double?
    var insuranceCompany: String?
    var memberId: String?
    var groupNumber: String?
    var patientName: String?
    var patientAddress: String?
    var patientPhone: String?
    var patientEmail: String?
    var householdSize: Int?
    var householdIncome: Double?
    var state: String?
    var regionRaw: String?
    var onboardingCompletedAt: Date?
    var themeRaw: String
    var notificationsEnabled: Bool
    var billDueReminders: Bool
    var disputeFollowUps: Bool
    var savingsMilestones: Bool
    var weeklyTips: Bool
    var quietHoursStart: Int
    var quietHoursEnd: Int
    var createdAt: Date
    var updatedAt: Date

    var insuranceType: InsuranceType? {
        get { insuranceTypeRaw.flatMap { InsuranceType(rawValue: $0) } }
        set { insuranceTypeRaw = newValue?.rawValue }
    }

    var planType: PlanType? {
        get { planTypeRaw.flatMap { PlanType(rawValue: $0) } }
        set { planTypeRaw = newValue?.rawValue }
    }

    var region: USRegion? {
        get { regionRaw.flatMap { USRegion(rawValue: $0) } }
        set { regionRaw = newValue?.rawValue }
    }

    var theme: AppTheme {
        get { AppTheme(rawValue: themeRaw) ?? .system }
        set { themeRaw = newValue.rawValue }
    }

    init() {
        self.id = UUID()
        self.coinsuranceRate = 0.20
        self.themeRaw = AppTheme.system.rawValue
        self.notificationsEnabled = true
        self.billDueReminders = true
        self.disputeFollowUps = true
        self.savingsMilestones = true
        self.weeklyTips = false
        self.quietHoursStart = 22
        self.quietHoursEnd = 8
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}
