//
//  SettingsView.swift
//  60NeuroSyncPulse
//
//  Created by Роман Главацкий on 21.01.2026.
//

import SwiftUI
import StoreKit

struct SettingsView: View {
    @StateObject private var settingsStore = SettingsStore.shared
    @State private var showCustomPattern = false
    
    var body: some View {
        ZStack {
            Color.nspDeepSpace
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    HStack {
                        Text("Settings")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    
                    // Session Settings
                    SettingsSection(title: "Session") {
                        VStack(spacing: 16) {
                            SettingRow(
                                title: "Default Duration",
                                value: "\(Int(settingsStore.settings.defaultSessionDuration / 60)) min",
                                action: {
                                    showDurationPicker = true
                                }
                            )
                            
                            ToggleRow(
                                title: "Haptic Feedback",
                                isOn: $settingsStore.settings.enableHapticFeedback,
                                action: {
                                    settingsStore.saveSettings()
                                }
                            )
                            
                            ToggleRow(
                                title: "Sound Guides",
                                isOn: $settingsStore.settings.enableSoundGuides,
                                action: {
                                    settingsStore.saveSettings()
                                }
                            )
                            
                            ToggleRow(
                                title: "Show Wave Guide",
                                isOn: $settingsStore.settings.showWaveGuide,
                                action: {
                                    settingsStore.saveSettings()
                                }
                            )
                        }
                    }
                    
                    // Custom Patterns
                    SettingsSection(title: "Custom Patterns") {
                        VStack(spacing: 16) {
                            ForEach(settingsStore.settings.customPatterns) { pattern in
                                CustomPatternRow(pattern: pattern)
                            }
                            
                            Button(action: {
                                showCustomPattern = true
                            }) {
                                HStack {
                                    Image(systemName: "plus.circle.fill")
                                    Text("Add Custom Pattern")
                                }
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.nspTargetPulse)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.nspBaseWave.opacity(0.3))
                                .cornerRadius(12)
                            }
                        }
                    }
                    
                    // Personal Baseline
                    if let baseline = settingsStore.settings.personalBaseline {
                        SettingsSection(title: "Personal Baseline") {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Your calibrated breathing rhythm")
                                    .font(.system(size: 14, weight: .regular))
                                    .foregroundColor(.nspTextSecondary)
                                
                                Text("\(String(format: "%.1f", baseline)) seconds per cycle")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.nspTargetPulse)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .background(Color.nspBaseWave.opacity(0.2))
                            .cornerRadius(12)
                        }
                    }

                    // About & Legal
                    SettingsSection(title: "About") {
                        VStack(spacing: 12) {
                            SettingsButtonRow(
                                title: "Rate NeuroSync Pulse",
                                icon: "star.fill",
                                action: rateApp
                            )

                            SettingsButtonRow(
                                title: "Privacy Policy",
                                icon: "lock.fill",
                                action: openPrivacyPolicy
                            )

                            SettingsButtonRow(
                                title: "Terms of Use",
                                icon: "doc.text.fill",
                                action: openTerms
                            )
                        }
                    }
                }
                .padding(.bottom, 40)
            }
        }
        .sheet(isPresented: $showCustomPattern) {
            CustomPatternEditorView()
        }
        .sheet(isPresented: $showDurationPicker) {
            DurationPickerView()
        }
    }
    
    @State private var showDurationPicker = false
}

struct SettingsSection<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)
            
            content
        }
        .padding(20)
        .background(Color.nspBaseWave.opacity(0.2))
        .cornerRadius(16)
        .padding(.horizontal, 20)
    }
}

struct SettingRow: View {
    let title: String
    let value: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(.white)
                
                Spacer()
                
                Text(value)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.nspTextSecondary)
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.nspTextSecondary)
            }
            .padding()
            .background(Color.nspBaseWave.opacity(0.3))
            .cornerRadius(12)
        }
    }
}

struct SettingsButtonRow: View {
    let title: String
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.nspTargetPulse)

                Text(title)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(.white)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.nspTextSecondary)
            }
            .padding()
            .background(Color.nspBaseWave.opacity(0.3))
            .cornerRadius(12)
        }
    }
}

struct ToggleRow: View {
    let title: String
    @Binding var isOn: Bool
    let action: () -> Void
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(.white)
            
            Spacer()
            
            Toggle("", isOn: $isOn)
                .toggleStyle(SwitchToggleStyle(tint: .nspTargetPulse))
                .onChange(of: isOn) { _ in
                    action()
                }
        }
        .padding()
        .background(Color.nspBaseWave.opacity(0.3))
        .cornerRadius(12)
    }
}

