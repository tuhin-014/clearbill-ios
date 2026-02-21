import Foundation

struct CPTReference {
    let code: String
    let description: String
    let category: String
}

struct CPTReferenceData {
    static func search(_ query: String) -> [CPTReference] {
        let q = query.lowercased()
        return allCodes.filter { $0.code.lowercased().contains(q) || $0.description.lowercased().contains(q) }
    }

    static let allCodes: [CPTReference] = [
        // E/M - Office
        CPTReference(code: "99202", description: "Office visit, new patient, level 2", category: "Office Visits"),
        CPTReference(code: "99203", description: "Office visit, new patient, level 3", category: "Office Visits"),
        CPTReference(code: "99204", description: "Office visit, new patient, level 4", category: "Office Visits"),
        CPTReference(code: "99205", description: "Office visit, new patient, level 5", category: "Office Visits"),
        CPTReference(code: "99211", description: "Office visit, established patient, level 1", category: "Office Visits"),
        CPTReference(code: "99212", description: "Office visit, established patient, level 2", category: "Office Visits"),
        CPTReference(code: "99213", description: "Office visit, established patient, level 3", category: "Office Visits"),
        CPTReference(code: "99214", description: "Office visit, established patient, level 4", category: "Office Visits"),
        CPTReference(code: "99215", description: "Office visit, established patient, level 5", category: "Office Visits"),
        // E/M - ER
        CPTReference(code: "99281", description: "ER visit, level 1", category: "Emergency Room"),
        CPTReference(code: "99282", description: "ER visit, level 2", category: "Emergency Room"),
        CPTReference(code: "99283", description: "ER visit, level 3", category: "Emergency Room"),
        CPTReference(code: "99284", description: "ER visit, level 4", category: "Emergency Room"),
        CPTReference(code: "99285", description: "ER visit, level 5", category: "Emergency Room"),
        // E/M - Hospital
        CPTReference(code: "99221", description: "Initial hospital care, level 1", category: "Hospital"),
        CPTReference(code: "99222", description: "Initial hospital care, level 2", category: "Hospital"),
        CPTReference(code: "99223", description: "Initial hospital care, level 3", category: "Hospital"),
        // Lab
        CPTReference(code: "80048", description: "Basic metabolic panel", category: "Lab Work"),
        CPTReference(code: "80053", description: "Comprehensive metabolic panel", category: "Lab Work"),
        CPTReference(code: "80061", description: "Lipid panel", category: "Lab Work"),
        CPTReference(code: "85025", description: "Complete blood count (CBC) with differential", category: "Lab Work"),
        CPTReference(code: "85027", description: "Complete blood count (CBC) without differential", category: "Lab Work"),
        CPTReference(code: "81001", description: "Urinalysis with microscopy", category: "Lab Work"),
        CPTReference(code: "82947", description: "Glucose, blood", category: "Lab Work"),
        CPTReference(code: "84443", description: "Thyroid stimulating hormone (TSH)", category: "Lab Work"),
        CPTReference(code: "82374", description: "Carbon dioxide (bicarbonate)", category: "Lab Work"),
        CPTReference(code: "82435", description: "Chloride, blood", category: "Lab Work"),
        CPTReference(code: "82565", description: "Creatinine, blood", category: "Lab Work"),
        CPTReference(code: "84132", description: "Potassium, blood", category: "Lab Work"),
        CPTReference(code: "84295", description: "Sodium, blood", category: "Lab Work"),
        CPTReference(code: "84520", description: "Urea nitrogen (BUN)", category: "Lab Work"),
        // Imaging
        CPTReference(code: "71045", description: "Chest X-ray, single view", category: "Imaging"),
        CPTReference(code: "71046", description: "Chest X-ray, 2 views", category: "Imaging"),
        CPTReference(code: "72148", description: "MRI lumbar spine without contrast", category: "Imaging"),
        CPTReference(code: "73721", description: "MRI lower extremity joint", category: "Imaging"),
        CPTReference(code: "70553", description: "MRI brain with and without contrast", category: "Imaging"),
        CPTReference(code: "74177", description: "CT abdomen and pelvis with contrast", category: "Imaging"),
        CPTReference(code: "76856", description: "Pelvic ultrasound, complete", category: "Imaging"),
        CPTReference(code: "76817", description: "Transvaginal ultrasound", category: "Imaging"),
        // Surgery
        CPTReference(code: "27130", description: "Total hip replacement", category: "Surgery"),
        CPTReference(code: "27447", description: "Total knee replacement", category: "Surgery"),
        CPTReference(code: "44950", description: "Appendectomy", category: "Surgery"),
        CPTReference(code: "47562", description: "Laparoscopic cholecystectomy", category: "Surgery"),
        CPTReference(code: "49505", description: "Inguinal hernia repair", category: "Surgery"),
        CPTReference(code: "29881", description: "Knee arthroscopy with meniscectomy", category: "Surgery"),
        CPTReference(code: "29826", description: "Shoulder arthroscopy, decompression", category: "Surgery"),
        CPTReference(code: "43239", description: "Upper GI endoscopy with biopsy", category: "Surgery"),
        CPTReference(code: "58150", description: "Total hysterectomy", category: "Surgery"),
        // Maternity
        CPTReference(code: "59400", description: "Vaginal delivery (routine)", category: "Maternity"),
        CPTReference(code: "59510", description: "Cesarean delivery", category: "Maternity"),
        CPTReference(code: "59610", description: "VBAC delivery", category: "Maternity"),
        // Other Common
        CPTReference(code: "36415", description: "Venipuncture (blood draw)", category: "Procedures"),
        CPTReference(code: "93000", description: "Electrocardiogram (ECG), complete", category: "Cardiology"),
        CPTReference(code: "93005", description: "ECG tracing only", category: "Cardiology"),
        CPTReference(code: "93010", description: "ECG interpretation only", category: "Cardiology"),
        CPTReference(code: "96374", description: "IV push, single drug", category: "Procedures"),
        CPTReference(code: "90471", description: "Immunization administration", category: "Preventive"),
        CPTReference(code: "99291", description: "Critical care, first 30-74 minutes", category: "Critical Care"),
        CPTReference(code: "11042", description: "Wound debridement, subcutaneous", category: "Surgery"),
        CPTReference(code: "88305", description: "Surgical pathology, level 4", category: "Pathology"),
    ]
}
