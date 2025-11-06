//
//  GoalsViewModel.swift
//  BitTrade
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class GoalsViewModel: ObservableObject {
    @Published var goals: [Goal] = []
    @Published var habits: [HabitTracker] = []
    
    init() {
        loadGoals()
        loadHabits()
    }
    
    func loadGoals() {
        goals = DataManager.shared.goals
    }
    
    func loadHabits() {
        habits = DataManager.shared.habits
    }
    
    func addGoal(_ goal: Goal) {
        DataManager.shared.saveGoal(goal)
        loadGoals()
    }
    
    func deleteGoal(_ goal: Goal) {
        DataManager.shared.deleteGoal(goal)
        loadGoals()
    }
    
    func toggleHabit(_ habit: HabitTracker) {
        habit.completed.toggle()
        DataManager.shared.saveHabit(habit)
        loadHabits()
    }
}
