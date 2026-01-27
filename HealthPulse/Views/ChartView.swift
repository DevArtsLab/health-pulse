import SwiftUI
import Charts

struct WellbeingChartView: View {
    let entries: [HealthEntry]
    let timeRange: Int
    
    var sortedEntries: [HealthEntry] {
        entries.sorted { $0.date < $1.date }
    }
    
    var body: some View {
        Chart(sortedEntries) { entry in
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
            .symbolSize(40)
        }
        .chartYScale(domain: 0...10)
        .chartYAxis {
            AxisMarks(values: [0, 2, 4, 6, 8, 10]) { value in
                AxisGridLine()
                AxisValueLabel()
            }
        }
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: min(timeRange, 7))) { value in
                AxisGridLine()
                AxisValueLabel(format: .dateTime.month().day())
            }
        }
    }
}

struct SymptomFrequencyChartView: View {
    let symptomCounts: [(String, Int)]
    
    var body: some View {
        Chart(symptomCounts.prefix(8), id: \.0) { symptom, count in
            BarMark(
                x: .value("Count", count),
                y: .value("Symptom", symptom)
            )
            .foregroundStyle(.orange.gradient)
            .cornerRadius(4)
            .annotation(position: .trailing) {
                Text("\(count)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .chartXAxis(.hidden)
    }
}

struct TreatmentEffectivenessChartView: View {
    let treatmentData: [(String, Double)]
    
    var body: some View {
        Chart(treatmentData.prefix(6), id: \.0) { treatment, effectiveness in
            BarMark(
                x: .value("Treatment", treatment),
                y: .value("Effectiveness", effectiveness)
            )
            .foregroundStyle(colorForEffectiveness(effectiveness))
            .cornerRadius(4)
        }
        .chartYScale(domain: 0...10)
        .chartYAxis {
            AxisMarks(values: [0, 2, 4, 6, 8, 10])
        }
        .chartXAxis {
            AxisMarks { value in
                AxisValueLabel(orientation: .verticalReversed)
            }
        }
    }
    
    private func colorForEffectiveness(_ value: Double) -> Color {
        switch value {
        case 0..<4: return .red
        case 4..<6: return .orange
        case 6..<8: return .yellow
        default: return .green
        }
    }
}

struct WeeklyComparisonChartView: View {
    let thisWeek: [HealthEntry]
    let lastWeek: [HealthEntry]
    
    var body: some View {
        Chart {
            ForEach(0..<7, id: \.self) { day in
                let thisWeekValue = valueForDay(day, in: thisWeek)
                let lastWeekValue = valueForDay(day, in: lastWeek)
                
                BarMark(
                    x: .value("Day", dayName(day)),
                    y: .value("This Week", thisWeekValue)
                )
                .foregroundStyle(.teal)
                .position(by: .value("Week", "This Week"))
                
                BarMark(
                    x: .value("Day", dayName(day)),
                    y: .value("Last Week", lastWeekValue)
                )
                .foregroundStyle(.gray.opacity(0.5))
                .position(by: .value("Week", "Last Week"))
            }
        }
        .chartYScale(domain: 0...10)
        .chartForegroundStyleScale([
            "This Week": Color.teal,
            "Last Week": Color.gray.opacity(0.5)
        ])
    }
    
    private func valueForDay(_ day: Int, in entries: [HealthEntry]) -> Int {
        let calendar = Calendar.current
        let entry = entries.first { entry in
            calendar.component(.weekday, from: entry.date) == day + 1
        }
        return entry?.overallWellbeing ?? 0
    }
    
    private func dayName(_ day: Int) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        let date = Calendar.current.date(from: DateComponents(weekday: day + 1))!
        return formatter.string(from: date)
    }
}

struct SymptomSeverityOverTimeView: View {
    let entries: [HealthEntry]
    let symptomName: String
    
    var symptomEntries: [(Date, Int)] {
        entries.compactMap { entry -> (Date, Int)? in
            guard let symptomEntry = entry.symptoms.first(where: { $0.symptom.name == symptomName }) else {
                return nil
            }
            return (entry.date, symptomEntry.severity)
        }.sorted { $0.0 < $1.0 }
    }
    
    var body: some View {
        Chart(symptomEntries, id: \.0) { date, severity in
            LineMark(
                x: .value("Date", date),
                y: .value("Severity", severity)
            )
            .foregroundStyle(.orange)
            .interpolationMethod(.catmullRom)
            
            PointMark(
                x: .value("Date", date),
                y: .value("Severity", severity)
            )
            .foregroundStyle(.orange)
        }
        .chartYScale(domain: 0...10)
    }
}

#Preview {
    VStack(spacing: 20) {
        WellbeingChartView(entries: HealthEntry.sampleEntries, timeRange: 7)
            .frame(height: 200)
        
        SymptomFrequencyChartView(symptomCounts: [
            ("Headache", 5),
            ("Fatigue", 4),
            ("Back Pain", 3)
        ])
        .frame(height: 120)
    }
    .padding()
}
