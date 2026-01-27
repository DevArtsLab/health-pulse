import SwiftUI

struct LogEntryView: View {
    @EnvironmentObject var healthDataStore: HealthDataStore
    @State private var overallWellbeing: Double = 5
    @State private var selectedSymptoms: [SymptomEntry] = []
    @State private var selectedTreatments: [TreatmentEntry] = []
    @State private var notes: String = ""
    @State private var showingSymptomPicker = false
    @State private var showingTreatmentPicker = false
    @State private var showingHROQuestionnaire = false
    @State private var showingSaveConfirmation = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(spacing: 16) {
                        Text("How are you feeling today?")
                            .font(.headline)
                        
                        HStack {
                            Text("😢")
                                .font(.title)
                            Slider(value: $overallWellbeing, in: 1...10, step: 1)
                                .tint(.teal)
                            Text("😊")
                                .font(.title)
                        }
                        
                        Text("\(Int(overallWellbeing))/10")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundStyle(.teal)
                    }
                    .padding(.vertical, 8)
                } header: {
                    Text("Overall Wellbeing")
                }
                
                Section {
                    if selectedSymptoms.isEmpty {
                        Button(action: { showingSymptomPicker = true }) {
                            Label("Add Symptoms", systemImage: "plus.circle")
                        }
                    } else {
                        ForEach(selectedSymptoms) { symptomEntry in
                            SymptomEntryRow(
                                symptomEntry: binding(for: symptomEntry),
                                onDelete: { removeSymptom(symptomEntry) }
                            )
                        }
                        Button(action: { showingSymptomPicker = true }) {
                            Label("Add More", systemImage: "plus")
                                .font(.subheadline)
                        }
                    }
                } header: {
                    Text("Symptoms")
                } footer: {
                    Text("Track any symptoms you're experiencing")
                }
                
                Section {
                    if selectedTreatments.isEmpty {
                        Button(action: { showingTreatmentPicker = true }) {
                            Label("Add Treatments", systemImage: "plus.circle")
                        }
                    } else {
                        ForEach(selectedTreatments) { treatmentEntry in
                            TreatmentEntryRow(
                                treatmentEntry: binding(for: treatmentEntry),
                                onDelete: { removeTreatment(treatmentEntry) }
                            )
                        }
                        Button(action: { showingTreatmentPicker = true }) {
                            Label("Add More", systemImage: "plus")
                                .font(.subheadline)
                        }
                    }
                } header: {
                    Text("Treatments")
                } footer: {
                    Text("Record medications, supplements, or therapies")
                }
                
                Section {
                    Button(action: { showingHROQuestionnaire = true }) {
                        HStack {
                            Image(systemName: "list.bullet.clipboard")
                                .foregroundStyle(.teal)
                            Text("Complete Daily Questionnaire")
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .buttonStyle(.plain)
                } header: {
                    Text("Home-Reported Outcomes")
                } footer: {
                    Text("Answer personalized questions to track your health journey")
                }
                
                Section {
                    TextEditor(text: $notes)
                        .frame(minHeight: 100)
                } header: {
                    Text("Notes")
                } footer: {
                    Text("Any additional observations or context")
                }
                
                Section {
                    Button(action: saveEntry) {
                        HStack {
                            Spacer()
                            Label("Save Entry", systemImage: "checkmark.circle.fill")
                                .font(.headline)
                            Spacer()
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.teal)
                    .listRowBackground(Color.clear)
                }
            }
            .navigationTitle("Log Entry")
            .sheet(isPresented: $showingSymptomPicker) {
                SymptomPickerView(selectedSymptoms: $selectedSymptoms)
            }
            .sheet(isPresented: $showingTreatmentPicker) {
                TreatmentPickerView(selectedTreatments: $selectedTreatments)
            }
            .sheet(isPresented: $showingHROQuestionnaire) {
                HROQuestionnaireView()
            }
            .alert("Entry Saved", isPresented: $showingSaveConfirmation) {
                Button("OK") { resetForm() }
            } message: {
                Text("Your health entry has been recorded.")
            }
        }
    }
    
    private func binding(for symptomEntry: SymptomEntry) -> Binding<SymptomEntry> {
        guard let index = selectedSymptoms.firstIndex(where: { $0.id == symptomEntry.id }) else {
            fatalError("Symptom not found")
        }
        return $selectedSymptoms[index]
    }
    
    private func binding(for treatmentEntry: TreatmentEntry) -> Binding<TreatmentEntry> {
        guard let index = selectedTreatments.firstIndex(where: { $0.id == treatmentEntry.id }) else {
            fatalError("Treatment not found")
        }
        return $selectedTreatments[index]
    }
    
    private func removeSymptom(_ symptomEntry: SymptomEntry) {
        selectedSymptoms.removeAll { $0.id == symptomEntry.id }
    }
    
    private func removeTreatment(_ treatmentEntry: TreatmentEntry) {
        selectedTreatments.removeAll { $0.id == treatmentEntry.id }
    }
    
    private func saveEntry() {
        let entry = HealthEntry(
            overallWellbeing: Int(overallWellbeing),
            symptoms: selectedSymptoms,
            treatments: selectedTreatments,
            notes: notes
        )
        healthDataStore.addEntry(entry)
        
        Task {
            await healthDataStore.uploadEntry(entry)
        }
        
        showingSaveConfirmation = true
    }
    
    private func resetForm() {
        overallWellbeing = 5
        selectedSymptoms = []
        selectedTreatments = []
        notes = ""
    }
}

