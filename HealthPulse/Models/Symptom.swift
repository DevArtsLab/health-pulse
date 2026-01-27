import Foundation

struct Symptom: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    var name: String
    var category: SymptomCategory
    var icon: String
    var isCustom: Bool
    
    init(
        id: UUID = UUID(),
        name: String,
        category: SymptomCategory,
        icon: String = "cross.circle",
        isCustom: Bool = false
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.icon = icon
        self.isCustom = isCustom
    }
}

enum SymptomCategory: String, Codable, CaseIterable {
    case pain = "Pain"
    case fatigue = "Fatigue"
    case neurological = "Neurological"
    case digestive = "Digestive"
    case respiratory = "Respiratory"
    case mood = "Mood"
    case sleep = "Sleep"
    case other = "Other"
    
    var icon: String {
        switch self {
        case .pain: return "bolt.heart"
        case .fatigue: return "battery.25"
        case .neurological: return "brain.head.profile"
        case .digestive: return "stomach"
        case .respiratory: return "lungs"
        case .mood: return "face.smiling"
        case .sleep: return "moon.zzz"
        case .other: return "staroflife"
        }
    }
    
    var color: String {
        switch self {
        case .pain: return "red"
        case .fatigue: return "orange"
        case .neurological: return "purple"
        case .digestive: return "green"
        case .respiratory: return "blue"
        case .mood: return "yellow"
        case .sleep: return "indigo"
        case .other: return "gray"
        }
    }
}

extension Symptom {
    static var commonSymptoms: [Symptom] {
        [
            Symptom(name: "Headache", category: .pain, icon: "brain.head.profile"),
            Symptom(name: "Joint Pain", category: .pain, icon: "figure.arms.open"),
            Symptom(name: "Muscle Pain", category: .pain, icon: "figure.strengthtraining.traditional"),
            Symptom(name: "Back Pain", category: .pain, icon: "figure.stand"),
            Symptom(name: "Fatigue", category: .fatigue, icon: "battery.25"),
            Symptom(name: "Low Energy", category: .fatigue, icon: "bolt.slash"),
            Symptom(name: "Brain Fog", category: .neurological, icon: "cloud"),
            Symptom(name: "Dizziness", category: .neurological, icon: "arrow.triangle.2.circlepath"),
            Symptom(name: "Nausea", category: .digestive, icon: "stomach"),
            Symptom(name: "Bloating", category: .digestive, icon: "circle.dashed"),
            Symptom(name: "Shortness of Breath", category: .respiratory, icon: "lungs"),
            Symptom(name: "Cough", category: .respiratory, icon: "waveform"),
            Symptom(name: "Anxiety", category: .mood, icon: "exclamationmark.triangle"),
            Symptom(name: "Low Mood", category: .mood, icon: "cloud.rain"),
            Symptom(name: "Insomnia", category: .sleep, icon: "moon.zzz"),
            Symptom(name: "Poor Sleep Quality", category: .sleep, icon: "bed.double")
        ]
    }
}
