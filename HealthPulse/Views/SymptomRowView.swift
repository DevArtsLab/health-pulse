import SwiftUI

struct SymptomRowView: View {
    let symptomEntry: SymptomEntry
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: symptomEntry.symptom.icon)
                .font(.title3)
                .foregroundStyle(severityColor)
                .frame(width: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(symptomEntry.symptom.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                HStack(spacing: 8) {
                    Text("Severity: \(symptomEntry.severity)/10")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    if let duration = symptomEntry.duration {
                        Text("•")
                            .foregroundStyle(.secondary)
                        Text(formatDuration(duration))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                
                if !symptomEntry.triggers.isEmpty {
                    HStack(spacing: 4) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.caption2)
                        Text(symptomEntry.triggers.joined(separator: ", "))
                            .font(.caption)
                    }
                    .foregroundStyle(.orange)
                }
            }
            
            Spacer()
            
            SeverityIndicator(value: symptomEntry.severity)
        }
        .padding(.vertical, 4)
    }
    
    private var severityColor: Color {
        switch symptomEntry.severity {
        case 1...3: return .green
        case 4...5: return .yellow
        case 6...7: return .orange
        case 8...10: return .red
        default: return .gray
        }
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes) min"
        }
    }
}

struct SeverityIndicator: View {
    let value: Int
    
    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<5) { index in
                Circle()
                    .fill(index < (value + 1) / 2 ? severityColor : Color.gray.opacity(0.2))
                    .frame(width: 6, height: 6)
            }
        }
    }
    
    private var severityColor: Color {
        switch value {
        case 1...3: return .green
        case 4...5: return .yellow
        case 6...7: return .orange
        case 8...10: return .red
        default: return .gray
        }
    }
}

#Preview {
    VStack {
        SymptomRowView(symptomEntry: SymptomEntry(
            symptom: Symptom(name: "Headache", category: .pain, icon: "brain.head.profile"),
            severity: 7,
            duration: 7200,
            triggers: ["Stress", "Lack of sleep"]
        ))
        
        SymptomRowView(symptomEntry: SymptomEntry(
            symptom: Symptom(name: "Fatigue", category: .fatigue, icon: "battery.25"),
            severity: 4
        ))
    }
    .padding()
}
