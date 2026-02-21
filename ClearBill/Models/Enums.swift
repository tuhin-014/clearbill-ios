import Foundation

enum InsuranceType: String, Codable, CaseIterable, Identifiable {
    case employer = "Employer"
    case marketplace = "Marketplace (ACA)"
    case medicare = "Medicare"
    case medicaid = "Medicaid"
    case uninsured = "Uninsured"
    case other = "Other"
    var id: String { rawValue }
}

enum PlanType: String, Codable, CaseIterable, Identifiable {
    case hmo = "HMO"
    case ppo = "PPO"
    case epo = "EPO"
    case pos = "POS"
    case hdhp = "HDHP"
    case unknown = "Don't Know"
    var id: String { rawValue }
}

enum ProviderType: String, Codable, CaseIterable, Identifiable {
    case hospital = "Hospital"
    case physician = "Physician"
    case lab = "Lab"
    case imaging = "Imaging"
    case pharmacy = "Pharmacy"
    case ambulance = "Ambulance"
    case other = "Other"
    var id: String { rawValue }
}

enum NetworkStatus: String, Codable, CaseIterable, Identifiable {
    case inNetwork = "In-Network"
    case outOfNetwork = "Out-of-Network"
    case unknown = "Don't Know"
    var id: String { rawValue }
}

enum BillStatus: String, Codable, CaseIterable, Identifiable {
    case new = "New"
    case reviewed = "Reviewed"
    case disputed = "Disputed"
    case resolved = "Resolved"
    case paid = "Paid"
    var id: String { rawValue }

    var color: String {
        switch self {
        case .new: return "slateGray"
        case .reviewed: return "trustTeal"
        case .disputed: return "warningAmber"
        case .resolved: return "savingsGreen"
        case .paid: return "savingsGreen"
        }
    }
}

enum ErrorType: String, Codable, CaseIterable, Identifiable {
    case duplicate = "Duplicate Charge"
    case unbundling = "Unbundling"
    case overpriced = "Overpriced Item"
    case quantity = "Quantity Error"
    case balanceBilling = "Balance Billing"
    var id: String { rawValue }

    var icon: String {
        switch self {
        case .duplicate: return "doc.on.doc"
        case .unbundling: return "link.badge.plus"
        case .overpriced: return "dollarsign.arrow.circlepath"
        case .quantity: return "number"
        case .balanceBilling: return "exclamationmark.shield"
        }
    }
}

enum DisputeTemplateType: String, Codable, CaseIterable, Identifiable {
    case billingError = "Billing Error"
    case overcharge = "Overcharge"
    case balanceBilling = "Balance Billing"
    case eobDiscrepancy = "EOB Discrepancy"
    case general = "General"
    var id: String { rawValue }
}

enum DisputeOutcome: String, Codable, CaseIterable, Identifiable {
    case adjusted = "Adjusted"
    case denied = "Denied"
    case partial = "Partial"
    case pending = "Pending"
    var id: String { rawValue }
}

enum SavingsType: String, Codable, CaseIterable, Identifiable {
    case errorCorrection = "Error Correction"
    case negotiation = "Negotiation"
    case charityCare = "Charity Care"
    case priceAdjustment = "Price Adjustment"
    case other = "Other"
    var id: String { rawValue }
}

enum AppTheme: String, Codable, CaseIterable, Identifiable {
    case system = "System"
    case light = "Light"
    case dark = "Dark"
    var id: String { rawValue }
}

enum USRegion: String, Codable, CaseIterable, Identifiable {
    case northeast = "Northeast"
    case southeast = "Southeast"
    case midwest = "Midwest"
    case southwest = "Southwest"
    case west = "West"
    case pacific = "Pacific"
    var id: String { rawValue }
}
