import Foundation

struct BundlingRule {
    let separateCodes: [String]
    let bundledCode: String
    let description: String
    let savingsEstimate: Double?
}

struct BundlingRulesData {
    static let rules: [BundlingRule] = [
        BundlingRule(separateCodes: ["99213", "99214"], bundledCode: "99214", description: "Conflicting E/M levels — cannot bill both on same date", savingsEstimate: 150),
        BundlingRule(separateCodes: ["82374", "82435", "82565", "82947", "84132", "84295", "84520"], bundledCode: "80048", description: "Basic Metabolic Panel should be billed as a single panel, not individual tests", savingsEstimate: 200),
        BundlingRule(separateCodes: ["85025", "85027"], bundledCode: "85025", description: "CBC with and without differential should be billed as one test", savingsEstimate: 50),
        BundlingRule(separateCodes: ["80061", "82465", "83718", "84478"], bundledCode: "80061", description: "Lipid panel should be billed as a panel, not separate tests", savingsEstimate: 150),
        BundlingRule(separateCodes: ["29881", "29880"], bundledCode: "29881", description: "Knee arthroscopy procedures should not be separately billed", savingsEstimate: 2000),
        BundlingRule(separateCodes: ["43239", "43235"], bundledCode: "43239", description: "Upper GI endoscopy with biopsy includes the diagnostic endoscopy", savingsEstimate: 800),
        BundlingRule(separateCodes: ["99201", "99202"], bundledCode: "99202", description: "Cannot bill two new patient E/M levels on same date", savingsEstimate: 100),
        BundlingRule(separateCodes: ["36415", "36416"], bundledCode: "36415", description: "Venipuncture methods should not be billed together", savingsEstimate: 30),
        BundlingRule(separateCodes: ["29826", "29827"], bundledCode: "29827", description: "Shoulder arthroscopy procedures overlap", savingsEstimate: 1500),
        BundlingRule(separateCodes: ["88305", "88304"], bundledCode: "88305", description: "Pathology exam levels should not be duplicated for same specimen", savingsEstimate: 100),
        BundlingRule(separateCodes: ["27447", "27486"], bundledCode: "27447", description: "Total knee replacement includes component procedures", savingsEstimate: 5000),
        BundlingRule(separateCodes: ["58661", "58660"], bundledCode: "58661", description: "Laparoscopic procedures include diagnostic component", savingsEstimate: 1200),
        BundlingRule(separateCodes: ["93000", "93005", "93010"], bundledCode: "93000", description: "ECG with interpretation includes tracing and interpretation components", savingsEstimate: 100),
        BundlingRule(separateCodes: ["71046", "71045"], bundledCode: "71046", description: "Chest X-ray 2-view includes single view", savingsEstimate: 75),
        BundlingRule(separateCodes: ["99291", "99292"], bundledCode: "99291", description: "Critical care time is additive, check total minutes", savingsEstimate: nil),
        BundlingRule(separateCodes: ["82043", "82044"], bundledCode: "82043", description: "Urine microalbumin methods should not be duplicated", savingsEstimate: 40),
        BundlingRule(separateCodes: ["76817", "76856"], bundledCode: "76856", description: "Pelvic ultrasound includes transvaginal when done together", savingsEstimate: 200),
        BundlingRule(separateCodes: ["11042", "11043", "11044"], bundledCode: "11044", description: "Wound debridement levels should not overlap for same wound", savingsEstimate: 300),
        BundlingRule(separateCodes: ["96374", "96375"], bundledCode: "96374", description: "IV push initial and additional should be properly sequenced", savingsEstimate: 100),
        BundlingRule(separateCodes: ["99283", "99284"], bundledCode: "99284", description: "Cannot bill two ER E/M levels on same date", savingsEstimate: 200),
    ]
}
