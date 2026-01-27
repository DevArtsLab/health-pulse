import SwiftUI

struct TreatmentRowView: View {
    let treatmentEntry: TreatmentEntry
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: treatmentEntry.treatment.icon)
                .font(.title3)
                .foregroundStyle(.blue)
                .frame(width: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(treatmentEntry.treatment.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                HStack(spacing: 8) {
                    if let dosage = treatmentEntry.dosage {
                        Text(dosage)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    Text("•")
                        .foregroundStyle(.secondary)
                    
                    Text(treatmentEntry.takenAt.timeString)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                if let effectiveness = treatmentEntry.effectiveness {
                    HStack(spacing: 4) {
                        Text("Effectiveness:")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        EffectivenessBar(value: effectiveness)
                    }
                }
            }
            
            Spacer()
            
            if let effectiveness = treatmentEntry.effectiveness {
                Text("\(effectiveness)/10")
                    .font(.caption)
                    .fontWeight(.medium)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(effectivenessColor(effectiveness).opacity(0.2))
                    .foregroundStyle(effectivenessColor(effectiveness))
                    .clipShape(Capsule())
            }
        }
        .padding(.vertical, 4)
    }
    
    private func effectivenessColor(_ value: Int) -> Color {
        switch value {
        case 1...3: return .red
        case 4...5: return .orange
        case 6...7: return .yellow
        case 8...10: return .green
        default: return .gray
        }
    }
}

struct EffectivenessBar: View {
    let value: Int
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(Color.gray.opacity(0.2))
                    .frame(height: 4)
                
                Rectangle()
                    .fill(barColor)
                    .frame(width: geometry.size.width * CGFloat(value) / 10, height: 4)
            }
            .clipShape(Capsule())
        }
        .frame(width: 60, height: 4)
    }
    
    private var barColor: Color {
        switch value {
        case 1...3: return .red
        case 4...5: return .orange
        case 6...7: return .yellow
        case 8...10: return .green
        default: return .gray
        }
    }
}

#Preview {
    VStack {
        TreatmentRowView(treatmentEntry: TreatmentEntry(
            treatment: Treatment(name: "Ibuprofen", category: .medication, icon: "pill", defaultDosage: "400mg"),
            dosage: "400mg",
            effectiveness: 8
        ))
        
        TreatmentRowView(treatmentEntry: TreatmentEntry(
            treatment: Treatment(name: "Yoga", category: .exercise, icon: "figure.yoga"),
            effectiveness: 6
        ))
    }
    .padding()
}
