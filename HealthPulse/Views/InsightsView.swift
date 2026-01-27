import SwiftUI
import Charts

struct InsightsView: View {
    @EnvironmentObject var healthDataStore: HealthDataStore
    @State private var selectedTimeRange: TimeRange = .week
    
    enum TimeRange: String, CaseIterable {
        case week = "Week"
        case month = "Month"
        case threeMonths = "3 Months"
        
        var days: Int {
            switch self {
            case .week: return 7
            case .month: return 30
            case .threeMonths: return 90
            }
        }
    }
    
    var filteredEntries: [HealthEntry] {
        let cutoffDate = Date().daysAgo(selectedTimeRange.days)
        return healthDataStore.entries.filter { $0.date >= cutoffDate }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    timeRangePicker
                    wellbeingTrendChart
                    symptomFrequencyCard
                    treatmentEffectivenessCard
                    correlationsCard
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Insights")
        }
    }
    
    private var timeRangePicker: some View {
        Picker("Time Range", selection: $selectedTimeRange) {
            ForEach(TimeRange.allCases, id: \.self) { range in
                Text(range.rawValue).tag(range)
            }
        }
        .pickerStyle(.segmented)
    }
    
    private var wellbeingTrendChart: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Wellbeing Trend")
                .font(.headline)
            
            if filteredEntries.isEmpty {
                Text("No data available for this period")
                    .foregroundStyle(.secondary)
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
            } else {
                Chart(filteredEntries.sorted { $0.date < $1.date }) { entry in
                    LineMark(
                        x: .value("Date", entry.date),
                        y: .value("Wellbeing", entry.overallWellbeing)
                    )
                    .foregroundStyle(.teal)
                    .interpolationMethod(.catmullRom)
                    
                    AreaMark(
                        x: .value("Date", entry.date),
                        y: .value("Wellbeing", entry.overallWellbeing)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.teal.opacity(0.3), .teal.opacity(0.05)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .interpolationMethod(.catmullRom)
                    
                    PointMark(
                        x: .value("Date", entry.date),
                        y: .value("Wellbeing", entry.overallWellbeing)
                    )
                    .foregroundStyle(.teal)
                }
                .chartYScale(domain: 0...10)
                .chartYAxis {
                    AxisMarks(values: [0, 2, 4, 6, 8, 10])
                }
                .frame(height: 200)
            }
            
            HStack {
                VStack(alignment: .leading) {
                    Text("Average")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(String(format: "%.1f", averageWellbeing))
                        .font(.title2)
                        .fontWeight(.bold)
                }
                
                Spacer()
                
                VStack(alignment: .center) {
                    Text("Trend")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    HStack(spacing: 4) {
                        Image(systemName: trendIcon)
                            .foregroundStyle(trendColor)
                        Text(trendText)
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("Best Day")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    if let best = filteredEntries.max(by: { $0.overallWellbeing < $1.overallWellbeing }) {
                        Text(best.date.shortDate)
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
    
    private var symptomFrequencyCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Symptom Frequency")
                .font(.headline)
            
            let symptomCounts = countSymptoms()
            
            if symptomCounts.isEmpty {
                Text("No symptoms logged in this period")
                    .foregroundStyle(.secondary)
            } else {
                Chart(symptomCounts.prefix(5), id: \.0) { symptom, count in
                    BarMark(
                        x: .value("Count", count),
                        y: .value("Symptom", symptom)
                    )
                    .foregroundStyle(.orange.gradient)
                    .cornerRadius(4)
                }
                .frame(height: CGFloat(min(symptomCounts.count, 5)) * 40)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
    
    private var treatmentEffectivenessCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Treatment Effectiveness")
                .font(.headline)
            
            let treatmentEffectiveness = calculateTreatmentEffectiveness()
            
            if treatmentEffectiveness.isEmpty {
                Text("No treatment effectiveness data available")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(treatmentEffectiveness.prefix(5), id: \.0) { treatment, effectiveness in
                    HStack {
                        Text(treatment)
                            .font(.subheadline)
                        Spacer()
                        ProgressView(value: effectiveness / 10)
                            .progressViewStyle(.linear)
                            .frame(width: 100)
                            .tint(.green)
                        Text(String(format: "%.1f", effectiveness))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .frame(width: 30)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
    
    private var correlationsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Patterns & Correlations")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 12) {
                if let bestDay = findBestDayOfWeek() {
                    InsightItem(
                        icon: "calendar",
                        text: "You tend to feel best on \(bestDay)s",
                        color: .green
                    )
                }
                
                if let trigger = findCommonTrigger() {
                    InsightItem(
                        icon: "exclamationmark.triangle",
                        text: "Common symptom trigger: \(trigger)",
                        color: .orange
                    )
                }
                
                if let effectiveTreatment = findMostEffectiveTreatment() {
                    InsightItem(
                        icon: "star",
                        text: "\(effectiveTreatment) shows the best results",
                        color: .yellow
                    )
                }
                
                if filteredEntries.count < 7 {
                    InsightItem(
                        icon: "info.circle",
                        text: "Log more entries to see deeper insights",
                        color: .blue
                    )
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
    
    private var averageWellbeing: Double {
        guard !filteredEntries.isEmpty else { return 0 }
        let total = filteredEntries.reduce(0) { $0 + $1.overallWellbeing }
        return Double(total) / Double(filteredEntries.count)
    }
    
    private var trendIcon: String {
        let trend = calculateTrend()
        if trend > 0.5 { return "arrow.up.right" }
        if trend < -0.5 { return "arrow.down.right" }
        return "arrow.right"
    }
    
    private var trendColor: Color {
        let trend = calculateTrend()
        if trend > 0.5 { return .green }
        if trend < -0.5 { return .red }
        return .gray
    }
    
    private var trendText: String {
        let trend = calculateTrend()
        if trend > 0.5 { return "Improving" }
        if trend < -0.5 { return "Declining" }
        return "Stable"
    }
    
    private func calculateTrend() -> Double {
        guard filteredEntries.count >= 3 else { return 0 }
        let sorted = filteredEntries.sorted { $0.date < $1.date }
        let midpoint = sorted.count / 2
        
        let firstHalf = Array(sorted.prefix(midpoint))
        let secondHalf = Array(sorted.suffix(midpoint))
        
        let firstAvg = Double(firstHalf.reduce(0) { $0 + $1.overallWellbeing }) / Double(firstHalf.count)
        let secondAvg = Double(secondHalf.reduce(0) { $0 + $1.overallWellbeing }) / Double(secondHalf.count)
        
        return secondAvg - firstAvg
    }
    
    private func countSymptoms() -> [(String, Int)] {
        var counts: [String: Int] = [:]
        for entry in filteredEntries {
            for symptomEntry in entry.symptoms {
                counts[symptomEntry.symptom.name, default: 0] += 1
            }
        }
        return counts.sorted { $0.value > $1.value }
    }
    
    private func calculateTreatmentEffectiveness() -> [(String, Double)] {
        var totals: [String: (sum: Int, count: Int)] = [:]
        for entry in filteredEntries {
            for treatmentEntry in entry.treatments {
                if let effectiveness = treatmentEntry.effectiveness {
                    let name = treatmentEntry.treatment.name
                    let current = totals[name, default: (0, 0)]
                    totals[name] = (current.sum + effectiveness, current.count + 1)
                }
            }
        }
        return totals.map { ($0.key, Double($0.value.sum) / Double($0.value.count)) }
            .sorted { $0.1 > $1.1 }
    }
    
    private func findBestDayOfWeek() -> String? {
        guard !filteredEntries.isEmpty else { return nil }
        
        var dayTotals: [Int: (sum: Int, count: Int)] = [:]
        let calendar = Calendar.current
        
        for entry in filteredEntries {
            let weekday = calendar.component(.weekday, from: entry.date)
            let current = dayTotals[weekday, default: (0, 0)]
            dayTotals[weekday] = (current.sum + entry.overallWellbeing, current.count + 1)
        }
        
        let averages = dayTotals.mapValues { Double($0.sum) / Double($0.count) }
        guard let bestDay = averages.max(by: { $0.value < $1.value })?.key else { return nil }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        let weekdayDate = calendar.date(from: DateComponents(weekday: bestDay))!
        return formatter.string(from: weekdayDate)
    }
    
    private func findCommonTrigger() -> String? {
        var triggers: [String: Int] = [:]
        for entry in filteredEntries {
            for symptomEntry in entry.symptoms {
                for trigger in symptomEntry.triggers {
                    triggers[trigger, default: 0] += 1
                }
            }
        }
        return triggers.max(by: { $0.value < $1.value })?.key
    }
    
    private func findMostEffectiveTreatment() -> String? {
        let effectiveness = calculateTreatmentEffectiveness()
        return effectiveness.first?.0
    }
}

struct InsightItem: View {
    let icon: String
    let text: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .frame(width: 24)
            Text(text)
                .font(.subheadline)
        }
    }
}

#Preview {
    InsightsView()
        .environmentObject(HealthDataStore())
}
