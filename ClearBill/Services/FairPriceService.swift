import Foundation

struct FairPriceResult {
    let cptCode: String
    let description: String
    let category: String
    let low: Double
    let average: Double
    let high: Double
    let region: USRegion
}

struct FairPriceService {

    static func lookup(cptCode: String, region: USRegion) -> FairPriceResult? {
        guard let entry = FairPriceData.prices.first(where: { $0.cptCode == cptCode }) else {
            return nil
        }
        let range = entry.priceForRegion(region)
        return FairPriceResult(
            cptCode: entry.cptCode,
            description: entry.description,
            category: entry.category,
            low: range.low,
            average: range.average,
            high: range.high,
            region: region
        )
    }

    static func search(query: String) -> [FairPriceEntry] {
        let q = query.lowercased()
        return FairPriceData.prices.filter {
            $0.cptCode.lowercased().contains(q) ||
            $0.description.lowercased().contains(q) ||
            $0.category.lowercased().contains(q)
        }
    }

    static func compareLineItems(_ items: [LineItem], region: USRegion) -> [FairPriceComparison] {
        var comparisons: [FairPriceComparison] = []
        for item in items {
            guard let code = item.cptCode, let result = lookup(cptCode: code, region: region) else { continue }
            let status: PriceStatus
            if item.totalCharge <= result.average {
                status = .belowAverage
            } else if item.totalCharge <= result.average * 1.5 {
                status = .nearAverage
            } else {
                status = .aboveAverage
            }
            comparisons.append(FairPriceComparison(
                lineItem: item,
                fairPrice: result,
                status: status,
                potentialSavings: max(0, item.totalCharge - result.average)
            ))
        }
        return comparisons
    }
}

struct FairPriceComparison {
    let lineItem: LineItem
    let fairPrice: FairPriceResult
    let status: PriceStatus
    let potentialSavings: Double
}

enum PriceStatus {
    case belowAverage, nearAverage, aboveAverage
}