struct SymptomEntryRow: View {
    @Binding var symptomEntry: SymptomEntry
    let onDelete: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: symptomEntry.symptom.icon)
                    .foregroundStyle(.orange)
                Text(symptomEntry.symptom.name)
                    .fontWeight(.medium)
                Spacer()
                Button(action: onDelete) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.gray)
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Severity: \(symptomEntry.severity)/10")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Slider(value: Binding(
                    get: { Double(symptomEntry.severity) },
                    set: { symptomEntry.severity = Int($0) }
                ), in: 1...10, step: 1)
                .tint(.orange)
            }
        }
        .padding(.vertical, 4)
    }
}

struct TreatmentEntryRow: View {
    @Binding var treatmentEntry: TreatmentEntry
    let onDelete: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: treatmentEntry.treatment.icon)
                    .foregroundStyle(.blue)
                Text(treatmentEntry.treatment.name)
                    .fontWeight(.medium)
                Spacer()
                Button(action: onDelete) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.gray)
                }
            }
            
            if let dosage = treatmentEntry.treatment.defaultDosage {
                TextField("Dosage", text: Binding(
                    get: { treatmentEntry.dosage ?? dosage },
                    set: { treatmentEntry.dosage = $0 }
                ))
                .font(.caption)
                .textFieldStyle(.roundedBorder)
            }
            
            if let effectiveness = treatmentEntry.effectiveness {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Effectiveness: \(effectiveness)/10")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Slider(value: Binding(
                        get: { Double(effectiveness) },
                        set: { treatmentEntry.effectiveness = Int($0) }
                    ), in: 1...10, step: 1)
                    .tint(.green)
                }
            } else {
                Button("Rate Effectiveness") {
                    treatmentEntry.effectiveness = 5
                }
                .font(.caption)
            }
        }
        .padding(.vertical, 4)
    }
}

struct SymptomPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var healthDataStore: HealthDataStore
    @Binding var selectedSymptoms: [SymptomEntry]
    @State private var searchText = ""
    
    var filteredSymptoms: [Symptom] {
        if searchText.isEmpty {
            return healthDataStore.symptoms
        }
        return healthDataStore.symptoms.filter {
            $0.name.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var groupedSymptoms: [SymptomCategory: [Symptom]] {
        Dictionary(grouping: filteredSymptoms, by: { $0.category })
    }
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(SymptomCategory.allCases, id: \.self) { category in
                    if let symptoms = groupedSymptoms[category], !symptoms.isEmpty {
                        Section(category.rawValue) {
                            ForEach(symptoms) { symptom in
                                Button(action: { addSymptom(symptom) }) {
                                    HStack {
                                        Image(systemName: symptom.icon)
                                            .foregroundStyle(.orange)
                                            .frame(width: 24)
                                        Text(symptom.name)
                                        Spacer()
                                        if isSelected(symptom) {
                                            Image(systemName: "checkmark")
                                                .foregroundStyle(.teal)
                                        }
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search symptoms")
            .navigationTitle("Add Symptoms")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
    
    private func isSelected(_ symptom: Symptom) -> Bool {
        selectedSymptoms.contains { $0.symptom.id == symptom.id }
    }
    
    private func addSymptom(_ symptom: Symptom) {
        if isSelected(symptom) {
            selectedSymptoms.removeAll { $0.symptom.id == symptom.id }
        } else {
            selectedSymptoms.append(SymptomEntry(symptom: symptom))
        }
    }
}

struct TreatmentPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var healthDataStore: HealthDataStore
    @Binding var selectedTreatments: [TreatmentEntry]
    @State private var searchText = ""
    
    var filteredTreatments: [Treatment] {
        if searchText.isEmpty {
            return healthDataStore.treatments
        }
        return healthDataStore.treatments.filter {
            $0.name.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var groupedTreatments: [TreatmentCategory: [Treatment]] {
        Dictionary(grouping: filteredTreatments, by: { $0.category })
    }
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(TreatmentCategory.allCases, id: \.self) { category in
                    if let treatments = groupedTreatments[category], !treatments.isEmpty {
                        Section(category.rawValue) {
                            ForEach(treatments) { treatment in
                                Button(action: { addTreatment(treatment) }) {
                                    HStack {
                                        Image(systemName: treatment.icon)
                                            .foregroundStyle(.blue)
                                            .frame(width: 24)
                                        VStack(alignment: .leading) {
                                            Text(treatment.name)
                                            if let dosage = treatment.defaultDosage {
                                                Text(dosage)
                                                    .font(.caption)
                                                    .foregroundStyle(.secondary)
                                            }
                                        }
                                        Spacer()
                                        if isSelected(treatment) {
                                            Image(systemName: "checkmark")
                                                .foregroundStyle(.teal)
                                        }
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search treatments")
            .navigationTitle("Add Treatments")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
    
    private func isSelected(_ treatment: Treatment) -> Bool {
        selectedTreatments.contains { $0.treatment.id == treatment.id }
    }
    
    private func addTreatment(_ treatment: Treatment) {
        if isSelected(treatment) {
            selectedTreatments.removeAll { $0.treatment.id == treatment.id }
        } else {
            selectedTreatments.append(TreatmentEntry(treatment: treatment))
        }
    }
}

#Preview {
    LogEntryView()
        .environmentObject(HealthDataStore())
}
