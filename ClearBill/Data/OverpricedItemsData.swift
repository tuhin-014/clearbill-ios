import Foundation

struct OverpricedItem {
    let name: String
    let keywords: [String]
    let alertThreshold: Double
    let fairPrice: Double
    let typicalHospitalPrice: Double
}

struct OverpricedItemsData {
    static let items: [OverpricedItem] = [
        OverpricedItem(name: "Acetaminophen (Tylenol)", keywords: ["acetaminophen", "tylenol"], alertThreshold: 15, fairPrice: 0.10, typicalHospitalPrice: 25),
        OverpricedItem(name: "Ibuprofen", keywords: ["ibuprofen", "advil", "motrin"], alertThreshold: 15, fairPrice: 0.10, typicalHospitalPrice: 25),
        OverpricedItem(name: "Adhesive Bandage", keywords: ["adhesive bandage", "band-aid", "bandaid"], alertThreshold: 20, fairPrice: 0.25, typicalHospitalPrice: 30),
        OverpricedItem(name: "Gauze Pad", keywords: ["gauze"], alertThreshold: 15, fairPrice: 0.50, typicalHospitalPrice: 20),
        OverpricedItem(name: "Saline IV Bag", keywords: ["saline", "iv bag", "normal saline", "ns bag"], alertThreshold: 100, fairPrice: 3.00, typicalHospitalPrice: 400),
        OverpricedItem(name: "Ice Pack", keywords: ["ice pack", "cold pack"], alertThreshold: 30, fairPrice: 2.00, typicalHospitalPrice: 35),
        OverpricedItem(name: "Non-sterile Gloves", keywords: ["gloves", "non-sterile gloves"], alertThreshold: 10, fairPrice: 0.10, typicalHospitalPrice: 15),
        OverpricedItem(name: "Tissue Box", keywords: ["tissue", "mucus recovery"], alertThreshold: 10, fairPrice: 1.50, typicalHospitalPrice: 15),
        OverpricedItem(name: "Plastic Medication Cup", keywords: ["plastic cup", "med cup", "medication cup"], alertThreshold: 10, fairPrice: 0.05, typicalHospitalPrice: 12),
        OverpricedItem(name: "Pregnancy Test (Urine)", keywords: ["pregnancy test", "hcg urine"], alertThreshold: 50, fairPrice: 5.00, typicalHospitalPrice: 75),
        OverpricedItem(name: "Pulse Oximeter Reading", keywords: ["pulse oximeter", "pulse ox", "oximetry"], alertThreshold: 100, fairPrice: 5.00, typicalHospitalPrice: 150),
        OverpricedItem(name: "Surgical Tray", keywords: ["surgical tray", "instrument tray", "supply tray"], alertThreshold: 50, fairPrice: 10.00, typicalHospitalPrice: 100),
        OverpricedItem(name: "Alcohol Swab", keywords: ["alcohol swab", "alcohol pad", "alcohol prep"], alertThreshold: 5, fairPrice: 0.05, typicalHospitalPrice: 10),
        OverpricedItem(name: "Sterile Water", keywords: ["sterile water"], alertThreshold: 20, fairPrice: 1.00, typicalHospitalPrice: 30),
        OverpricedItem(name: "Cotton Balls", keywords: ["cotton ball"], alertThreshold: 5, fairPrice: 0.02, typicalHospitalPrice: 8),
    ]
}
