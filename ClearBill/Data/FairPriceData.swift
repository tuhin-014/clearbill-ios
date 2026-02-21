import Foundation

struct PriceRange {
    let low: Double
    let average: Double
    let high: Double
}

struct FairPriceEntry {
    let cptCode: String
    let description: String
    let category: String
    let northeast: PriceRange
    let southeast: PriceRange
    let midwest: PriceRange
    let southwest: PriceRange
    let west: PriceRange
    let pacific: PriceRange

    func priceForRegion(_ region: USRegion) -> PriceRange {
        switch region {
        case .northeast: return northeast
        case .southeast: return southeast
        case .midwest: return midwest
        case .southwest: return southwest
        case .west: return west
        case .pacific: return pacific
        }
    }
}

struct FairPriceData {
    static let prices: [FairPriceEntry] = [
        // ER Visits
        FairPriceEntry(cptCode: "99281", description: "ER Visit - Level 1 (Minor)", category: "Emergency Room",
            northeast: PriceRange(low: 150, average: 350, high: 700),
            southeast: PriceRange(low: 120, average: 300, high: 600),
            midwest: PriceRange(low: 130, average: 280, high: 550),
            southwest: PriceRange(low: 125, average: 290, high: 580),
            west: PriceRange(low: 160, average: 380, high: 750),
            pacific: PriceRange(low: 170, average: 400, high: 800)),
        FairPriceEntry(cptCode: "99282", description: "ER Visit - Level 2", category: "Emergency Room",
            northeast: PriceRange(low: 250, average: 550, high: 1100),
            southeast: PriceRange(low: 200, average: 470, high: 950),
            midwest: PriceRange(low: 210, average: 450, high: 900),
            southwest: PriceRange(low: 215, average: 460, high: 920),
            west: PriceRange(low: 270, average: 600, high: 1200),
            pacific: PriceRange(low: 280, average: 620, high: 1250)),
        FairPriceEntry(cptCode: "99283", description: "ER Visit - Level 3", category: "Emergency Room",
            northeast: PriceRange(low: 400, average: 900, high: 1800),
            southeast: PriceRange(low: 350, average: 780, high: 1550),
            midwest: PriceRange(low: 330, average: 740, high: 1480),
            southwest: PriceRange(low: 340, average: 760, high: 1520),
            west: PriceRange(low: 420, average: 950, high: 1900),
            pacific: PriceRange(low: 440, average: 1000, high: 2000)),
        FairPriceEntry(cptCode: "99284", description: "ER Visit - Level 4", category: "Emergency Room",
            northeast: PriceRange(low: 600, average: 1400, high: 2800),
            southeast: PriceRange(low: 520, average: 1200, high: 2400),
            midwest: PriceRange(low: 500, average: 1150, high: 2300),
            southwest: PriceRange(low: 510, average: 1180, high: 2360),
            west: PriceRange(low: 650, average: 1500, high: 3000),
            pacific: PriceRange(low: 680, average: 1550, high: 3100)),
        FairPriceEntry(cptCode: "99285", description: "ER Visit - Level 5 (Severe)", category: "Emergency Room",
            northeast: PriceRange(low: 900, average: 2200, high: 4500),
            southeast: PriceRange(low: 800, average: 1900, high: 3800),
            midwest: PriceRange(low: 750, average: 1800, high: 3600),
            southwest: PriceRange(low: 780, average: 1850, high: 3700),
            west: PriceRange(low: 950, average: 2400, high: 4800),
            pacific: PriceRange(low: 1000, average: 2500, high: 5000)),

        // Office Visits
        FairPriceEntry(cptCode: "99202", description: "Office Visit - New Patient (Level 2)", category: "Office Visits",
            northeast: PriceRange(low: 100, average: 200, high: 350),
            southeast: PriceRange(low: 80, average: 170, high: 300),
            midwest: PriceRange(low: 85, average: 165, high: 290),
            southwest: PriceRange(low: 85, average: 170, high: 295),
            west: PriceRange(low: 110, average: 220, high: 380),
            pacific: PriceRange(low: 115, average: 230, high: 400)),
        FairPriceEntry(cptCode: "99203", description: "Office Visit - New Patient (Level 3)", category: "Office Visits",
            northeast: PriceRange(low: 150, average: 300, high: 500),
            southeast: PriceRange(low: 120, average: 260, high: 430),
            midwest: PriceRange(low: 130, average: 250, high: 420),
            southwest: PriceRange(low: 125, average: 255, high: 425),
            west: PriceRange(low: 160, average: 330, high: 550),
            pacific: PriceRange(low: 170, average: 340, high: 570)),
        FairPriceEntry(cptCode: "99213", description: "Office Visit - Established (Level 3)", category: "Office Visits",
            northeast: PriceRange(low: 80, average: 170, high: 300),
            southeast: PriceRange(low: 65, average: 145, high: 260),
            midwest: PriceRange(low: 70, average: 140, high: 250),
            southwest: PriceRange(low: 68, average: 142, high: 255),
            west: PriceRange(low: 85, average: 185, high: 330),
            pacific: PriceRange(low: 90, average: 195, high: 345)),
        FairPriceEntry(cptCode: "99214", description: "Office Visit - Established (Level 4)", category: "Office Visits",
            northeast: PriceRange(low: 120, average: 250, high: 430),
            southeast: PriceRange(low: 100, average: 215, high: 370),
            midwest: PriceRange(low: 105, average: 210, high: 360),
            southwest: PriceRange(low: 102, average: 212, high: 365),
            west: PriceRange(low: 130, average: 275, high: 470),
            pacific: PriceRange(low: 135, average: 285, high: 490)),

        // Imaging
        FairPriceEntry(cptCode: "71046", description: "Chest X-Ray (2 views)", category: "Imaging",
            northeast: PriceRange(low: 50, average: 150, high: 400),
            southeast: PriceRange(low: 40, average: 120, high: 350),
            midwest: PriceRange(low: 40, average: 115, high: 330),
            southwest: PriceRange(low: 42, average: 118, high: 340),
            west: PriceRange(low: 55, average: 165, high: 430),
            pacific: PriceRange(low: 60, average: 175, high: 450)),
        FairPriceEntry(cptCode: "74177", description: "CT Abdomen/Pelvis with Contrast", category: "Imaging",
            northeast: PriceRange(low: 500, average: 1500, high: 4000),
            southeast: PriceRange(low: 400, average: 1200, high: 3500),
            midwest: PriceRange(low: 380, average: 1150, high: 3300),
            southwest: PriceRange(low: 390, average: 1180, high: 3400),
            west: PriceRange(low: 550, average: 1650, high: 4400),
            pacific: PriceRange(low: 580, average: 1700, high: 4500)),
        FairPriceEntry(cptCode: "70553", description: "Brain MRI with/without Contrast", category: "Imaging",
            northeast: PriceRange(low: 600, average: 2000, high: 5000),
            southeast: PriceRange(low: 500, average: 1700, high: 4300),
            midwest: PriceRange(low: 480, average: 1600, high: 4100),
            southwest: PriceRange(low: 490, average: 1650, high: 4200),
            west: PriceRange(low: 650, average: 2200, high: 5500),
            pacific: PriceRange(low: 680, average: 2300, high: 5700)),
        FairPriceEntry(cptCode: "73721", description: "MRI Lower Extremity (Knee)", category: "Imaging",
            northeast: PriceRange(low: 400, average: 1200, high: 3500),
            southeast: PriceRange(low: 350, average: 1000, high: 3000),
            midwest: PriceRange(low: 330, average: 950, high: 2800),
            southwest: PriceRange(low: 340, average: 980, high: 2900),
            west: PriceRange(low: 430, average: 1300, high: 3800),
            pacific: PriceRange(low: 450, average: 1350, high: 3900)),

        // Lab Work
        FairPriceEntry(cptCode: "80048", description: "Basic Metabolic Panel", category: "Lab Work",
            northeast: PriceRange(low: 15, average: 60, high: 200),
            southeast: PriceRange(low: 12, average: 50, high: 180),
            midwest: PriceRange(low: 12, average: 48, high: 170),
            southwest: PriceRange(low: 13, average: 50, high: 175),
            west: PriceRange(low: 16, average: 65, high: 220),
            pacific: PriceRange(low: 18, average: 70, high: 230)),
        FairPriceEntry(cptCode: "80053", description: "Comprehensive Metabolic Panel", category: "Lab Work",
            northeast: PriceRange(low: 20, average: 75, high: 250),
            southeast: PriceRange(low: 15, average: 60, high: 220),
            midwest: PriceRange(low: 15, average: 58, high: 210),
            southwest: PriceRange(low: 16, average: 60, high: 215),
            west: PriceRange(low: 22, average: 80, high: 270),
            pacific: PriceRange(low: 24, average: 85, high: 280)),
        FairPriceEntry(cptCode: "85025", description: "Complete Blood Count (CBC)", category: "Lab Work",
            northeast: PriceRange(low: 10, average: 40, high: 150),
            southeast: PriceRange(low: 8, average: 35, high: 130),
            midwest: PriceRange(low: 8, average: 33, high: 125),
            southwest: PriceRange(low: 9, average: 34, high: 128),
            west: PriceRange(low: 12, average: 45, high: 165),
            pacific: PriceRange(low: 13, average: 48, high: 170)),
        FairPriceEntry(cptCode: "80061", description: "Lipid Panel", category: "Lab Work",
            northeast: PriceRange(low: 15, average: 55, high: 200),
            southeast: PriceRange(low: 12, average: 45, high: 175),
            midwest: PriceRange(low: 12, average: 43, high: 165),
            southwest: PriceRange(low: 13, average: 45, high: 170),
            west: PriceRange(low: 17, average: 60, high: 220),
            pacific: PriceRange(low: 18, average: 65, high: 230)),

        // Common Surgeries
        FairPriceEntry(cptCode: "27130", description: "Total Hip Replacement", category: "Surgery",
            northeast: PriceRange(low: 12000, average: 28000, high: 55000),
            southeast: PriceRange(low: 10000, average: 24000, high: 48000),
            midwest: PriceRange(low: 9500, average: 22000, high: 45000),
            southwest: PriceRange(low: 10000, average: 23000, high: 46000),
            west: PriceRange(low: 13000, average: 30000, high: 60000),
            pacific: PriceRange(low: 14000, average: 32000, high: 65000)),
        FairPriceEntry(cptCode: "27447", description: "Total Knee Replacement", category: "Surgery",
            northeast: PriceRange(low: 12000, average: 27000, high: 52000),
            southeast: PriceRange(low: 10000, average: 23000, high: 45000),
            midwest: PriceRange(low: 9500, average: 21000, high: 42000),
            southwest: PriceRange(low: 9800, average: 22000, high: 43000),
            west: PriceRange(low: 13000, average: 29000, high: 56000),
            pacific: PriceRange(low: 14000, average: 31000, high: 60000)),
        FairPriceEntry(cptCode: "44950", description: "Appendectomy", category: "Surgery",
            northeast: PriceRange(low: 8000, average: 18000, high: 38000),
            southeast: PriceRange(low: 7000, average: 15000, high: 33000),
            midwest: PriceRange(low: 6500, average: 14000, high: 30000),
            southwest: PriceRange(low: 6800, average: 14500, high: 31000),
            west: PriceRange(low: 8500, average: 19000, high: 40000),
            pacific: PriceRange(low: 9000, average: 20000, high: 42000)),
        FairPriceEntry(cptCode: "47562", description: "Laparoscopic Cholecystectomy (Gallbladder)", category: "Surgery",
            northeast: PriceRange(low: 7000, average: 15000, high: 35000),
            southeast: PriceRange(low: 6000, average: 13000, high: 30000),
            midwest: PriceRange(low: 5500, average: 12000, high: 28000),
            southwest: PriceRange(low: 5800, average: 12500, high: 29000),
            west: PriceRange(low: 7500, average: 16000, high: 37000),
            pacific: PriceRange(low: 8000, average: 17000, high: 39000)),
        FairPriceEntry(cptCode: "59510", description: "C-Section Delivery", category: "Maternity",
            northeast: PriceRange(low: 10000, average: 22000, high: 50000),
            southeast: PriceRange(low: 8000, average: 18000, high: 42000),
            midwest: PriceRange(low: 7500, average: 17000, high: 40000),
            southwest: PriceRange(low: 7800, average: 17500, high: 41000),
            west: PriceRange(low: 11000, average: 24000, high: 55000),
            pacific: PriceRange(low: 12000, average: 25000, high: 58000)),
        FairPriceEntry(cptCode: "59400", description: "Vaginal Delivery", category: "Maternity",
            northeast: PriceRange(low: 5000, average: 12000, high: 28000),
            southeast: PriceRange(low: 4000, average: 10000, high: 24000),
            midwest: PriceRange(low: 3800, average: 9500, high: 22000),
            southwest: PriceRange(low: 4000, average: 10000, high: 23000),
            west: PriceRange(low: 5500, average: 13000, high: 30000),
            pacific: PriceRange(low: 6000, average: 14000, high: 32000)),
    ]
}
