import Foundation

struct NegotiationGuide: Identifiable {
    let id: Int
    let title: String
    let icon: String
    let steps: [NegotiationStep]
}

struct NegotiationStep: Identifiable {
    let id = UUID()
    let title: String
    let detail: String
    let script: String?
}

struct NegotiationGuideData {
    static let guides: [NegotiationGuide] = [
        NegotiationGuide(id: 1, title: "Before You Call", icon: "checklist", steps: [
            NegotiationStep(title: "Get your itemized bill", detail: "A summary bill isn't enough. Request a fully itemized bill with CPT codes.", script: nil),
            NegotiationStep(title: "Run the error checker", detail: "Use ClearBill's error checker to identify potential issues before calling.", script: nil),
            NegotiationStep(title: "Look up fair prices", detail: "Use Fair Price Lookup to know what procedures should cost in your area.", script: nil),
            NegotiationStep(title: "Know your EOB details", detail: "Have your insurance EOB handy — it shows what your insurer approved.", script: nil),
            NegotiationStep(title: "Prepare to take notes", detail: "Record the date, time, and name of every person you speak with.", script: nil),
        ]),
        NegotiationGuide(id: 2, title: "Calling the Billing Department", icon: "phone", steps: [
            NegotiationStep(title: "Opening", detail: "Start professional and friendly.", script: "Hi, my name is [Name]. I'm calling about account number [X]. I received a bill for $[amount] and I'd like to discuss it."),
            NegotiationStep(title: "Request itemized bill", detail: "If you don't have one yet.", script: "Could you please send me a fully itemized statement with CPT codes for each charge?"),
            NegotiationStep(title: "Ask about each charge", detail: "Make them explain every line item.", script: "Can you explain each charge on this bill?"),
            NegotiationStep(title: "Ask for discounts", detail: "Many providers offer prompt-pay discounts.", script: "Is there a prompt-pay discount available if I pay today?"),
            NegotiationStep(title: "Ask about hardship programs", detail: "Even with insurance, you may qualify.", script: "Do you offer financial hardship programs or sliding-scale fees?"),
            NegotiationStep(title: "Ask about payment plans", detail: "Interest-free plans are common.", script: "Can we set up a 0% interest payment plan?"),
        ]),
        NegotiationGuide(id: 3, title: "Negotiation Scripts", icon: "text.bubble", steps: [
            NegotiationStep(title: "Fair price argument", detail: "Use your research from Fair Price Lookup.", script: "I've researched fair prices for these procedures and the average in my area is $[fair price]. My bill is $[billed amount]. Can we discuss adjusting this?"),
            NegotiationStep(title: "Settle now offer", detail: "Offer to pay a lump sum today.", script: "I'm willing to pay $[offer amount] today if we can settle this account."),
            NegotiationStep(title: "Financial hardship", detail: "When you genuinely can't afford it.", script: "I'm unable to pay this full amount. What options do you have for reducing the bill?"),
            NegotiationStep(title: "Cash discount", detail: "Often 10-40% off.", script: "If I pay in cash/upfront today, is there a discount available?"),
        ]),
        NegotiationGuide(id: 4, title: "If They Say No", icon: "arrow.uturn.right", steps: [
            NegotiationStep(title: "Escalate", detail: "Ask for someone with authority to adjust bills.", script: "May I speak with a supervisor or patient financial services?"),
            NegotiationStep(title: "Written dispute", detail: "Put it in writing — providers must respond.", script: nil),
            NegotiationStep(title: "Insurance appeal", detail: "If a claim was denied, you can appeal. Ask your insurer for the appeals process.", script: nil),
            NegotiationStep(title: "State AG complaint", detail: "For egregious cases, file a complaint with your state Attorney General.", script: nil),
            NegotiationStep(title: "Hospital financial assistance", detail: "Check if you qualify for charity care — nonprofit hospitals must offer it.", script: nil),
        ]),
        NegotiationGuide(id: 5, title: "Payment Plan Negotiation", icon: "creditcard", steps: [
            NegotiationStep(title: "Ask about options", detail: "Most providers offer payment plans.", script: "What payment plan options do you offer?"),
            NegotiationStep(title: "Request 0% interest", detail: "Many hospitals offer interest-free plans.", script: "Can we set up a 0% interest payment plan?"),
            NegotiationStep(title: "Minimum payment", detail: "Find the lowest acceptable payment.", script: "What's the minimum monthly payment you'd accept?"),
            NegotiationStep(title: "Get it in writing", detail: "ALWAYS get any agreement documented. Bills can't go to collections while you're actively paying.", script: nil),
        ]),
        NegotiationGuide(id: 6, title: "What NOT to Say", icon: "xmark.circle", steps: [
            NegotiationStep(title: "Don't say \"I can't afford this\"", detail: "Say \"I'd like to discuss options\" instead. It keeps the conversation collaborative.", script: nil),
            NegotiationStep(title: "Don't say \"I'll pay whatever\"", detail: "Always negotiate. The first offer is rarely the best.", script: nil),
            NegotiationStep(title: "Don't give payment info early", detail: "Don't provide bank account or credit card info until you've agreed on an amount.", script: nil),
            NegotiationStep(title: "Don't agree verbally only", detail: "Get any agreement in writing before making payment.", script: nil),
            NegotiationStep(title: "Don't ignore bills", detail: "They can go to collections after 90-180 days. Always respond, even if to dispute.", script: nil),
        ]),
    ]
}
