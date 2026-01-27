import Foundation
import SwiftUI

@MainActor
class HealthDataStore: ObservableObject {
    @Published var entries: [HealthEntry] = []
    @Published var symptoms: [Symptom] = Symptom.commonSymptoms
    @Published var treatments: [Treatment] = Treatment.commonTreatments
    @Published var hroQuestions: [HROQuestion] = HROQuestion.defaultQuestions
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    private let repository: HealthEntryRepository
    private let apiService: APIService
    
    init(repository: HealthEntryRepository = HealthEntryRepository(),
         apiService: APIService = APIService()) {
        self.repository = repository
        self.apiService = apiService
        loadData()
    }
    
    func loadData() {
        entries = repository.loadEntries()
        if entries.isEmpty {
            entries = HealthEntry.sampleEntries
            saveData()
        }
        
        if let customSymptoms = repository.loadCustomSymptoms() {
            symptoms = Symptom.commonSymptoms + customSymptoms
        }
        
        if let customTreatments = repository.loadCustomTreatments() {
            treatments = Treatment.commonTreatments + customTreatments
        }
    }
    
    func saveData() {
        repository.saveEntries(entries)
    }
    
    func addEntry(_ entry: HealthEntry) {
        entries.insert(entry, at: 0)
        entries.sort { $0.date > $1.date }
        saveData()
    }
    
    func updateEntry(_ entry: HealthEntry) {
        if let index = entries.firstIndex(where: { $0.id == entry.id }) {
            entries[index] = entry
            saveData()
        }
    }
    
    func deleteEntry(_ entry: HealthEntry) {
        entries.removeAll { $0.id == entry.id }
        saveData()
    }
    
    func addCustomSymptom(_ symptom: Symptom) {
        var customSymptom = symptom
        customSymptom = Symptom(
            id: symptom.id,
            name: symptom.name,
            category: symptom.category,
            icon: symptom.icon,
            isCustom: true
        )
        symptoms.append(customSymptom)
        repository.saveCustomSymptoms(symptoms.filter { $0.isCustom })
    }
    
    func addCustomTreatment(_ treatment: Treatment) {
        var customTreatment = treatment
        customTreatment = Treatment(
            id: treatment.id,
            name: treatment.name,
            category: treatment.category,
            icon: treatment.icon,
            defaultDosage: treatment.defaultDosage,
            isCustom: true
        )
        treatments.append(customTreatment)
        repository.saveCustomTreatments(treatments.filter { $0.isCustom })
    }
    
    var todayEntry: HealthEntry? {
        entries.first { Calendar.current.isDateInToday($0.date) }
    }
    
    var weeklyEntries: [HealthEntry] {
        let calendar = Calendar.current
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date())!
        return entries.filter { $0.date >= weekAgo }
    }
    
    var averageWellbeing: Double {
        guard !weeklyEntries.isEmpty else { return 0 }
        let total = weeklyEntries.reduce(0) { $0 + $1.overallWellbeing }
        return Double(total) / Double(weeklyEntries.count)
    }
    
    var mostFrequentSymptom: Symptom? {
        let allSymptoms = entries.flatMap { $0.symptoms.map { $0.symptom } }
        let counted = Dictionary(grouping: allSymptoms, by: { $0.id })
        return counted.max(by: { $0.value.count < $1.value.count })?.value.first
    }
    
    var mostEffectiveTreatment: Treatment? {
        let treatmentsWithEffectiveness = entries
            .flatMap { $0.treatments }
            .filter { $0.effectiveness != nil }
        
        let grouped = Dictionary(grouping: treatmentsWithEffectiveness, by: { $0.treatment.id })
        
        let averages = grouped.mapValues { entries -> Double in
            let total = entries.compactMap { $0.effectiveness }.reduce(0, +)
            return Double(total) / Double(entries.count)
        }
        
        guard let bestId = averages.max(by: { $0.value < $1.value })?.key else { return nil }
        return treatments.first { $0.id == bestId }
    }
    
    func syncWithServer() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let serverEntries = try await apiService.fetchEntries()
            await MainActor.run {
                for serverEntry in serverEntries {
                    if !entries.contains(where: { $0.id == serverEntry.id }) {
                        entries.append(serverEntry)
                    }
                }
                entries.sort { $0.date > $1.date }
                saveData()
                isLoading = false
            }
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
                isLoading = false
            }
        }
    }
    
    func uploadEntry(_ entry: HealthEntry) async {
        do {
            try await apiService.uploadEntry(entry)
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
            }
        }
    }
}
