import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var healthDataStore: HealthDataStore
    @State private var showingAddSymptom = false
    @State private var showingAddTreatment = false
    @State private var showingExportOptions = false
    @State private var showingClearDataAlert = false
    @State private var notificationsEnabled = true
    @State private var reminderTime = Date()
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    NavigationLink {
                        ManageSymptomsView()
                    } label: {
                        Label("Manage Symptoms", systemImage: "waveform.path.ecg")
                    }
                    
                    NavigationLink {
                        ManageTreatmentsView()
                    } label: {
                        Label("Manage Treatments", systemImage: "pill")
                    }
                    
                    NavigationLink {
                        ManageQuestionsView()
                    } label: {
                        Label("Customize Questions", systemImage: "list.bullet.clipboard")
                    }
                } header: {
                    Text("Personalization")
                }
                
                Section {
                    Toggle(isOn: $notificationsEnabled) {
                        Label("Daily Reminders", systemImage: "bell")
                    }
                    
                    if notificationsEnabled {
                        DatePicker(
                            "Reminder Time",
                            selection: $reminderTime,
                            displayedComponents: .hourAndMinute
                        )
                    }
                } header: {
                    Text("Notifications")
                }
                
                Section {
                    Button {
                        showingExportOptions = true
                    } label: {
                        Label("Export Data", systemImage: "square.and.arrow.up")
                    }
                    
                    NavigationLink {
                        DataPrivacyView()
                    } label: {
                        Label("Privacy & Data", systemImage: "lock.shield")
                    }
                } header: {
                    Text("Data")
                }
                
                Section {
                    NavigationLink {
                        AboutView()
                    } label: {
                        Label("About HealthPulse", systemImage: "info.circle")
                    }
                    
                    Link(destination: URL(string: "https://github.com/portfolio/healthpulse")!) {
                        Label("View on GitHub", systemImage: "link")
                    }
                } header: {
                    Text("About")
                }
                
                Section {
                    Button(role: .destructive) {
                        showingClearDataAlert = true
                    } label: {
                        Label("Clear All Data", systemImage: "trash")
                            .foregroundStyle(.red)
                    }
                } footer: {
                    Text("This will permanently delete all your health entries and custom items.")
                }
            }
            .navigationTitle("Settings")
            .alert("Clear All Data?", isPresented: $showingClearDataAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Clear", role: .destructive) {
                    clearAllData()
                }
            } message: {
                Text("This action cannot be undone. All your health entries will be permanently deleted.")
            }
            .sheet(isPresented: $showingExportOptions) {
                ExportOptionsView()
            }
        }
    }
    
    private func clearAllData() {
        healthDataStore.entries = []
        HealthEntryRepository().clearAllData()
    }
}

struct ManageSymptomsView: View {
    @EnvironmentObject var healthDataStore: HealthDataStore
    @State private var showingAddSymptom = false
    @State private var newSymptomName = ""
    @State private var newSymptomCategory: SymptomCategory = .other
    
    var body: some View {
        List {
            Section("Common Symptoms") {
                ForEach(Symptom.commonSymptoms) { symptom in
                    SymptomListRow(symptom: symptom, isCustom: false)
                }
            }
            
            Section("Custom Symptoms") {
                ForEach(healthDataStore.symptoms.filter { $0.isCustom }) { symptom in
                    SymptomListRow(symptom: symptom, isCustom: true)
                }
                
                Button {
                    showingAddSymptom = true
                } label: {
                    Label("Add Custom Symptom", systemImage: "plus")
                }
            }
        }
        .navigationTitle("Manage Symptoms")
        .sheet(isPresented: $showingAddSymptom) {
            NavigationStack {
                Form {
                    TextField("Symptom Name", text: $newSymptomName)
                    
                    Picker("Category", selection: $newSymptomCategory) {
                        ForEach(SymptomCategory.allCases, id: \.self) { category in
                            Text(category.rawValue).tag(category)
                        }
                    }
                }
                .navigationTitle("Add Symptom")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Cancel") { showingAddSymptom = false }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Add") {
                            addSymptom()
                            showingAddSymptom = false
                        }
                        .disabled(newSymptomName.isEmpty)
                    }
                }
            }
        }
    }
    
    private func addSymptom() {
        let symptom = Symptom(
            name: newSymptomName,
            category: newSymptomCategory,
            icon: newSymptomCategory.icon,
            isCustom: true
        )
        healthDataStore.addCustomSymptom(symptom)
        newSymptomName = ""
        newSymptomCategory = .other
    }
}

struct SymptomListRow: View {
    let symptom: Symptom
    let isCustom: Bool
    
