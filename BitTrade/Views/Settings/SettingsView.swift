//
//  SettingsView.swift
//  BitTrade
//

import SwiftUI

struct SettingsView: View {
    
    @StateObject private var viewModel = SettingsViewModel()
    @State private var showingExportSheet = false
    @State private var showingImportPicker = false
    @State private var exportData: Data?
    
    var body: some View {
        NavigationStack {
            Form {
                
                // Account Section
                Section("Konto") {
                    HStack {
                        Text("Saldo początkowe")
                        Spacer()
                        TextField("10000", value: $viewModel.settings.initialBalance, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    HStack {
                        Text("Domyślne ryzyko")
                        Spacer()
                        TextField("1.0", value: $viewModel.settings.defaultRisk, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                        Text("%")
                            .foregroundStyle(.secondary)
                    }
                    
                    Picker("Waluta", selection: $viewModel.settings.currency) {
                        Text("USD").tag("USD")
                        Text("EUR").tag("EUR")
                        Text("PLN").tag("PLN")
                    }
                }
                
                // Appearance Section
                Section("Wygląd") {
                    Picker("Motyw", selection: $viewModel.settings.theme) {
                        ForEach(AppTheme.allCases, id: \.self) { theme in
                            Text(theme.rawValue).tag(theme)
                        }
                    }
                }
                
                // Security Section
                Section("Bezpieczeństwo") {
                    Toggle("Face ID / Touch ID", isOn: $viewModel.settings.useFaceID)
                }
                
                // Notifications Section
                Section("Powiadomienia") {
                    Toggle("Powiadomienia", isOn: $viewModel.settings.notificationsEnabled)
                }
                
                // Data Section
                Section("Dane") {
                    Button(action: {
                        exportData = viewModel.exportData()
                        showingExportSheet = true
                    }) {
                        Label("Eksportuj dane", systemImage: "square.and.arrow.up")
                    }
                    
                    Button(action: {
                        showingImportPicker = true
                    }) {
                        Label("Importuj dane", systemImage: "square.and.arrow.down")
                    }
                    
                    Button(role: .destructive, action: {
                        // Reset data
                    }) {
                        Label("Resetuj wszystkie dane", systemImage: "trash")
                    }
                }
                
                // About Section
                Section("Informacje") {
                    HStack {
                        Text("Wersja")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }
                    
                    Link(destination: URL(string: "https://apple.com")!) {
                        HStack {
                            Text("Polityka prywatności")
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Ustawienia")
            .navigationBarTitleDisplayMode(.large)
            .onChange(of: viewModel.settings) { _, _ in
                viewModel.save()
            }
            .sheet(isPresented: $showingExportSheet) {
                if let data = exportData {
                    ShareSheet(items: [data])
                }
            }
        }
    }
}

// MARK: - Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    SettingsView()
}
