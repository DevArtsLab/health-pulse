import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var healthDataStore: HealthDataStore
    @State private var showingQuickLog = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    todaySummaryCard
                    weeklyOverviewCard
                    recentEntriesSection
                    insightsPreviewCard
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("HealthPulse")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { showingQuickLog = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                }
            }
            .sheet(isPresented: $showingQuickLog) {
                HROQuestionnaireView()
            }
            .refreshable {
                await healthDataStore.syncWithServer()
            }
        }
    }
    
    private var todaySummaryCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Today")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    Text(Date().relativeDescription)
                        .font(.title2)
                        .fontWeight(.bold)
                }
                Spacer()
                if let entry = healthDataStore.todayEntry {
                    WellbeingIndicator(value: entry.overallWellbeing)
                } else {
                    Text("No entry yet")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            
            if let entry = healthDataStore.todayEntry {
                Divider()
                HStack(spacing: 20) {
                    StatItem(
                        icon: "waveform.path.ecg",
                        value: "\(entry.symptoms.count)",
                        label: "Symptoms"
                    )
                    StatItem(
                        icon: "pill",
                        value: "\(entry.treatments.count)",
                        label: "Treatments"
                    )
                    StatItem(
                        icon: "checkmark.circle",
                        value: "\(entry.hroResponses.count)",
                        label: "HRO Responses"
                    )
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
    
    private var weeklyOverviewCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("This Week")
                    .font(.headline)
                Spacer()
                Text("Avg: \(String(format: "%.1f", healthDataStore.averageWellbeing))/10")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            HStack(spacing: 8) {
                ForEach(0..<7, id: \.self) { dayOffset in
                    let date = Date().daysAgo(6 - dayOffset)
                    let entry = healthDataStore.entries.first {
                        Calendar.current.isDate($0.date, inSameDayAs: date)
                    }
                    
                    VStack(spacing: 4) {
                        Circle()
                            .fill(colorForWellbeing(entry?.overallWellbeing))
                            .frame(width: 32, height: 32)
                            .overlay {
                                if let value = entry?.overallWellbeing {
                                    Text("\(value)")
                                        .font(.caption2)
                                        .fontWeight(.bold)
                                        .foregroundStyle(.white)
                                }
                            }
                        
                        Text(dayLabel(for: date))
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
    
    private var recentEntriesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Entries")
                .font(.headline)
            
            ForEach(healthDataStore.entries.prefix(3)) { entry in
                NavigationLink(destination: EntryDetailView(entry: entry)) {
                    RecentEntryRow(entry: entry)
                }
                .buttonStyle(.plain)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
    
    private var insightsPreviewCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Quick Insights")
                    .font(.headline)
                Spacer()
                NavigationLink("See All", destination: InsightsView())
                    .font(.subheadline)
            }
            
            if let symptom = healthDataStore.mostFrequentSymptom {
                InsightRow(
                    icon: symptom.icon,
                    title: "Most Tracked Symptom",
                    value: symptom.name,
                    color: .orange
                )
            }
            
            if let treatment = healthDataStore.mostEffectiveTreatment {
                InsightRow(
                    icon: treatment.icon,
                    title: "Most Effective Treatment",
                    value: treatment.name,
                    color: .green
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
    
    private func colorForWellbeing(_ value: Int?) -> Color {
        guard let value = value else { return .gray.opacity(0.3) }
        switch value {
        case 1...3: return .red
        case 4...5: return .orange
        case 6...7: return .yellow
        case 8...10: return .green
        default: return .gray
        }
    }
    
    private func dayLabel(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return String(formatter.string(from: date).prefix(1))
    }
}

struct WellbeingIndicator: View {
    let value: Int
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.gray.opacity(0.2), lineWidth: 6)
            Circle()
                .trim(from: 0, to: CGFloat(value) / 10.0)
                .stroke(colorForValue, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text("\(value)")
                .font(.title3)
                .fontWeight(.bold)
        }
        .frame(width: 50, height: 50)
    }
    
    private var colorForValue: Color {
        switch value {
        case 1...3: return .red
        case 4...5: return .orange
        case 6...7: return .yellow
        case 8...10: return .green
        default: return .gray
        }
    }
}

struct StatItem: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.teal)
            Text(value)
                .font(.headline)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct RecentEntryRow: View {
    let entry: HealthEntry
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.date.relativeDescription)
                    .font(.subheadline)
                    .fontWeight(.medium)
                HStack(spacing: 8) {
                    if !entry.symptoms.isEmpty {
                        Label("\(entry.symptoms.count) symptoms", systemImage: "waveform.path.ecg")
                    }
                    if !entry.treatments.isEmpty {
                        Label("\(entry.treatments.count) treatments", systemImage: "pill")
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            Spacer()
            WellbeingIndicator(value: entry.overallWellbeing)
                .scaleEffect(0.7)
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 8)
    }
}

struct InsightRow: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            Spacer()
        }
    }
}

struct EntryDetailView: View {
    let entry: HealthEntry
    @EnvironmentObject var healthDataStore: HealthDataStore
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                VStack(spacing: 8) {
                    Text("Overall Wellbeing")
                        .font(.headline)
                    WellbeingIndicator(value: entry.overallWellbeing)
                        .scaleEffect(1.5)
                        .padding()
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(.systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                
                if !entry.symptoms.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Symptoms")
                            .font(.headline)
                        ForEach(entry.symptoms) { symptomEntry in
                            SymptomRowView(symptomEntry: symptomEntry)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                
                if !entry.treatments.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Treatments")
                            .font(.headline)
                        ForEach(entry.treatments) { treatmentEntry in
                            TreatmentRowView(treatmentEntry: treatmentEntry)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                
                if !entry.notes.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Notes")
                            .font(.headline)
                        Text(entry.notes)
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(entry.date.relativeDescription)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    DashboardView()
        .environmentObject(HealthDataStore())
}
