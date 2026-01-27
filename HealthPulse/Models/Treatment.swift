import Foundation

struct Treatment: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    var name: String
    var category: TreatmentCategory
    var icon: String
    var defaultDosage: String?
    var isCustom: Bool
    
    init(
        id: UUID = UUID(),
        name: String,
        category: TreatmentCategory,
        icon: String = "pill",
        defaultDosage: String? = nil,
        isCustom: Bool = false
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.icon = icon
        self.defaultDosage = defaultDosage
        self.isCustom = isCustom
    }
}

enum TreatmentCategory: String, Codable, CaseIterable {
    case medication = "Medication"
    case supplement = "Supplement"
    case therapy = "Therapy"
    case lifestyle = "Lifestyle"
    case diet = "Diet"
    case exercise = "Exercise"
    case alternative = "Alternative"
    case other = "Other"
    
    var icon: String {
        switch self {
        case .medication: return "pill"
        case .supplement: return "leaf"
        case .therapy: return "person.2"
        case .lifestyle: return "sun.max"
        case .diet: return "fork.knife"
        case .exercise: return "figure.run"
        case .alternative: return "sparkles"
        case .other: return "star"
        }
    }
    
    var color: String {
        switch self {
        case .medication: return "blue"
        case .supplement: return "green"
        case .therapy: return "purple"
        case .lifestyle: return "orange"
        case .diet: return "teal"
        case .exercise: return "red"
        case .alternative: return "pink"
        case .other: return "gray"
        }
    }
}

extension Treatment {
    static var commonTreatments: [Treatment] {
        [
            Treatment(name: "Ibuprofen", category: .medication, icon: "pill", defaultDosage: "400mg"),
            Treatment(name: "Acetaminophen", category: .medication, icon: "pill", defaultDosage: "500mg"),
            Treatment(name: "Vitamin D", category: .supplement, icon: "sun.max", defaultDosage: "2000 IU"),
            Treatment(name: "Magnesium", category: .supplement, icon: "leaf", defaultDosage: "400mg"),
            Treatment(name: "Omega-3", category: .supplement, icon: "drop", defaultDosage: "1000mg"),
            Treatment(name: "Physical Therapy", category: .therapy, icon: "figure.walk"),
            Treatment(name: "Meditation", category: .lifestyle, icon: "brain.head.profile"),
            Treatment(name: "Yoga", category: .exercise, icon: "figure.yoga"),
            Treatment(name: "Walking", category: .exercise, icon: "figure.walk"),
            Treatment(name: "Anti-inflammatory Diet", category: .diet, icon: "fork.knife"),
            Treatment(name: "Acupuncture", category: .alternative, icon: "sparkles"),
            Treatment(name: "Massage", category: .alternative, icon: "hand.raised")
        ]
    }
}
