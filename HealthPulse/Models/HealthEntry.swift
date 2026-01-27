import Foundation

struct HealthEntry: Identifiable, Codable, Equatable {
    let id: UUID
    var date: Date
    var overallWellbeing: Int
    var symptoms: [SymptomEntry]
    var treatments: [TreatmentEntry]
    var notes: String
    var hroResponses: [HROResponse]
    
    init(
        id: UUID = UUID(),
        date: Date = Date(),
        overallWellbeing: Int = 5,
        symptoms: [SymptomEntry] = [],
        treatments: [TreatmentEntry] = [],
        notes: String = "",
        hroResponses: [HROResponse] = []
    ) {
        self.id = id
        self.date = date
        self.overallWellbeing = overallWellbeing
        self.symptoms = symptoms
        self.treatments = treatments
        self.notes = notes
        self.hroResponses = hroResponses
    }
}

struct SymptomEntry: Identifiable, Codable, Equatable {
    let id: UUID
    var symptom: Symptom
    var severity: Int
    var duration: TimeInterval?
    var triggers: [String]
    
    init(
        id: UUID = UUID(),
        symptom: Symptom,
        severity: Int = 5,
        duration: TimeInterval? = nil,
        triggers: [String] = []
    ) {
        self.id = id
        self.symptom = symptom
        self.severity = severity
        self.duration = duration
        self.triggers = triggers
    }
}

struct TreatmentEntry: Identifiable, Codable, Equatable {
    let id: UUID
    var treatment: Treatment
    var dosage: String?
    var effectiveness: Int?
    var takenAt: Date
    
    init(
        id: UUID = UUID(),
        treatment: Treatment,
        dosage: String? = nil,
        effectiveness: Int? = nil,
        takenAt: Date = Date()
    ) {
        self.id = id
        self.treatment = treatment
        self.dosage = dosage
        self.effectiveness = effectiveness
        self.takenAt = takenAt
    }
}

struct HROResponse: Identifiable, Codable, Equatable {
    let id: UUID
    var questionId: UUID
    var selectedOptionIndex: Int
    var answeredAt: Date
    
    init(
        id: UUID = UUID(),
        questionId: UUID,
        selectedOptionIndex: Int,
        answeredAt: Date = Date()
    ) {
        self.id = id
        self.questionId = questionId
        self.selectedOptionIndex = selectedOptionIndex
        self.answeredAt = answeredAt
    }
}

extension HealthEntry {
    static var sampleEntries: [HealthEntry] {
        let calendar = Calendar.current
        return (0..<14).map { daysAgo in
            let date = calendar.date(byAdding: .day, value: -daysAgo, to: Date())!
            let wellbeing = Int.random(in: 3...8)
            
            var symptoms: [SymptomEntry] = []
            if Bool.random() {
                symptoms.append(SymptomEntry(
                    symptom: Symptom.commonSymptoms.randomElement()!,
                    severity: Int.random(in: 2...8)
                ))
            }
            
            var treatments: [TreatmentEntry] = []
            if Bool.random() {
                treatments.append(TreatmentEntry(
                    treatment: Treatment.commonTreatments.randomElement()!,
                    effectiveness: Int.random(in: 4...9)
                ))
            }
            
            return HealthEntry(
                date: date,
                overallWellbeing: wellbeing,
                symptoms: symptoms,
                treatments: treatments
            )
        }
    }
}
