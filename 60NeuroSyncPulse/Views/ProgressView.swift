//
//  ProgressView.swift
//  60NeuroSyncPulse
//
//  Created by Роман Главацкий on 21.01.2026.
//

import SwiftUI

struct ProgressView: View {
    @State private var sessions: [Session] = []
    @State private var showCalibration = false
    @State private var showExportSheet = false
    
    var body: some View {
        ZStack {
            Color.nspDeepSpace
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 30) {
                    // Header
                    HStack {
                        Text("Progress")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                        
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    
                    // Progress chart
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Average Sync Score")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                        
                        ProgressChart(sessions: sessions)
                            .frame(height: 250)
                            .background(Color.nspBaseWave.opacity(0.2))
                            .cornerRadius(16)
                    }
                    .padding(.horizontal, 20)
                    
                    // Calibration section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Calibration")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                        
                        Text("Determine your natural breathing rhythm at rest. This baseline will be used to personalize your goals.")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(.nspTextSecondary)
                            .lineSpacing(4)
                        
                        Button(action: {
                            showCalibration = true
                        }) {
                            Text("Start Calibration")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(Color.nspTargetPulse)
                                .cornerRadius(12)
                        }
                    }
                    .padding(20)
                    .background(Color.nspBaseWave.opacity(0.2))
                    .cornerRadius(16)
                    .padding(.horizontal, 20)
                    
                    // Recent sessions
                    if !sessions.isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Text("Recent Sessions")
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundColor(.white)
                                
                                Spacer()
                                
                                Button(action: {
                                    showExportSheet = true
                                }) {
                                    Text("Export")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(.nspTargetPulse)
                                }
                            }
                            
                            ForEach(sessions.prefix(5)) { session in
                                RecentSessionRow(session: session)
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    Spacer()
                        .frame(height: 40)
                }
            }
        }
        .fullScreenCover(isPresented: $showCalibration) {
            CalibrationView()
        }
        .sheet(isPresented: $showExportSheet) {
            ExportView(sessions: sessions)
        }
        .onAppear {
            sessions = SessionStore.shared.fetchSessions()
        }
    }
}

struct ProgressChart: View {
    let sessions: [Session]
    
    var body: some View {
        Canvas { context, size in
            guard !sessions.isEmpty else {
                // Draw empty state
                let emptyText = Text("No data yet")
                    .foregroundColor(.nspTextSecondary)
                    .font(.system(size: 16))
                context.draw(emptyText, at: CGPoint(x: size.width / 2, y: size.height / 2))
                return
            }
            
            // Sort sessions by date
            let sortedSessions = sessions.sorted { $0.date < $1.date }
            
            // Calculate min and max for scaling
            let scores = sortedSessions.map { $0.syncScore }
            let minScore = (scores.min() ?? 0) * 0.9
            let maxScore = min(100, (scores.max() ?? 100) * 1.1)
            let range = maxScore - minScore
            
            // Draw grid lines
            for i in 0...4 {
                let y = size.height / 4 * CGFloat(i)
                context.stroke(
                    Path { path in
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: size.width, y: y))
                    },
                    with: .color(.nspBaseWave.opacity(0.1)),
                    lineWidth: 1
                )
                
                let value = maxScore - (range / 4) * Double(i)
                let labelText = Text("\(Int(value))%")
                    .foregroundColor(.nspTextSecondary)
                    .font(.system(size: 10))
                context.draw(labelText, at: CGPoint(x: 5, y: y))
            }
            
            // Draw line
            if sortedSessions.count > 1 {
                var path = Path()
                let stepX = size.width / CGFloat(sortedSessions.count - 1)
                
                for (index, session) in sortedSessions.enumerated() {
                    let x = CGFloat(index) * stepX
                    let normalizedScore = (session.syncScore - minScore) / range
                    let y = size.height - (CGFloat(normalizedScore) * size.height)
                    
                    if index == 0 {
                        path.move(to: CGPoint(x: x, y: y))
                    } else {
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                }
                
                context.stroke(path, with: .color(.nspTargetPulse), lineWidth: 3)
            }
            
            // Draw points
            let stepX = sortedSessions.count > 1 ? size.width / CGFloat(sortedSessions.count - 1) : size.width / 2
            for (index, session) in sortedSessions.enumerated() {
                let x = CGFloat(index) * stepX
                let normalizedScore = (session.syncScore - minScore) / range
                let y = size.height - (CGFloat(normalizedScore) * size.height)
                
                context.fill(
                    Path(ellipseIn: CGRect(x: x - 4, y: y - 4, width: 8, height: 8)),
                    with: .color(.nspTargetPulse)
                )
            }
        }
    }
}

struct RecentSessionRow: View {
    let session: Session
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(session.state.displayName)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Text(session.date, style: .date)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.nspTextSecondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(Int(session.syncScore))%")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.nspTargetPulse)
                
                Text(timeString(from: session.duration))
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.nspTextSecondary)
            }
        }
        .padding(16)
        .background(Color.nspBaseWave.opacity(0.2))
        .cornerRadius(12)
    }
    
    private func timeString(from time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

struct CalibrationView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var engine = SyncEngine(pattern: PhysioState.balance.breathingPattern)
    @StateObject private var settingsStore = SettingsStore.shared
    @State private var isCalibrating = false
    
    var body: some View {
        ZStack {
            Color.nspDeepSpace
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Text("Calibration")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 40)
                
                Text("Breathe naturally for 1 minute. We'll measure your baseline rhythm.")
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(.nspTextSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                
                Spacer()
                
                TimelineView(.periodic(from: .now, by: 0.1)) { timeline in
                    if isCalibrating {
                        Text(timeString(from: engine.currentTime))
                            .font(.system(size: 48, weight: .bold))
                            .foregroundColor(.nspTargetPulse)
                        
                        Text("Breathe naturally")
                            .font(.system(size: 18, weight: .regular))
                            .foregroundColor(.nspTextSecondary)
                            .onChange(of: timeline.date) { newDate in
                                engine.update(currentDate: newDate)
                                if engine.currentTime >= 60 {
                                    engine.stopSession()
                                    // Save baseline
                                    let (_, _, _) = engine.getSessionData()
                                    // Calculate average breathing cycle duration
                                    let baseline = PhysioState.balance.breathingPattern.totalCycleDuration
                                    settingsStore.settings.personalBaseline = baseline
                                    settingsStore.saveSettings()
                                    dismiss()
                                }
                            }
                    } else {
                        Button(action: {
                            isCalibrating = true
                            engine.startSession(duration: 60.0)
                        }) {
                            Text("Start")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 200, height: 56)
                                .background(Color.nspTargetPulse)
                                .cornerRadius(12)
                        }
                    }
                }
                
                Spacer()
                
                if isCalibrating {
                    Button(action: {
                        engine.stopSession()
                        // Save baseline on manual finish too
                        let baseline = PhysioState.balance.breathingPattern.totalCycleDuration
                        settingsStore.settings.personalBaseline = baseline
                        settingsStore.saveSettings()
                        dismiss()
                    }) {
                        Text("Finish")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.nspBaseWave)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal, 40)
                    .padding(.bottom, 40)
                }
            }
        }
    }
    
    private func timeString(from time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

#Preview {
    ProgressView()
}
