//
//  GoalsView.swift
//  BitTrade
//

import SwiftUI

struct GoalsView: View {
    
    @StateObject private var viewModel = GoalsViewModel()
    @State private var showingAddGoal = false
    @State private var showingHabits = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    
                    // Header Buttons
                    headerButtons
                    
                    // Goals List
                    if viewModel.goals.isEmpty {
                        emptyGoalsState
                    } else {
                        goalsSection
                    }
                    
                    // Habits Preview
                    habitsPreview
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Cele i Nawyki")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { showingAddGoal = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddGoal) {
                AddGoalSheet(viewModel: viewModel)
            }
            .sheet(isPresented: $showingHabits) {
                HabitTrackerView(viewModel: viewModel)
            }
            .onAppear {
                viewModel.loadGoals()
                viewModel.loadHabits()
            }
        }
    }
    
    private var headerButtons: some View {
        HStack(spacing: 12) {
            Button(action: { showingAddGoal = true }) {
                Label("Nowy cel", systemImage: "target")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            
            Button(action: { showingHabits = true }) {
                Label("Nawyki", systemImage: "checkmark.circle")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.accentColor)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }
    
    private var emptyGoalsState: some View {
        VStack(spacing: 20) {
            Image(systemName: "target")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            
            Text("Brak celów")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Dodaj swój pierwszy cel tradingowy")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }
    
    private var goalsSection: some View {
        VStack(spacing: 16) {
            ForEach(viewModel.goals) { goal in
                GoalCard(goal: goal, viewModel: viewModel)
            }
        }
    }
    
    private var habitsPreview: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Dzisiejsze nawyki")
                    .font(.headline)
                Spacer()
                Button("Zobacz wszystkie") {
                    showingHabits = true
                }
                .font(.subheadline)
                .foregroundStyle(Color.accentColor)
            }
            
            if viewModel.habits.isEmpty {
                Text("Brak nawykó do śledzenia")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding()
            } else {
                ForEach(viewModel.habits.prefix(3)) { habit in
                    HabitRow(habit: habit, viewModel: viewModel)
                }
            }
        }
        .padding()
        .background(CardBackground())
    }
}

// MARK: - Goal Card

struct GoalCard: View {
    
    let goal: Goal
    @ObservedObject var viewModel: GoalsViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(goal.title)
                        .font(.headline)
                        .fontWeight(.bold)
                    
                    Text(goal.category.rawValue)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(Color.accentColor.opacity(0.2)))
                        .foregroundStyle(Color.accentColor)
                }
                
                Spacer()
                
                if goal.isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title)
                        .foregroundStyle(.green)
                }
            }
            
            // Progress
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("\(goal.currentAmount.formatted()) / \(goal.targetAmount.formatted())")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    Spacer()
                    Text("\(Int(goal.progress * 100))%")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color(.systemGray5))
                            .frame(height: 12)
                        
                        RoundedRectangle(cornerRadius: 8)
                            .fill(
                                LinearGradient(
                                    colors: [Color.accentColor, Color.accentColor.opacity(0.7)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geometry.size.width * goal.progress, height: 12)
                            .animation(.spring(response: 0.6, dampingFraction: 0.8), value: goal.progress)
                    }
                }
                .frame(height: 12)
            }
            
            // Deadline
            HStack {
                Image(systemName: "calendar")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("Termin: \(goal.deadline.formatted(date: .abbreviated, time: .omitted))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                Spacer()
                
                let daysLeft = Calendar.current.dateComponents([.day], from: Date(), to: goal.deadline).day ?? 0
                Text("\(daysLeft) dni")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(daysLeft < 7 ? .red : .secondary)
            }
        }
        .padding()
        .background(CardBackground())
        .contextMenu {
            Button(role: .destructive) {
                viewModel.deleteGoal(goal)
            } label: {
                Label("Usuń", systemImage: "trash")
            }
        }
    }
}

// MARK: - Habit Row

struct HabitRow: View {
    
    let habit: HabitTracker
    @ObservedObject var viewModel: GoalsViewModel
    
    var body: some View {
        HStack {
            Button(action: {
                viewModel.toggleHabit(habit)
            }) {
                Image(systemName: habit.completed ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(habit.completed ? .green : .secondary)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(habit.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                if habit.targetValue > 0 {
                    Text("\(Int(habit.currentValue)) / \(Int(habit.targetValue))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Add Goal Sheet

struct AddGoalSheet: View {
    
    @ObservedObject var viewModel: GoalsViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var title = ""
    @State private var targetAmount = ""
    @State private var deadline = Date().addingTimeInterval(30 * 24 * 60 * 60)
    @State private var selectedCategory: GoalCategory = .profit
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Szczegóły") {
                    TextField("Nazwa celu", text: $title)
                    
                    Picker("Kategoria", selection: $selectedCategory) {
                        ForEach(GoalCategory.allCases, id: \.self) { category in
                            Text(category.rawValue).tag(category)
                        }
                    }
                    
                    TextField("Wartość docelowa", text: $targetAmount)
                        .keyboardType(.decimalPad)
                    
                    DatePicker("Termin", selection: $deadline, displayedComponents: .date)
                }
            }
            .navigationTitle("Nowy cel")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Anuluj") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Zapisz") {
                        saveGoal()
                    }
                    .disabled(title.isEmpty || targetAmount.isEmpty)
                }
            }
        }
    }
    
    private func saveGoal() {
        guard let target = Double(targetAmount.replacingOccurrences(of: ",", with: ".")) else { return }
        
        let goal = Goal(
            title: title,
            targetAmount: target,
            currentAmount: 0,
            deadline: deadline,
            category: selectedCategory
        )
        
        viewModel.addGoal(goal)
        dismiss()
    }
}

#Preview {
    GoalsView()
}
