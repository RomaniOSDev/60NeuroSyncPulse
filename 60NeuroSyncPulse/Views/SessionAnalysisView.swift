//
//  SessionAnalysisView.swift
//  60NeuroSyncPulse
//
//  Created by Роман Главацкий on 21.01.2026.
//

import SwiftUI

struct SessionAnalysisView: View {
    let session: Session
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Color.nspDeepSpace
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 30) {
                    // Header
                    HStack {
                        Button(action: {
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
                        
                        Text("Session Analysis")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Color.clear
                            .frame(width: 44, height: 44)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    
                    // Wave comparison graph
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Wave Comparison")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                        
                        WaveComparisonGraph(
                            targetWave: session.targetWavePoints.map { CGPoint(x: $0.time, y: $0.value) },
                            userWave: session.userWavePoints.map { CGPoint(x: $0.time, y: $0.value) },
                            duration: session.duration
                        )
                        .frame(height: 300)
                        .background(Color.nspBaseWave.opacity(0.2))
                        .cornerRadius(16)
                    }
                    .padding(.horizontal, 20)
                    
                    // Metrics
                    VStack(spacing: 16) {
                        MetricCard(
                            title: "Average Sync Score",
                            value: "\(Int(session.syncScore))%",
                            color: .nspTargetPulse
                        )
                        
                        MetricCard(
                            title: "Breathing Stability",
                            value: "\(Int(session.stability))%",
                            color: .nspBaseWave
                        )
                        
                        MetricCard(
                            title: "Time in Zone",
                            value: "\(Int(session.timeInZone))%",
                            color: .nspTargetPulse
                        )
                    }
                    .padding(.horizontal, 20)
                    
                    // Recommendation
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Recommendation")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                        
                        Text(generateRecommendation())
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(.nspTextSecondary)
                            .lineSpacing(4)
                            .padding(20)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.nspBaseWave.opacity(0.2))
                            .cornerRadius(16)
                    }
                    .padding(.horizontal, 20)
                    
                    // Action buttons
                    VStack(spacing: 12) {
                        Button(action: {
                            dismiss()
                        }) {
                            Text("Back to Home")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(Color.nspTargetPulse)
                                .cornerRadius(12)
                        }
                        
                        Button(action: {
                            dismiss()
                            // Navigate to progress view
                        }) {
                            Text("View Progress")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.nspTargetPulse)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(Color.nspBaseWave.opacity(0.3))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.nspTargetPulse, lineWidth: 2)
                                )
                                .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
        }
    }
    
    private func generateRecommendation() -> String {
        if session.syncScore > 80 {
            return "Excellent synchronization! Your breathing rhythm matches the target perfectly. Keep maintaining this consistency."
        } else if session.syncScore > 60 {
            return "Good synchronization. Try to slow down your transitions between inhale and exhale for better alignment with the target pattern."
        } else if session.stability < 50 {
            return "Your breathing often deviates from the target. For \(session.state.displayName.lowercased()), focus on maintaining a steady rhythm and avoid rushing between phases."
        } else {
            return "Your exhale often deviates from the target. For \(session.state.displayName.lowercased()), try to extend your exhale by 20% to better match the ideal pattern."
        }
    }
}

struct MetricCard: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(.nspTextSecondary)
                
                Text(value)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(color)
            }
            
            Spacer()
        }
        .padding(20)
        .background(Color.nspBaseWave.opacity(0.2))
        .cornerRadius(16)
    }
}

struct WaveComparisonGraph: View {
    let targetWave: [CGPoint]
    let userWave: [CGPoint]
    let duration: TimeInterval
    
    var body: some View {
        Canvas { context, size in
            // Draw grid
            let midY = size.height / 2
            context.stroke(
                Path { path in
                    path.move(to: CGPoint(x: 0, y: midY))
                    path.addLine(to: CGPoint(x: size.width, y: midY))
                },
                with: .color(.nspBaseWave.opacity(0.2)),
                lineWidth: 1
            )
            
            // Draw target wave
            if !targetWave.isEmpty {
                var path = Path()
                var started = false
                
                for point in targetWave {
                    let x = CGFloat(point.x / duration) * size.width
                    let y = midY - CGFloat(point.y) * (size.height / 2) * 0.8
                    
                    if !started {
                        path.move(to: CGPoint(x: x, y: y))
                        started = true
                    } else {
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                }
                
                context.stroke(path, with: .color(.nspTargetPulse), lineWidth: 2)
            }
            
            // Draw user wave
            if !userWave.isEmpty {
                var path = Path()
                var started = false
                
                for point in userWave {
                    let x = CGFloat(point.x / duration) * size.width
                    let y = midY - CGFloat(point.y) * (size.height / 2) * 0.8
                    
                    if !started {
                        path.move(to: CGPoint(x: x, y: y))
                        started = true
                    } else {
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                }
                
                context.stroke(path, with: .color(.nspBaseWave), lineWidth: 2)
            }
            
            // Legend
            let legendY: CGFloat = 20
            context.fill(
                Path(ellipseIn: CGRect(x: 10, y: legendY, width: 12, height: 12)),
                with: .color(.nspTargetPulse)
            )
            context.fill(
                Path(ellipseIn: CGRect(x: 10, y: legendY + 20, width: 12, height: 12)),
                with: .color(.nspBaseWave)
            )
            
            let targetText = Text("Target").foregroundColor(.white)
            let userText = Text("Your Wave").foregroundColor(.white)
            context.draw(targetText, at: CGPoint(x: 30, y: legendY + 6))
            context.draw(userText, at: CGPoint(x: 30, y: legendY + 26))
        }
    }
}

#Preview {
    SessionAnalysisView(session: Session(
        id: UUID(),
        date: Date(),
        state: .focus,
        duration: 180,
        syncScore: 75,
        stability: 68,
        timeInZone: 72,
        targetWavePoints: [],
        userWavePoints: []
    ))
}
