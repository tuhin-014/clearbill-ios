import Foundation

struct SingleOccurrenceCodes {
    // E/M codes and common single-occurrence procedures
    static let prefixes = ["992", "993", "994", "001", "010", "006"]

    static let specificCodes: Set<String> = [
        // Office visits
        "99201", "99202", "99203", "99204", "99205",
        "99211", "99212", "99213", "99214", "99215",
        // ER visits
        "99281", "99282", "99283", "99284", "99285",
        // Hospital visits
        "99221", "99222", "99223",
        // Anesthesia (common)
        "00100", "00400", "00740", "00810", "01382",
        // Common single surgeries
        "27130", "27447", "44950", "47562", "49505",
        "58150", "59400", "59510", "59610",
        // Common imaging (single body part)
        "70553", "71046", "72148", "73721", "74177",
    ]

    static func isSingleOccurrence(_ code: String) -> Bool {
        if specificCodes.contains(code) { return true }
        return prefixes.contains(where: { code.hasPrefix($0) })
    }
}
