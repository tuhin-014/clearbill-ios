import Foundation

struct CharityCareResult {
    let fplPercentage: Int
    let eligibility: CharityCareEligibility
    let message: String
    let details: String
}

enum CharityCareEligibility {
    case likelyEligible
    case possiblyEligible
    case unlikelyEligible
}

struct CharityCareService {

    // 2026 FPL base amounts (contiguous US)
    static let fplBase: [Int: Double] = [
        1: 15650, 2: 21150, 3: 26650, 4: 32150,
        5: 37650, 6: 43150, 7: 48650, 8: 54150
    ]
    static let fplPerAdditional: Double = 5500

    // Alaska multiplier ~1.25, Hawaii ~1.15
    static let alaskaMultiplier = 1.25
    static let hawaiiMultiplier = 1.15

    static func calculateFPLPercentage(householdSize: Int, annualIncome: Double, state: String?) -> Int {
        let size = max(1, householdSize)
        var base: Double
        if size <= 8 {
            base = fplBase[size] ?? 15650
        } else {
            base = (fplBase[8] ?? 54150) + Double(size - 8) * fplPerAdditional
        }

        if let st = state?.uppercased() {
            if st == "AK" || st == "ALASKA" { base *= alaskaMultiplier }
            else if st == "HI" || st == "HAWAII" { base *= hawaiiMultiplier }
        }

        guard base > 0 else { return 0 }
        return Int((annualIncome / base) * 100)
    }

    static func checkEligibility(householdSize: Int, annualIncome: Double, state: String?) -> CharityCareResult {
        let pct = calculateFPLPercentage(householdSize: householdSize, annualIncome: annualIncome, state: state)

        if pct <= 200 {
            return CharityCareResult(
                fplPercentage: pct,
                eligibility: .likelyEligible,
                message: "🎉 You likely qualify for FREE or significantly reduced care!",
                details: "Most nonprofit hospitals offer 100% charity care for patients below 200% FPL. Call the hospital's Patient Financial Services department and ask about their Financial Assistance Policy (FAP). You'll need proof of income, ID, and sometimes a hardship letter."
            )
        } else if pct <= 400 {
            return CharityCareResult(
                fplPercentage: pct,
                eligibility: .possiblyEligible,
                message: "You may qualify for reduced charges (sliding scale)",
                details: "Many hospitals offer discounts of 25-75% for patients at your income level. Contact the hospital's financial counselor to discuss your options. You'll need proof of income."
            )
        } else {
            return CharityCareResult(
                fplPercentage: pct,
                eligibility: .unlikelyEligible,
                message: "You're above typical charity care thresholds, but you still have options",
                details: "Consider: Prompt-pay discounts (typically 10-40%), payment plans (often 0% interest), negotiation, or checking if the hospital has higher eligibility thresholds."
            )
        }
    }
}
