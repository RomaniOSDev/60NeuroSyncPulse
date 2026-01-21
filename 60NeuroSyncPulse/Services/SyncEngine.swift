//
//  SyncEngine.swift
//  60NeuroSyncPulse
//
//  Created by Роман Главацкий on 21.01.2026.
//

import Foundation
import Combine
import SwiftUI

class SyncEngine: ObservableObject {
    @Published var currentTime: TimeInterval = 0
    @Published var targetValue: Double = 0.5
    @Published var userValue: Double = 0.5
    @Published var syncScore: Double = 0
    @Published var isRunning: Bool = false
    @Published var currentPhase: BreathingPhase = .inhale
    
    var breathingPattern: BreathingPattern
    private var sessionStartTime: Date?
    private var sessionDuration: TimeInterval = 180.0 // 3 minutes default
    
    // Wave history for smooth visualization
    private let maxHistoryPoints = 300 // Last 30 seconds at 0.1s intervals
    @Published var targetWaveHistory: [WavePoint] = []
    @Published var userWaveHistory: [WavePoint] = []
    @Published var xOffset: TimeInterval = 0 // For left-to-right scrolling
    
    // Sync calculation history (last 3 seconds)
    private var syncHistory: [(time: TimeInterval, score: Double)] = []
    private let syncWindowDuration: TimeInterval = 3.0
    
    enum BreathingPhase {
        case inhale
        case hold
        case exhale
    }
    
    struct WavePoint: Identifiable {
        let id = UUID()
        let time: TimeInterval
        let value: Double
    }
    
    init(pattern: BreathingPattern) {
        self.breathingPattern = pattern
    }
    
    func startSession(duration: TimeInterval = 180.0) {
        sessionDuration = duration
        sessionStartTime = Date()
        currentTime = 0
        isRunning = true
        targetWaveHistory = []
        userWaveHistory = []
        syncHistory = []
        xOffset = 0
        userValue = 0.5
    }
    
    func stopSession() {
        isRunning = false
        sessionStartTime = nil
    }
    
    func update(currentDate: Date) {
        guard isRunning, let startTime = sessionStartTime else { return }
        
        currentTime = currentDate.timeIntervalSince(startTime)
        
        // Stop if duration exceeded
        if currentTime >= sessionDuration {
            stopSession()
            return
        }
        
        // Update target wave value
        targetValue = getTargetValue(at: currentTime)
        
        // Update breathing phase
        updateBreathingPhase(at: currentTime)
        
        // Update wave history
        updateWaveHistory()
        
        // Calculate sync score
        calculateSyncScore()
        
        // Update xOffset for scrolling animation (10 seconds viewport)
        xOffset = max(0, currentTime - 10.0)
    }
    
    func registerInhale() {
        guard isRunning else { return }
        userValue = 1.0
        addUserWavePoint(value: 1.0)
        triggerHapticFeedback(style: .medium)
    }
    
    func registerExhale() {
        guard isRunning else { return }
        userValue = -1.0
        addUserWavePoint(value: -1.0)
        triggerHapticFeedback(style: .light)
    }
    
    private func getTargetValue(at time: TimeInterval) -> Double {
        let cycleTime = time.truncatingRemainder(dividingBy: breathingPattern.totalCycleDuration)
        let value: Double
        
        if cycleTime < breathingPattern.inhaleDuration {
            // Inhale phase - rising from 0.5 to 1.0
            let progress = cycleTime / breathingPattern.inhaleDuration
            value = 0.5 + sin(progress * .pi / 2) * 0.5 // 0.5 to 1.0
        } else if cycleTime < breathingPattern.inhaleDuration + breathingPattern.holdDuration {
            // Hold phase - plateau at 1.0
            value = 1.0
        } else {
            // Exhale phase - falling from 1.0 to -1.0
            let exhaleProgress = (cycleTime - breathingPattern.inhaleDuration - breathingPattern.holdDuration) / breathingPattern.exhaleDuration
            value = 1.0 - (sin(exhaleProgress * .pi / 2) * 2.0) // 1.0 to -1.0
        }
        
        return value
    }
    
    private func updateBreathingPhase(at time: TimeInterval) {
        let cycleTime = time.truncatingRemainder(dividingBy: breathingPattern.totalCycleDuration)
        
        if cycleTime < breathingPattern.inhaleDuration {
            currentPhase = .inhale
        } else if cycleTime < breathingPattern.inhaleDuration + breathingPattern.holdDuration {
            currentPhase = .hold
        } else {
            currentPhase = .exhale
        }
    }
    
    private func updateWaveHistory() {
        // Add target wave point
        targetWaveHistory.append(WavePoint(time: currentTime, value: targetValue))
        
        // Keep only last N points
        if targetWaveHistory.count > maxHistoryPoints {
            targetWaveHistory.removeFirst()
        }
        
        // Smooth user wave return to center if no interaction
        if Date().timeIntervalSince1970 - (userWaveHistory.last?.time ?? 0) > 0.5 {
            let smoothReturn = userValue * 0.95
            userValue = smoothReturn
            addUserWavePoint(value: smoothReturn)
        }
    }
    
    private func addUserWavePoint(value: Double) {
        userWaveHistory.append(WavePoint(time: currentTime, value: value))
        
        // Keep only last N points
        if userWaveHistory.count > maxHistoryPoints {
            userWaveHistory.removeFirst()
        }
    }
    
    private func calculateSyncScore() {
        // Calculate current sync: 1 - (|targetValue - userValue| / 2)
        // Values range from -1.0 to 1.0, so max difference is 2.0
        let difference = abs(targetValue - userValue)
        let currentSync = max(0, 1.0 - (difference / 2.0))
        let syncPercentage = currentSync * 100.0
        
        // Add to history
        syncHistory.append((time: currentTime, score: syncPercentage))
        
        // Remove old entries (older than 3 seconds)
        syncHistory.removeAll { currentTime - $0.time > syncWindowDuration }
        
        // Calculate average over last 3 seconds
        if syncHistory.isEmpty {
            syncScore = 0
        } else {
            let sum = syncHistory.reduce(0.0) { $0 + $1.score }
            syncScore = sum / Double(syncHistory.count)
        }
    }
    
    private func triggerHapticFeedback(style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }
    
    // For session export
    func getSessionData() -> (target: [WavePoint], user: [WavePoint], duration: TimeInterval) {
        return (targetWaveHistory, userWaveHistory, currentTime)
    }
}
