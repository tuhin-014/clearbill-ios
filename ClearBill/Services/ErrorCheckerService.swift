import Foundation

struct ErrorCheckerService {

    // MARK: - Run All Checks
    static func checkBill(_ bill: Bill, profile: UserProfile?) -> [DetectedError] {
        var results: [DetectedError] = []
        let items = bill.lineItems.sorted { $0.sortOrder < $1.sortOrder }

        results.append(contentsOf: checkDuplicates(items: items, serviceDate: bill.serviceDate))
        results.append(contentsOf: checkUnbundling(items: items))
        results.append(contentsOf: checkOverpricedItems(items: items))
        results.append(contentsOf: checkQuantityErrors(items: items))
        results.append(contentsOf: checkBalanceBilling(bill: bill, profile: profile))

        return results
    }

    // MARK: - Rule 1: Duplicate Charges
    static func checkDuplicates(items: [LineItem], serviceDate: Date) -> [DetectedError] {
        var results: [DetectedError] = []
        var cptCounts: [String: [LineItem]] = [:]

        for item in items {
            guard let code = item.cptCode, !code.isEmpty else { continue }
            cptCounts[code, default: []].append(item)
        }

        for (code, duplicates) in cptCounts where duplicates.count > 1 {
            let total = duplicates.reduce(0.0) { $0 + $1.totalCharge }
            let savings = total - (duplicates.first?.totalCharge ?? 0)
            let desc = duplicates.first?.itemDescription ?? code
            results.append(DetectedError(
                errorType: .duplicate,
                title: "Duplicate charge: \(code)",
                description: "\(desc) appears \(duplicates.count) times. Unless the procedure was actually performed multiple times, this is likely an error.",
                potentialSavings: savings,
                relatedCptCodes: [code],
                lineItemId: duplicates.first?.id
            ))
        }
        return results
    }

    // MARK: - Rule 2: Unbundling
    static func checkUnbundling(items: [LineItem]) -> [DetectedError] {
        var results: [DetectedError] = []
        let codes = Set(items.compactMap { $0.cptCode })

        for rule in BundlingRulesData.rules {
            let matched = rule.separateCodes.filter { codes.contains($0) }
            if matched.count >= 2 {
                let matchedItems = items.filter { matched.contains($0.cptCode ?? "") }
                let totalSeparate = matchedItems.reduce(0.0) { $0 + $1.totalCharge }
                let savings = max(0, totalSeparate - (rule.savingsEstimate ?? totalSeparate * 0.3))

                results.append(DetectedError(
                    errorType: .unbundling,
                    title: "Possible unbundling: \(matched.joined(separator: ", "))",
                    description: "These codes are typically billed together as \(rule.bundledCode). Billing them separately increases the total charge. \(rule.description)",
                    potentialSavings: savings,
                    relatedCptCodes: Array(matched)
                ))
            }
        }
        return results
    }

    // MARK: - Rule 3: Overpriced Items
    static func checkOverpricedItems(items: [LineItem]) -> [DetectedError] {
        var results: [DetectedError] = []

        for item in items {
            let descLower = item.itemDescription.lowercased()
            for overpriced in OverpricedItemsData.items {
                let matchesKeyword = overpriced.keywords.contains { descLower.contains($0.lowercased()) }
                if matchesKeyword && item.unitCharge > overpriced.alertThreshold {
                    let savings = item.totalCharge - (overpriced.fairPrice * Double(item.quantity))
                    results.append(DetectedError(
                        errorType: .overpriced,
                        title: "Possible overcharge: \(overpriced.name)",
                        description: "\(item.itemDescription) billed at $\(String(format: "%.2f", item.unitCharge)). Typical retail price: $\(String(format: "%.2f", overpriced.fairPrice)). While hospital markups are legal, these charges are negotiable.",
                        potentialSavings: max(0, savings),
                        relatedCptCodes: item.cptCode.map { [$0] } ?? [],
                        lineItemId: item.id
                    ))
                }
            }
        }
        return results
    }

    // MARK: - Rule 4: Quantity Errors
    static func checkQuantityErrors(items: [LineItem]) -> [DetectedError] {
        var results: [DetectedError] = []

        for item in items where item.quantity > 1 {
            guard let code = item.cptCode else { continue }
            if SingleOccurrenceCodes.isSingleOccurrence(code) {
                let savings = item.unitCharge * Double(item.quantity - 1)
                results.append(DetectedError(
                    errorType: .quantity,
                    title: "Quantity check: \(item.itemDescription)",
                    description: "\(item.itemDescription) (CPT \(code)) billed \(item.quantity) times. This is typically a once-per-visit procedure. Verify the quantity is correct.",
                    potentialSavings: savings,
                    relatedCptCodes: [code],
                    lineItemId: item.id
                ))
            }
        }
        return results
    }

    // MARK: - Rule 5: Balance Billing
    static func checkBalanceBilling(bill: Bill, profile: UserProfile?) -> [DetectedError] {
        var results: [DetectedError] = []
        let isInNetwork = bill.networkStatus == .inNetwork
        let rate = profile?.coinsuranceRate ?? 0.20
        let copayThreshold = 100.0
        let expectedMax = bill.totalBilled * rate + copayThreshold

        if isInNetwork && bill.patientResponsibility > expectedMax {
            let savings = bill.patientResponsibility - expectedMax
            results.append(DetectedError(
                errorType: .balanceBilling,
                title: "Possible balance billing",
                description: "You may have been billed more than your share for an in-network provider. In-network providers agree to accept your insurance's negotiated rate and shouldn't bill you for the difference.",
                potentialSavings: savings,
                relatedCptCodes: []
            ))
        }
        return results
    }
}

struct DetectedError {
    let errorType: ErrorType
    let title: String
    let description: String
    let potentialSavings: Double
    let relatedCptCodes: [String]
    var lineItemId: UUID? = nil
}
