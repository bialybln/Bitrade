//
//  HabitTrackerView.swift
//  BitTrade
//

import SwiftUI

struct HabitTrackerView: View {
    
    @ObservedObject var viewModel: GoalsViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(viewModel.habits) { habit in
                    HabitRow(habit: habit, viewModel: viewModel)
                }
            }
            .navigationTitle("Nawyki")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Zamknij") {
                        dismiss()
                    }
                }
            }
        }
    }
}
