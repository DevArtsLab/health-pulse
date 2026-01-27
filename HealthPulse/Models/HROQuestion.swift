import Foundation

struct HROQuestion: Identifiable, Codable, Equatable {
    let id: UUID
    var text: String
    var options: [HROOption]
    var category: HROCategory
    var isActive: Bool
    var order: Int
    
    init(
        id: UUID = UUID(),
        text: String,
        options: [HROOption],
        category: HROCategory,
        isActive: Bool = true,
        order: Int = 0
    ) {
        self.id = id
        self.text = text
        self.options = options
        self.category = category
        self.isActive = isActive
        self.order = order
    }
}

struct HROOption: Identifiable, Codable, Equatable {
    let id: UUID
    var text: String
    var value: Int
    
    init(id: UUID = UUID(), text: String, value: Int) {
        self.id = id
        self.text = text
        self.value = value
    }
}

enum HROCategory: String, Codable, CaseIterable {
    case symptoms = "Symptoms"
    case functioning = "Functioning"
    case quality = "Quality of Life"
    case treatment = "Treatment Response"
    case triggers = "Triggers"
    
    var icon: String {
        switch self {
        case .symptoms: return "waveform.path.ecg"
        case .functioning: return "figure.walk"
        case .quality: return "heart.circle"
        case .treatment: return "pill"
        case .triggers: return "exclamationmark.triangle"
        }
    }
}

extension HROQuestion {
    static var defaultQuestions: [HROQuestion] {
        [
            HROQuestion(
                text: "How would you rate your overall health today?",
                options: [
                    HROOption(text: "Very Poor", value: 1),
                    HROOption(text: "Poor", value: 2),
                    HROOption(text: "Fair", value: 3),
                    HROOption(text: "Good", value: 4),
                    HROOption(text: "Excellent", value: 5)
                ],
                category: .quality,
                order: 1
            ),
            HROQuestion(
                text: "Compared to yesterday, how are your symptoms?",
                options: [
                    HROOption(text: "Much Worse", value: 1),
                    HROOption(text: "Somewhat Worse", value: 2),
                    HROOption(text: "About the Same", value: 3),
                    HROOption(text: "Somewhat Better", value: 4),
                    HROOption(text: "Much Better", value: 5)
                ],
                category: .symptoms,
                order: 2
            ),
            HROQuestion(
                text: "How much did your symptoms interfere with your daily activities?",
                options: [
                    HROOption(text: "Completely", value: 1),
                    HROOption(text: "Quite a Bit", value: 2),
                    HROOption(text: "Moderately", value: 3),
                    HROOption(text: "A Little Bit", value: 4),
                    HROOption(text: "Not at All", value: 5)
                ],
                category: .functioning,
                order: 3
            ),
            HROQuestion(
                text: "How well did your treatments work today?",
                options: [
                    HROOption(text: "Not at All", value: 1),
                    HROOption(text: "Slightly", value: 2),
                    HROOption(text: "Moderately", value: 3),
                    HROOption(text: "Very Well", value: 4),
                    HROOption(text: "Extremely Well", value: 5)
                ],
                category: .treatment,
                order: 4
            ),
            HROQuestion(
                text: "Did you notice any triggers for your symptoms today?",
                options: [
                    HROOption(text: "Many Triggers", value: 1),
                    HROOption(text: "Some Triggers", value: 2),
                    HROOption(text: "Few Triggers", value: 3),
                    HROOption(text: "One Trigger", value: 4),
                    HROOption(text: "No Triggers", value: 5)
                ],
                category: .triggers,
                order: 5
            ),
            HROQuestion(
                text: "How would you rate your energy level today?",
                options: [
                    HROOption(text: "Very Low", value: 1),
                    HROOption(text: "Low", value: 2),
                    HROOption(text: "Moderate", value: 3),
                    HROOption(text: "High", value: 4),
                    HROOption(text: "Very High", value: 5)
                ],
                category: .quality,
                order: 6
            )
        ]
    }
}
