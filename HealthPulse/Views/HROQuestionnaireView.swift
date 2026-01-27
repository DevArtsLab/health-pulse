import SwiftUI

struct HROQuestionnaireView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var healthDataStore: HealthDataStore
    @State private var currentQuestionIndex = 0
    @State private var responses: [UUID: Int] = [:]
    @State private var showingCompletion = false
    
    var activeQuestions: [HROQuestion] {
        healthDataStore.hroQuestions.filter { $0.isActive }.sorted { $0.order < $1.order }
    }
    
    var currentQuestion: HROQuestion? {
        guard currentQuestionIndex < activeQuestions.count else { return nil }
        return activeQuestions[currentQuestionIndex]
    }
    
    var progress: Double {
        guard !activeQuestions.isEmpty else { return 0 }
        return Double(currentQuestionIndex) / Double(activeQuestions.count)
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                progressBar
                
                if showingCompletion {
                    completionView
                } else if let question = currentQuestion {
                    questionView(question)
                } else {
                    emptyStateView
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Daily Check-In")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
    
    private var progressBar: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(Color.gray.opacity(0.2))
                    .frame(height: 4)
                
                Rectangle()
                    .fill(Color.teal)
                    .frame(width: geometry.size.width * progress, height: 4)
                    .animation(.easeInOut, value: progress)
            }
        }
        .frame(height: 4)
    }
    
    private func questionView(_ question: HROQuestion) -> some View {
        VStack(spacing: 32) {
            Spacer()
            
            VStack(spacing: 16) {
                Image(systemName: question.category.icon)
                    .font(.system(size: 48))
                    .foregroundStyle(.teal)
                
                Text(question.text)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                Text("Question \(currentQuestionIndex + 1) of \(activeQuestions.count)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            VStack(spacing: 12) {
                ForEach(Array(question.options.enumerated()), id: \.element.id) { index, option in
                    Button(action: { selectOption(question: question, optionIndex: index) }) {
                        HStack {
                            Text(option.text)
                                .font(.body)
                                .fontWeight(.medium)
                            Spacer()
                            if responses[question.id] == index {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.teal)
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(responses[question.id] == index ? Color.teal.opacity(0.1) : Color(.systemBackground))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(responses[question.id] == index ? Color.teal : Color.gray.opacity(0.2), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)
            
            Spacer()
            
            HStack(spacing: 16) {
                if currentQuestionIndex > 0 {
                    Button(action: previousQuestion) {
                        HStack {
                            Image(systemName: "chevron.left")
                            Text("Back")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.systemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }
                
                Button(action: nextQuestion) {
                    HStack {
                        Text(currentQuestionIndex == activeQuestions.count - 1 ? "Complete" : "Next")
                        Image(systemName: currentQuestionIndex == activeQuestions.count - 1 ? "checkmark" : "chevron.right")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(responses[question.id] != nil ? Color.teal : Color.gray.opacity(0.3))
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
                .disabled(responses[question.id] == nil)
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
    }
    
    private var completionView: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(.green)
            
            Text("All Done!")
                .font(.title)
                .fontWeight(.bold)
            
            Text("Your responses have been recorded.\nKeep tracking to see your insights improve!")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            
            Spacer()
            
            summaryCard
            
            Spacer()
            
            Button(action: { dismiss() }) {
                Text("Done")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.teal)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
            .padding(.horizontal)
            .padding(.bottom)
        }
    }
    
    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Today's Summary")
                .font(.headline)
            
            ForEach(activeQuestions) { question in
                if let selectedIndex = responses[question.id] {
                    HStack {
                        Text(question.category.rawValue)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(question.options[selectedIndex].text)
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.text")
                .font(.system(size: 48))
                .foregroundStyle(.gray)
            Text("No questions available")
                .font(.headline)
            Text("Check your settings to enable questions")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
    
    private func selectOption(question: HROQuestion, optionIndex: Int) {
        withAnimation(.easeInOut(duration: 0.2)) {
            responses[question.id] = optionIndex
        }
    }
    
    private func previousQuestion() {
        withAnimation {
            currentQuestionIndex = max(0, currentQuestionIndex - 1)
        }
    }
    
    private func nextQuestion() {
        if currentQuestionIndex == activeQuestions.count - 1 {
            saveResponses()
            withAnimation {
                showingCompletion = true
            }
        } else {
            withAnimation {
                currentQuestionIndex += 1
            }
        }
    }
    
    private func saveResponses() {
        let hroResponses = responses.map { questionId, optionIndex in
            HROResponse(questionId: questionId, selectedOptionIndex: optionIndex)
        }
        
        if var todayEntry = healthDataStore.todayEntry {
            todayEntry.hroResponses.append(contentsOf: hroResponses)
            healthDataStore.updateEntry(todayEntry)
        } else {
            let newEntry = HealthEntry(hroResponses: hroResponses)
            healthDataStore.addEntry(newEntry)
        }
    }
}

#Preview {
    HROQuestionnaireView()
        .environmentObject(HealthDataStore())
}