struct CustomPatternRow: View {
    let pattern: CustomBreathingPattern
    @StateObject private var settingsStore = SettingsStore.shared
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(pattern.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                
                Text("\(String(format: "%.0f", pattern.inhaleDuration))s / \(String(format: "%.0f", pattern.exhaleDuration))s")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.nspTextSecondary)
            }
            
            Spacer()
            
            Button(action: {
                if let index = settingsStore.settings.customPatterns.firstIndex(where: { $0.id == pattern.id }) {
                    settingsStore.settings.customPatterns.remove(at: index)
                    settingsStore.saveSettings()
                }
            }) {
                Image(systemName: "trash")
                    .foregroundColor(.red)
            }
        }
        .padding()
        .background(Color.nspBaseWave.opacity(0.3))
        .cornerRadius(12)
    }
}

struct CustomPatternEditorView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var settingsStore = SettingsStore.shared
    @State private var name = ""
    @State private var inhale: Double = 4.0
    @State private var hold: Double = 0.0
    @State private var exhale: Double = 4.0
    @State private var description = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.nspDeepSpace
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        TextField("Pattern Name", text: $name)
                            .textFieldStyle(CustomTextFieldStyle())
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Inhale: \(String(format: "%.0f", inhale))s")
                                .foregroundColor(.white)
                            Slider(value: $inhale, in: 1...10, step: 0.5)
                                .tint(.nspTargetPulse)
                        }
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Hold: \(String(format: "%.0f", hold))s")
                                .foregroundColor(.white)
                            Slider(value: $hold, in: 0...10, step: 0.5)
                                .tint(.nspTargetPulse)
                        }
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Exhale: \(String(format: "%.0f", exhale))s")
                                .foregroundColor(.white)
                            Slider(value: $exhale, in: 1...10, step: 0.5)
                                .tint(.nspTargetPulse)
                        }
                        
                        TextField("Description", text: $description, axis: .vertical)
                            .textFieldStyle(CustomTextFieldStyle())
                            .lineLimit(3...6)
                        
                        Button(action: {
                            let pattern = CustomBreathingPattern(
                                name: name.isEmpty ? "Custom Pattern" : name,
                                inhaleDuration: inhale,
                                holdDuration: hold,
                                exhaleDuration: exhale,
                                description: description.isEmpty ? "Custom breathing pattern" : description
                            )
                            settingsStore.settings.customPatterns.append(pattern)
                            settingsStore.saveSettings()
                            dismiss()
                        }) {
                            Text("Save")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(name.isEmpty ? Color.nspBaseWave : Color.nspTargetPulse)
                                .cornerRadius(12)
                        }
                        .disabled(name.isEmpty)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("New Pattern")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.nspTargetPulse)
                }
            }
        }
    }
}

struct DurationPickerView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var settingsStore = SettingsStore.shared
    @State private var selectedMinutes: Int = 3
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.nspDeepSpace
                    .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    Text("Select Default Duration")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    
                    Picker("Minutes", selection: $selectedMinutes) {
                        ForEach([1, 2, 3, 5, 10], id: \.self) { minutes in
                            Text("\(minutes) min").tag(minutes)
                        }
                    }
                    .pickerStyle(.wheel)
                    .foregroundColor(.white)
                    
                    Button(action: {
                        settingsStore.settings.defaultSessionDuration = TimeInterval(selectedMinutes * 60)
                        settingsStore.saveSettings()
                        dismiss()
                    }) {
                        Text("Save")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.nspTargetPulse)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal, 20)
                }
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.nspTargetPulse)
                }
            }
        }
        .onAppear {
            selectedMinutes = Int(settingsStore.settings.defaultSessionDuration / 60)
        }
    }
}

struct CustomTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding()
            .background(Color.nspBaseWave.opacity(0.3))
            .cornerRadius(12)
            .foregroundColor(.white)
    }
}

#Preview {
    SettingsView()
}

// MARK: - Settings Actions

private func openPrivacyPolicy() {
    if let url = URL(string: "https://www.termsfeed.com/live/d9446d1e-7a04-4ed3-93da-4c37a283b5b9") {
        UIApplication.shared.open(url)
    }
}

private func openTerms() {
    if let url = URL(string: "https://www.termsfeed.com/live/30120749-6b97-4b30-aa8c-5ea1fc73c30a") {
        UIApplication.shared.open(url)
    }
}

private func rateApp() {
    if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
        SKStoreReviewController.requestReview(in: windowScene)
    }
}
