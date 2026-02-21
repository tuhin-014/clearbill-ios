import Foundation

struct DisputeLetterService {

    static func generateLetter(
        templateType: DisputeTemplateType,
        bill: Bill,
        errors: [BillError],
        patientName: String,
        patientAddress: String?,
        eob: EOBEntry? = nil
    ) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .long

        let header = """
        \(patientName)
        \(patientAddress ?? "[Your Address]")
        \(dateFormatter.string(from: Date()))

        Billing Department
        \(bill.providerName)

        RE: Dispute of Charges — Account #\(bill.billNumber ?? "[Account Number]")
            Date of Service: \(dateFormatter.string(from: bill.serviceDate))

        Dear Billing Department,
        """

        let footer = """

        I am requesting that you:
        1. Review and correct the identified errors
        2. Provide an updated itemized statement
        3. Suspend any collection activity on the disputed amount pending review

        Under the Fair Debt Collection Practices Act, I have the right to dispute charges and request validation of the debt. Please respond within 30 days of receipt of this letter.

        Sincerely,
        \(patientName)
        """

        switch templateType {
        case .billingError:
            return generateBillingErrorLetter(header: header, footer: footer, errors: errors)
        case .overcharge:
            return generateOverchargeLetter(header: header, footer: footer, errors: errors)
        case .balanceBilling:
            return generateBalanceBillingLetter(header: header, footer: footer, bill: bill)
        case .eobDiscrepancy:
            return generateEOBDiscrepancyLetter(header: header, footer: footer, bill: bill, eob: eob)
        case .general:
            return generateGeneralLetter(header: header, footer: footer, bill: bill)
        }
    }

    private static func generateBillingErrorLetter(header: String, footer: String, errors: [BillError]) -> String {
        var body = "\n\nI am writing to formally dispute charges on the above-referenced account. Upon reviewing my itemized bill, I have identified the following potential errors:\n"

        for (i, error) in errors.enumerated() {
            let codes = error.relatedCptCodes.joined(separator: ", ")
            body += "\n\(i + 1). \(error.title)"
            if !codes.isEmpty { body += " (CPT: \(codes))" }
            body += "\n   \(error.errorDescription)"
            body += "\n   Potential overcharge: $\(String(format: "%.2f", error.potentialSavings))\n"
        }

        return header + body + footer
    }

    private static func generateOverchargeLetter(header: String, footer: String, errors: [BillError]) -> String {
        var body = "\n\nI am writing to dispute several charges on my bill that appear to be significantly above fair market rates. Based on publicly available CMS pricing data and regional averages:\n"

        for error in errors {
            body += "\n- \(error.title): \(error.errorDescription)"
            body += "\n  Requested adjustment: $\(String(format: "%.2f", error.potentialSavings))\n"
        }

        body += "\nI request that these charges be reviewed and adjusted to reflect reasonable and customary rates for my region."

        return header + body + footer
    }

    private static func generateBalanceBillingLetter(header: String, footer: String, bill: Bill) -> String {
        let body = """

        I am writing to dispute what appears to be balance billing on the above-referenced account.

        As an in-network patient, I should only be responsible for my cost-sharing obligations (copay, coinsurance, and deductible). Under the No Surprises Act and applicable state balance billing protections, in-network providers cannot bill patients for amounts beyond their cost-sharing obligations.

        My bill shows a patient responsibility of $\(String(format: "%.2f", bill.patientResponsibility)), which appears to exceed my expected cost-sharing amount. I request that this charge be reviewed and adjusted to reflect only my in-network cost-sharing obligations.
        """

        return header + body + footer
    }

    private static func generateEOBDiscrepancyLetter(header: String, footer: String, bill: Bill, eob: EOBEntry?) -> String {
        let eobAmount = eob?.totalPatientResponsibility ?? 0
        let body = """

        I am writing regarding a discrepancy between my medical bill and my Explanation of Benefits (EOB).

        My bill shows a patient responsibility of: $\(String(format: "%.2f", bill.patientResponsibility))
        My EOB shows a patient responsibility of: $\(String(format: "%.2f", eobAmount))
        Difference: $\(String(format: "%.2f", bill.patientResponsibility - eobAmount))

        \(eob?.claimNumber.map { "EOB Claim Number: \($0)" } ?? "")

        I request that my bill be adjusted to match the patient responsibility amount indicated on my EOB. The EOB reflects the negotiated rates between my insurance company and your facility.
        """

        return header + body + footer
    }

    private static func generateGeneralLetter(header: String, footer: String, bill: Bill) -> String {
        let body = """

        I am writing to request a thorough review of all charges on the above-referenced account.

        Total billed: $\(String(format: "%.2f", bill.totalBilled))
        Patient responsibility shown: $\(String(format: "%.2f", bill.patientResponsibility))

        I am formally disputing the current charges pending a complete review. Please provide:
        1. A fully itemized statement with CPT/HCPCS codes for each charge
        2. Verification that all charges are accurate and appropriate
        3. Confirmation that insurance adjustments have been properly applied

        I request that all collection activity be suspended while this dispute is under review.
        """

        return header + body + footer
    }

    // MARK: - Itemized Bill Request Letter
    static func generateItemizedBillRequest(bill: Bill, patientName: String, patientAddress: String?) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .long

        return """
        \(patientName)
        \(patientAddress ?? "[Your Address]")
        \(dateFormatter.string(from: Date()))

        Billing Department
        \(bill.providerName)

        RE: Request for Itemized Bill — Account #\(bill.billNumber ?? "[Account Number]")
            Date of Service: \(dateFormatter.string(from: bill.serviceDate))

        Dear Billing Department,

        Pursuant to my rights under HIPAA (45 CFR § 164.524) and applicable state law, I am requesting a fully itemized statement for all charges associated with the above-referenced account.

        Please include:
        - Individual CPT/HCPCS codes for each service rendered
        - Description of each service
        - Quantity and unit price for each item
        - Revenue codes (if applicable)
        - Any medications administered with individual pricing

        Please provide this itemized statement within 30 days of receipt of this request.

        Thank you for your prompt attention to this matter.

        Sincerely,
        \(patientName)
        """
    }

    // MARK: - Financial Assistance Letter
    static func generateFinancialAssistanceLetter(
        patientName: String,
        patientAddress: String?,
        hospitalName: String,
        accountNumber: String?,
        householdSize: Int,
        householdIncome: Double,
        fplPercentage: Int
    ) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .long

        return """
        \(patientName)
        \(patientAddress ?? "[Your Address]")
        \(dateFormatter.string(from: Date()))

        Patient Financial Services
        \(hospitalName)

        RE: Financial Assistance Application — Account #\(accountNumber ?? "[Account Number]")

        Dear Financial Services Department,

        I am writing to apply for financial assistance under your hospital's Financial Assistance Policy (FAP), as required under Section 501(r) of the Internal Revenue Code for tax-exempt hospitals.

        My household information:
        - Household size: \(householdSize) members
        - Annual household income: $\(String(format: "%.0f", householdIncome))
        - This represents approximately \(fplPercentage)% of the Federal Poverty Level

        I am requesting review of my account for potential financial assistance, including charity care, sliding-scale discounts, or other available programs.

        I am prepared to provide documentation of my income and household size upon request.

        Thank you for your consideration.

        Sincerely,
        \(patientName)
        """
    }
}
