//
//  StateSelectView.swift
//  60NeuroSyncPulse
//
//  Created by Роман Главацкий on 21.01.2026.
//

import SwiftUI

struct StateSelectView: View {
    @StateObject private var viewModel = StateSelectViewModel()
    @StateObject private var settingsStore = SettingsStore.shared
    @State private var selectedState: PhysioState?
    @State private var navigateToSession = false
    @State private var lastUsedState: PhysioState?
    
    var body: some View {
        ZStack {
            Color.nspDeepSpace
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    Text("Select Your Goal")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.top, 20)
                    
                    Text("Synchronize waves. Control your state.")
                        .font(.system(size: 16, weight: .regular))
                        .foregroundColor(.nspTextSecondary)
                    
                    // Quick Start Section
                    if let lastState = getLastUsedState() {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Quick Start")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 20)
                            
                            QuickStartCard(state: lastState) {
                                navigateToSessionWithState(lastState)
                            }
                            .padding(.horizontal, 20)
                        }
                    }
                    
                    // Regular States
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
                        ForEach(PhysioState.allCases) { state in
                            StateCard(
                                state: state,
                                isSelected: selectedState == state
                            ) {
                                selectedState = state
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    // Custom Patterns
                    if !settingsStore.settings.customPatterns.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Custom Patterns")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 20)
                            
                            ForEach(settingsStore.settings.customPatterns) { pattern in
                                CustomPatternQuickCard(pattern: pattern) {
                                    navigateToCustomPattern(pattern)
                                }
                                .padding(.horizontal, 20)
                            }
                        }
                    }
                    
                    // Start Button
                    Button(action: {
                        if let state = selectedState {
                            navigateToSessionWithState(state)
                        }
                    }) {
                        Text("Start Session")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(selectedState != nil ? Color.nspTargetPulse : Color.nspBaseWave)
                            .cornerRadius(12)
                    }
                    .disabled(selectedState == nil)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
        }
        .fullScreenCover(isPresented: $navigateToSession) {
            if let state = selectedState ?? lastUsedState {
                SyncSessionView(state: state)
            }
        }
    }
    
    private func getLastUsedState() -> PhysioState? {
        let sessions = SessionStore.shared.fetchSessions()
        return sessions.first?.state
    }
    
    private func navigateToSessionWithState(_ state: PhysioState) {
        selectedState = state
        navigateToSession = true
    }
    
    private func navigateToCustomPattern(_ pattern: CustomBreathingPattern) {
        // Create a temporary state-like object or navigate differently
        // For now, we'll use Focus as default and custom pattern will be handled in SyncSessionView
        navigateToSessionWithState(.focus)
    }
}

struct QuickStartCard: View {
    let state: PhysioState
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: state.icon)
                    .font(.system(size: 32))
                    .foregroundColor(.nspTargetPulse)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Continue with \(state.displayName)")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text("Quick start your last used mode")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.nspTextSecondary)
                }
                
                Spacer()
                
                Image(systemName: "bolt.fill")
                    .foregroundColor(.nspTargetPulse)
            }
            .padding()
            .background(Color.nspTargetPulse.opacity(0.1))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.nspTargetPulse, lineWidth: 2)
            )
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct CustomPatternQuickCard: View {
    let pattern: CustomBreathingPattern
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: "waveform.path")
                    .font(.system(size: 24))
                    .foregroundColor(.nspTargetPulse)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(pattern.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text("\(String(format: "%.0f", pattern.inhaleDuration))s / \(String(format: "%.0f", pattern.exhaleDuration))s")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(.nspTextSecondary)
                }
                
                Spacer()
            }
            .padding()
            .background(Color.nspBaseWave.opacity(0.3))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct StateCard: View {
    let state: PhysioState
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 16) {
                Image(systemName: state.icon)
                    .font(.system(size: 40))
                    .foregroundColor(isSelected ? .nspTargetPulse : .nspBaseWave)
                
                Text(state.displayName)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                
                Text(state.description)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.nspTextSecondary)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
            .background(Color.nspBaseWave.opacity(0.3))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color.nspTargetPulse : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    StateSelectView()
}