    var body: some View {
        HStack {
            Image(systemName: symptom.icon)
                .foregroundStyle(.orange)
                .frame(width: 24)
            Text(symptom.name)
            Spacer()
            Text(symptom.category.rawValue)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

struct ManageTreatmentsView: View {
    @EnvironmentObject var healthDataStore: HealthDataStore
    @State private var showingAddTreatment = false
    @State private var newTreatmentName = ""
    @State private var newTreatmentCategory: TreatmentCategory = .other
    @State private var newTreatmentDosage = ""
    
    var body: some View {
        List {
            Section("Common Treatments") {
                ForEach(Treatment.commonTreatments) { treatment in
                    TreatmentListRow(treatment: treatment, isCustom: false)
                }
            }
            
            Section("Custom Treatments") {
                ForEach(healthDataStore.treatments.filter { $0.isCustom }) { treatment in
                    TreatmentListRow(treatment: treatment, isCustom: true)
                }
                
                Button {
                    showingAddTreatment = true
                } label: {
                    Label("Add Custom Treatment", systemImage: "plus")
                }
            }
        }
        .navigationTitle("Manage Treatments")
        .sheet(isPresented: $showingAddTreatment) {
            NavigationStack {
                Form {
                    TextField("Treatment Name", text: $newTreatmentName)
                    
                    Picker("Category", selection: $newTreatmentCategory) {
                        ForEach(TreatmentCategory.allCases, id: \.self) { category in
                            Text(category.rawValue).tag(category)
                        }
                    }
                    
                    TextField("Default Dosage (optional)", text: $newTreatmentDosage)
                }
                .navigationTitle("Add Treatment")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Cancel") { showingAddTreatment = false }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Add") {
                            addTreatment()
                            showingAddTreatment = false
                        }
                        .disabled(newTreatmentName.isEmpty)
                    }
                }
            }
        }
    }
    
    private func addTreatment() {
        let treatment = Treatment(
            name: newTreatmentName,
            category: newTreatmentCategory,
            icon: newTreatmentCategory.icon,
            defaultDosage: newTreatmentDosage.isEmpty ? nil : newTreatmentDosage,
            isCustom: true
        )
        healthDataStore.addCustomTreatment(treatment)
        newTreatmentName = ""
        newTreatmentCategory = .other
        newTreatmentDosage = ""
    }
}

struct TreatmentListRow: View {
    let treatment: Treatment
    let isCustom: Bool
    
    var body: some View {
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
            Text(treatment.category.rawValue)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

struct ManageQuestionsView: View {
    @EnvironmentObject var healthDataStore: HealthDataStore
    
    var body: some View {
        List {
            ForEach(healthDataStore.hroQuestions) { question in
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: question.category.icon)
                            .foregroundStyle(.teal)
                        Text(question.text)
                            .font(.subheadline)
                    }
                    
                    Text("\(question.options.count) options")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }
        }
        .navigationTitle("HRO Questions")
    }
}

struct DataPrivacyView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Your Privacy Matters")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("HealthPulse stores all your health data locally on your device. We do not collect, transmit, or share any of your personal health information.")
                
                Divider()
                
                VStack(alignment: .leading, spacing: 12) {
                    Label("Data stored locally on device", systemImage: "iphone")
                    Label("No data sent to external servers", systemImage: "xmark.shield")
                    Label("Export your data anytime", systemImage: "square.and.arrow.up")
                    Label("Delete all data with one tap", systemImage: "trash")
                }
                .font(.subheadline)
                
                Spacer()
            }
            .padding()
        }
        .navigationTitle("Privacy & Data")
    }
}

struct ExportOptionsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedFormat: ExportFormat = .json
    
    enum ExportFormat: String, CaseIterable {
        case json = "JSON"
        case csv = "CSV"
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Export Format") {
                    Picker("Format", selection: $selectedFormat) {
                        ForEach(ExportFormat.allCases, id: \.self) { format in
                            Text(format.rawValue).tag(format)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                Section {
                    Button {
                        exportData()
                    } label: {
                        Label("Export All Data", systemImage: "square.and.arrow.up")
                    }
                }
            }
            .navigationTitle("Export Data")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
    
    private func exportData() {
        dismiss()
    }
}

struct AboutView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Image(systemName: "heart.text.square.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(.teal)
                
                Text("HealthPulse")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Version 1.0.0")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                VStack(alignment: .leading, spacing: 16) {
                    Text("About")
                        .font(.headline)
                    
                    Text("HealthPulse is a personal health tracking app inspired by Home-Reported Outcomes (HROs). Track your symptoms, treatments, and overall wellbeing to gain insights into your health journey.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                    
                    Divider()
                    
                    Text("Built With")
                        .font(.headline)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Label("SwiftUI", systemImage: "swift")
                        Label("Swift Charts", systemImage: "chart.line.uptrend.xyaxis")
                        Label("Local Storage", systemImage: "internaldrive")
                    }
                    .font(.subheadline)
                }
                .padding()
                .background(Color(.systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                
                Text("Made with ❤️ for better health outcomes")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    SettingsView()
        .environmentObject(HealthDataStore())
}
