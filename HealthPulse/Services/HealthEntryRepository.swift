import Foundation

class HealthEntryRepository {
    private let entriesKey = "health_entries"
    private let customSymptomsKey = "custom_symptoms"
    private let customTreatmentsKey = "custom_treatments"
    
    private let userDefaults: UserDefaults
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder
    
    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        
        self.encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        
        self.decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
    }
    
    func loadEntries() -> [HealthEntry] {
        guard let data = userDefaults.data(forKey: entriesKey) else {
            return []
        }
        
        do {
            return try decoder.decode([HealthEntry].self, from: data)
        } catch {
            print("Failed to decode entries: \(error)")
            return []
        }
    }
    
    func saveEntries(_ entries: [HealthEntry]) {
        do {
            let data = try encoder.encode(entries)
            userDefaults.set(data, forKey: entriesKey)
        } catch {
            print("Failed to encode entries: \(error)")
        }
    }
    
    func loadCustomSymptoms() -> [Symptom]? {
        guard let data = userDefaults.data(forKey: customSymptomsKey) else {
            return nil
        }
        
        do {
            return try decoder.decode([Symptom].self, from: data)
        } catch {
            print("Failed to decode custom symptoms: \(error)")
            return nil
        }
    }
    
    func saveCustomSymptoms(_ symptoms: [Symptom]) {
        do {
            let data = try encoder.encode(symptoms)
            userDefaults.set(data, forKey: customSymptomsKey)
        } catch {
            print("Failed to encode custom symptoms: \(error)")
        }
    }
    
    func loadCustomTreatments() -> [Treatment]? {
        guard let data = userDefaults.data(forKey: customTreatmentsKey) else {
            return nil
        }
        
        do {
            return try decoder.decode([Treatment].self, from: data)
        } catch {
            print("Failed to decode custom treatments: \(error)")
            return nil
        }
    }
    
    func saveCustomTreatments(_ treatments: [Treatment]) {
        do {
            let data = try encoder.encode(treatments)
            userDefaults.set(data, forKey: customTreatmentsKey)
        } catch {
            print("Failed to encode custom treatments: \(error)")
        }
    }
    
    func clearAllData() {
        userDefaults.removeObject(forKey: entriesKey)
        userDefaults.removeObject(forKey: customSymptomsKey)
        userDefaults.removeObject(forKey: customTreatmentsKey)
    }
}
