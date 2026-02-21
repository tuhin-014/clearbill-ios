import SwiftUI

enum ClearBillTheme {
    // MARK: - Brand Colors
    static let trustTeal = Color(hex: "0D9488")
    static let deepNavy = Color(hex: "0F172A")
    static let savingsGreen = Color(hex: "16A34A")
    static let warmGold = Color(hex: "D97706")
    static let alertCoral = Color(hex: "EF4444")
    static let softTeal = Color(hex: "CCFBF1")
    static let cloudWhite = Color(hex: "F8FAFC")
    static let slateGray = Color(hex: "64748B")
    static let warningAmber = Color(hex: "F59E0B")
    static let lightMint = Color(hex: "F0FDFA")

    // MARK: - Gradients
    static let tealGradient = LinearGradient(
        colors: [trustTeal, Color(hex: "0F766E")],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let greenGradient = LinearGradient(
        colors: [savingsGreen, Color(hex: "15803D")],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let goldGradient = LinearGradient(
        colors: [warmGold, Color(hex: "B45309")],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let coralToGreenGradient = LinearGradient(
        colors: [alertCoral, savingsGreen],
        startPoint: .leading, endPoint: .trailing
    )
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = ((int >> 24) & 0xFF, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
