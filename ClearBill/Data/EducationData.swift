import Foundation

struct EducationCard: Identifiable {
    let id: Int
    let icon: String
    let title: String
    let content: String
}

struct EducationData {
    static let cards: [EducationCard] = [
        EducationCard(id: 1, icon: "barcode", title: "What's a CPT Code?",
            content: "It's a 5-digit code that describes every medical procedure. Think of it as a product SKU. Each code has a standard price range. Knowing the codes on your bill lets you check if prices are fair."),
        EducationCard(id: 2, icon: "list.bullet.rectangle", title: "Itemized Bill vs Summary Bill",
            content: "A summary bill just says \"Surgery: $45,000.\" An itemized bill shows every single charge: the surgeon's fee, the anesthesia, the room, every bandage, every pill. ALWAYS request an itemized bill."),
        EducationCard(id: 3, icon: "doc.text.magnifyingglass", title: "What's an EOB?",
            content: "An Explanation of Benefits is NOT a bill. It's your insurance company's receipt showing what was billed, what they paid, and what you owe. Compare it to your actual bill — they should match."),
        EducationCard(id: 4, icon: "exclamationmark.shield", title: "Balance Billing: The Sneaky Charge",
            content: "If your doctor is in-network, they agreed to accept your insurance's rate. They can't bill you for the difference. If they do, that's \"balance billing\" and it may be illegal in your state."),
        EducationCard(id: 5, icon: "shield.checkered", title: "The No Surprises Act",
            content: "Since 2022, you're protected from surprise bills when you go to an in-network hospital but see an out-of-network doctor (like an ER physician or anesthesiologist). You should only pay in-network rates."),
        EducationCard(id: 6, icon: "arrow.up.doc", title: "Upcoding: Charging for More Than They Did",
            content: "A 15-minute checkup billed as a comprehensive exam. A simple wound cleaning billed as a surgical procedure. That's upcoding — billing for a more expensive service than what was provided."),
        EducationCard(id: 7, icon: "link.badge.plus", title: "Unbundling: Charging Twice for One Thing",
            content: "Some procedures include multiple steps. Unbundling is when a provider bills each step separately to charge more. A blood panel should be one charge, not 8 individual test charges."),
        EducationCard(id: 8, icon: "dollarsign.circle", title: "The $50 Bandaid",
            content: "Hospital supply markups are legendary. Tylenol tablets for $25, saline bags for $500, tissue boxes for $10. These aren't errors technically, but they ARE negotiable."),
        EducationCard(id: 9, icon: "doc.richtext", title: "Your Right to an Itemized Bill",
            content: "Under HIPAA, you have the right to see exactly what you're being charged for. Always, always, ALWAYS request an itemized bill before paying."),
        EducationCard(id: 10, icon: "heart.text.square", title: "Charity Care: The Hospital's Best-Kept Secret",
            content: "Nonprofit hospitals are legally required to offer financial assistance. If your income is below 200-400% of the federal poverty level, you may qualify for FREE or heavily discounted care."),
        EducationCard(id: 11, icon: "doc.plaintext", title: "How to Read Your Medical Bill",
            content: "Key sections to look for: patient info, service dates, charge descriptions, CPT codes, amounts billed, insurance adjustments, insurance payments, and patient balance. Each tells part of the story."),
        EducationCard(id: 12, icon: "calendar.badge.clock", title: "Medical Bill Timeline: Know Your Rights",
            content: "Providers typically have 1-2 years to bill you. You usually have 30-60 days to pay or dispute. Bills can't go to collections while you're actively disputing or on a payment plan (in most states)."),
        EducationCard(id: 13, icon: "hand.raised", title: "The Power of Asking for a Discount",
            content: "Studies show 60%+ of people who negotiate their medical bills get a reduction. The average discount: 25-50%. Prompt-pay discounts (paying immediately) often save 10-40%."),
        EducationCard(id: 14, icon: "doc.badge.ellipsis", title: "Good Faith Estimates for Uninsured Patients",
            content: "Since 2022, if you're uninsured or paying out-of-pocket, providers MUST give you a cost estimate before treatment. If the final bill is $400+ over the estimate, you can dispute it."),
        EducationCard(id: 15, icon: "building.columns", title: "What to Do If a Bill Goes to Collections",
            content: "Don't panic. You have rights: request debt validation, dispute errors, negotiate a settlement, ask for a pay-for-delete agreement. Medical debt under $500 no longer affects your credit score (since 2023)."),
        EducationCard(id: 16, icon: "network", title: "In-Network vs Out-of-Network",
            content: "In-network providers have negotiated lower rates with your insurance. Out-of-network can charge whatever they want. Always verify network status BEFORE a visit — call your insurance, not the provider's office."),
        EducationCard(id: 17, icon: "cross.case", title: "Preventive Care Should Be Free",
            content: "Under the ACA, preventive services (annual checkups, certain screenings, vaccinations) must be covered at 100% with no cost-sharing. If you're being charged for a preventive visit, it may be coded wrong."),
        EducationCard(id: 18, icon: "person.badge.shield.checkmark", title: "When to Hire a Patient Advocate",
            content: "For bills over $5,000 with complex errors, a professional medical billing advocate might save you more than their fee. They typically charge 25-35% of savings or $100-250/hour."),
    ]
}
