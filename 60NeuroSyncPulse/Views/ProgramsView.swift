//
//  ProgramsView.swift
//  60NeuroSyncPulse
//
//  Created by Роман Главацкий on 21.01.2026.
//

import SwiftUI

struct ProgramsView: View {
    @StateObject private var settingsStore = SettingsStore.shared
    @State private var selectedProgram: TrainingProgram?
    
    var body: some View {
        ZStack {
            Color.nspDeepSpace
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    HStack {
                        Text("Training Programs")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    
                    ForEach(settingsStore.trainingPrograms) { program in
                        ProgramCard(program: program) {
                            selectedProgram = program
                        }
                    }
                }
                .padding(.bottom, 40)
            }
        }
        .sheet(item: $selectedProgram) { program in
            ProgramDetailView(program: program)
        }
    }
}

struct ProgramCard: View {
    let program: TrainingProgram
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Image(systemName: program.icon)
                        .font(.system(size: 32))
                        .foregroundColor(.nspTargetPulse)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(program.name)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("\(program.duration) days • \(program.difficulty.rawValue)")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(.nspTextSecondary)
                    }
                    
                    Spacer()
                    
                    if program.progress.startedDate != nil {
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("\(Int(program.completionPercentage))%")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.nspTargetPulse)
                            
                            Text("Complete")
                                .font(.system(size: 12, weight: .regular))
                                .foregroundColor(.nspTextSecondary)
                        }
                    }
                }
                
                Text(program.description)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.nspTextSecondary)
                    .lineLimit(2)
                
                if program.progress.startedDate != nil {
                    SwiftUI.ProgressView(value: program.completionPercentage / 100.0)
                        .tint(.nspTargetPulse)
                        .background(Color.nspBaseWave.opacity(0.3))
                }
            }
            .padding(20)
            .background(Color.nspBaseWave.opacity(0.2))
            .cornerRadius(16)
        }
        .buttonStyle(PlainButtonStyle())
        .padding(.horizontal, 20)
    }
}

struct ProgramDetailView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var settingsStore = SettingsStore.shared
    let program: TrainingProgram
    @State private var currentProgram: TrainingProgram
    @State private var selectedSession: ProgramSession?
    
    init(program: TrainingProgram) {
        self.program = program
        _currentProgram = State(initialValue: program)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.nspDeepSpace
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Program Header
                        VStack(spacing: 16) {
                            Image(systemName: currentProgram.icon)
                                .font(.system(size: 60))
                                .foregroundColor(.nspTargetPulse)
                            
                            Text(currentProgram.name)
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text(currentProgram.description)
                                .font(.system(size: 16, weight: .regular))
                                .foregroundColor(.nspTextSecondary)
                                .multilineTextAlignment(.center)
                            
                            if currentProgram.progress.startedDate != nil {
                                SwiftUI.ProgressView(value: currentProgram.completionPercentage / 100.0)
                                    .tint(.nspTargetPulse)
                                    .background(Color.nspBaseWave.opacity(0.3))
                                    .frame(height: 8)
                                    .cornerRadius(4)
                                
                                Text("Day \(currentProgram.progress.completedDays) of \(currentProgram.duration)")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.nspTextSecondary)
                            }
                        }
                        .padding(20)
                        .background(Color.nspBaseWave.opacity(0.2))
                        .cornerRadius(16)
                        .padding(.horizontal, 20)
                        
                        // Sessions List
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Sessions")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 20)
                            
                            ForEach(currentProgram.sessions) { session in
                                SessionRow(
                                    session: session,
                                    isCompleted: currentProgram.progress.completedSessions.contains(session.id),
                                    bestScore: currentProgram.progress.bestScores[session.id]
                                ) {
                                    selectedSession = session
                                }
                            }
                        }
                        .padding(.bottom, 40)
                        
                        // Start/Continue Button
                        if currentProgram.progress.startedDate == nil {
                            Button(action: {
                                if let index = settingsStore.trainingPrograms.firstIndex(where: { $0.id == currentProgram.id }) {
                                    settingsStore.trainingPrograms[index].progress.startedDate = Date()
                                    currentProgram = settingsStore.trainingPrograms[index]
                                    settingsStore.savePrograms()
                                }
                                
                                // Start first session
                                if let firstSession = currentProgram.sessions.first {
                                    selectedSession = firstSession
                                }
                            }) {
                                Text("Start Program")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 56)
                                    .background(Color.nspTargetPulse)
                                    .cornerRadius(12)
                            }
                            .padding(.horizontal, 20)
                        } else if let nextSession = currentProgram.sessions.first(where: { !currentProgram.progress.completedSessions.contains($0.id) }) {
                            Button(action: {
                                selectedSession = nextSession
                            }) {
                                Text("Continue: Day \(nextSession.day)")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 56)
                                    .background(Color.nspTargetPulse)
                                    .cornerRadius(12)
                            }
                            .padding(.horizontal, 20)
                        }
                    }
                    .padding(.top, 20)
                }
            }
            .navigationTitle("Program")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.nspTargetPulse)
                }
            }
        }
        .fullScreenCover(item: $selectedSession) { session in
            SyncSessionView(state: session.state)
                .onDisappear {
                    // Update program progress after session
                    updateProgramProgress(sessionId: session.id)
                }
        }
    }
    
    private func updateProgramProgress(sessionId: UUID) {
        guard let index = settingsStore.trainingPrograms.firstIndex(where: { $0.id == program.id }) else { return }
        
        var progress = settingsStore.trainingPrograms[index].progress
        
        if !progress.completedSessions.contains(sessionId) {
            progress.completedSessions.append(sessionId)
            
            // Get latest session score
            let sessions = SessionStore.shared.fetchSessions()
            if let latestSession = sessions.first,
               latestSession.state == program.sessions.first(where: { $0.id == sessionId })?.state {
                progress.bestScores[sessionId] = latestSession.syncScore
            }
            
            // Update completed days
            let completedSessions = progress.completedSessions.count
            progress.completedDays = (completedSessions + program.sessions.count - 1) / program.sessions.count
        }
        
        settingsStore.trainingPrograms[index].progress = progress
        currentProgram = settingsStore.trainingPrograms[index]
        settingsStore.savePrograms()
    }
}

struct SessionRow: View {
    let session: ProgramSession
    let isCompleted: Bool
    let bestScore: Double?
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Day \(session.day)")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text(session.description)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.nspTextSecondary)
                    
                    Text("\(Int(session.duration / 60)) min • \(session.state.displayName)")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(.nspTextSecondary)
                }
                
                Spacer()
                
                if isCompleted {
                    if let score = bestScore {
                        Text("\(Int(score))%")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.nspTargetPulse)
                    }
                    
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.nspTargetPulse)
                }
            }
            .padding()
            .background(isCompleted ? Color.nspTargetPulse.opacity(0.1) : Color.nspBaseWave.opacity(0.2))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
        .padding(.horizontal, 20)
    }
}

#Preview {
    ProgramsView()
}
