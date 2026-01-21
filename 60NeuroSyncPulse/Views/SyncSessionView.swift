//
//  SyncSessionView.swift
//  60NeuroSyncPulse
//
//  Created by Роман Главацкий on 21.01.2026.
//

import SwiftUI

struct SyncSessionView: View {
    let state: PhysioState
    @StateObject private var engine: SyncEngine
    @Environment(\.dismiss) var dismiss
    @State private var showAnalysis = false
    @State private var completedSession: Session?
    
    init(state: PhysioState) {
        self.state = state
        let settings = SettingsStore.shared.settings
        let duration = settings.defaultSessionDuration
        _engine = StateObject(wrappedValue: SyncEngine(pattern: state.breathingPattern))
        // Duration will be set when starting session
    }
    
    var body: some View {
        ZStack {
            Color.nspDeepSpace
                .ignoresSafeArea()
            
            TimelineView(.periodic(from: .now, by: 0.1)) { timeline in
                GeometryReader { geometry in
                    VStack(spacing: 0) {
                        // Top bar
                        HStack {
                            Button(action: {
                                if engine.isRunning {
                                    engine.stopSession()
                                }
                                dismiss()
                            }) {
                                Image(systemName: "xmark")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.white)
                                    .padding(12)
                                    .background(Color.nspBaseWave.opacity(0.5))
                                    .clipShape(Circle())
                            }
                            
                            Spacer()
                            
                            Text("Sync: \(Int(engine.syncScore))%")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.nspTargetPulse)
                            
                            Spacer()
                            
                            Text(timeString(from: engine.currentTime))
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        
                        // Wave visualization area
                        ZStack {
                            WaveView(engine: engine)
                                .frame(height: geometry.size.height * 0.6)
                            
                            // Central sync indicator with gradient
                            GradientSyncIndicator(syncScore: engine.syncScore)
                            
                            // Breathing phase indicator
                            VStack {
                                Spacer()
                                
                                Text(phaseText)
                                    .font(.system(size: 32, weight: .bold))
                                    .foregroundColor(.nspTargetPulse)
                                    .opacity(0.8)
                                    .padding(.bottom, 60)
                            }
                        }
                        .frame(height: geometry.size.height * 0.6)
                        
                        // Control buttons
                        VStack(spacing: 20) {
                            if !engine.isRunning {
                                Button(action: {
                                    let duration = SettingsStore.shared.settings.defaultSessionDuration
                                    engine.startSession(duration: duration)
                                }) {
                                    Text("Start")
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 56)
                                        .background(Color.nspTargetPulse)
                                        .cornerRadius(12)
                                }
                                .padding(.horizontal, 40)
                            } else {
                                // Split screen tap areas
                                HStack(spacing: 0) {
                                    // Left half - Inhale
                                    Color.clear
                                        .contentShape(Rectangle())
                                        .gesture(
                                            TapGesture()
                                                .onEnded { _ in
                                                    engine.registerInhale()
                                                }
                                        )
                                        .overlay(
                                            VStack {
                                                Text("INHALE")
                                                    .font(.system(size: 24, weight: .bold))
                                                    .foregroundColor(.nspTargetPulse.opacity(0.3))
                                            }
                                        )
                                    
                                    // Right half - Exhale
                                    Color.clear
                                        .contentShape(Rectangle())
                                        .gesture(
                                            TapGesture()
                                                .onEnded { _ in
                                                    engine.registerExhale()
                                                }
                                        )
                                        .overlay(
                                            VStack {
                                                Text("EXHALE")
                                                    .font(.system(size: 24, weight: .bold))
                                                    .foregroundColor(.nspBaseWave.opacity(0.3))
                                            }
                                        )
                                }
                                .frame(height: geometry.size.height * 0.2)
                                .padding(.horizontal, 0)
                                
                                Button(action: {
                                    finishSession()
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
                            }
                        }
                        .padding(.top, 20)
                        .padding(.bottom, 40)
                    }
                    .onChange(of: timeline.date) { newDate in
                        engine.update(currentDate: newDate)
                    }
                }
            }
        }
        .onDisappear {
            if engine.isRunning {
                engine.stopSession()
            }
        }
        .fullScreenCover(isPresented: $showAnalysis) {
            if let session = completedSession {
                SessionAnalysisView(session: session)
            }
        }
    }
    
    private var phaseText: String {
        switch engine.currentPhase {
        case .inhale:
            return "INHALE"
        case .exhale:
            return "EXHALE"
        case .hold:
            return "HOLD"
        }
    }
    
    private func timeString(from time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    private func finishSession() {
        engine.stopSession()
        
        // Calculate session stats
        let (targetWave, userWave, duration) = engine.getSessionData()
        
        // Calculate stability (variance of sync scores)
        let scores = zip(targetWave, userWave).map { target, user -> Double in
            let diff = abs(target.value - user.value)
            return max(0, 1.0 - (diff / 2.0)) * 100.0
        }
        
        let averageSync = scores.isEmpty ? 0 : scores.reduce(0, +) / Double(scores.count)
        let timeInZone = Double(scores.filter { $0 > 80 }.count) / Double(max(1, scores.count)) * 100.0
        
        let mean = averageSync
        let variance = scores.map { pow($0 - mean, 2) }.reduce(0, +) / Double(max(1, scores.count))
        let stability = max(0, min(100, 100 - sqrt(variance) * 2))
        
        // Convert to Session format
        let targetPoints = targetWave.map { Session.WavePoint(time: $0.time, value: $0.value) }
        let userPoints = userWave.map { Session.WavePoint(time: $0.time, value: $0.value) }
        
        let session = Session(
            id: UUID(),
            date: Date(),
            state: state,
            duration: duration,
            syncScore: averageSync,
            stability: stability,
            timeInZone: timeInZone,
            targetWavePoints: targetPoints,
            userWavePoints: userPoints
        )
        
        completedSession = session
        
        // Save session (iOS 16.6-compatible storage)
        SessionStore.shared.saveSession(session)
        
        // Update stats and achievements
        SettingsStore.shared.updateStats(with: session)
        
        showAnalysis = true
    }
}

struct WaveView: View {
    @ObservedObject var engine: SyncEngine
    
    var body: some View {
        Canvas { context, size in
            let midY = size.height / 2
            let viewportWidth: TimeInterval = 10.0 // Show last 10 seconds
            let timeStart = max(0, engine.currentTime - viewportWidth)
            let timeEnd = engine.currentTime
            
            // Draw center line
            context.stroke(
                Path { path in
                    path.move(to: CGPoint(x: 0, y: midY))
                    path.addLine(to: CGPoint(x: size.width, y: midY))
                },
                with: .color(.nspBaseWave.opacity(0.2)),
                lineWidth: 1
            )
            
            // Draw target wave
            if !engine.targetWaveHistory.isEmpty {
                var path = Path()
                var started = false
                
                for point in engine.targetWaveHistory {
                    if point.time >= timeStart && point.time <= timeEnd {
                        let x = CGFloat((point.time - timeStart) / viewportWidth) * size.width
                        let y = midY - CGFloat(point.value) * (size.height / 2) * 0.7
                        
                        if !started {
                            path.move(to: CGPoint(x: x, y: y))
                            started = true
                        } else {
                            path.addCurve(
                                to: CGPoint(x: x, y: y),
                                control1: CGPoint(x: path.currentPoint?.x ?? x, y: path.currentPoint?.y ?? y),
                                control2: CGPoint(x: x, y: y)
                            )
                        }
                    }
                }
                
                context.stroke(path, with: .color(.nspTargetPulse), style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
            }
            
            // Draw user wave
            if !engine.userWaveHistory.isEmpty {
                var path = Path()
                var started = false
                
                for point in engine.userWaveHistory {
                    if point.time >= timeStart && point.time <= timeEnd {
                        let x = CGFloat((point.time - timeStart) / viewportWidth) * size.width
                        let y = midY - CGFloat(point.value) * (size.height / 2) * 0.7
                        
                        if !started {
                            path.move(to: CGPoint(x: x, y: y))
                            started = true
                        } else {
                            path.addCurve(
                                to: CGPoint(x: x, y: y),
                                control1: CGPoint(x: path.currentPoint?.x ?? x, y: path.currentPoint?.y ?? y),
                                control2: CGPoint(x: x, y: y)
                            )
                        }
                    }
                }
                
                context.stroke(path, with: .color(.nspBaseWave), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
            }
        }
    }
}

struct GradientSyncIndicator: View {
    let syncScore: Double
    
    var body: some View {
        ZStack {
            // Background circle
            Circle()
                .stroke(Color.nspBaseWave.opacity(0.3), lineWidth: 4)
                .frame(width: 140, height: 140)
            
            // Gradient progress ring
            Circle()
                .trim(from: 0, to: syncScore / 100)
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: [
                            Color.nspBaseWave,
                            Color.nspTargetPulse.opacity(0.5),
                            Color.nspTargetPulse
                        ]),
                        center: .center,
                        startAngle: .degrees(-90),
                        endAngle: .degrees(270)
                    ),
                    style: StrokeStyle(lineWidth: 6, lineCap: .round)
                )
                .frame(width: 140, height: 140)
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.3), value: syncScore)
            
            // Pulsing effect when score is high
            if syncScore > 75 {
                Circle()
                    .fill(Color.nspTargetPulse.opacity(0.2))
                    .frame(width: 140, height: 140)
                    .scaleEffect(1.0 + sin(Date().timeIntervalSince1970 * 2) * 0.1)
                    .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true), value: syncScore > 75)
            }
            
            // Score text
            VStack(spacing: 4) {
                Text("\(Int(syncScore))%")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(syncScore > 75 ? .nspTargetPulse : .nspTextSecondary)
                
                Text("sync")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.nspTextSecondary)
            }
        }
    }
}

#Preview {
    SyncSessionView(state: .focus)
}
