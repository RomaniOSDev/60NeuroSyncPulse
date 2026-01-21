//
//  SettingsStore.swift
//  60NeuroSyncPulse
//
//  Created by Роман Главацкий on 21.01.2026.
//

import Combine
import Foundation

class SettingsStore: ObservableObject {
    static let shared = SettingsStore()
    
    @Published var settings: AppSettings
    @Published var userStats: UserStats
    @Published var achievements: [Achievement]
    @Published var trainingPrograms: [TrainingProgram]
    
    private let settingsKey = "nsp.settings"
    private let statsKey = "nsp.userStats"
    private let achievementsKey = "nsp.achievements"
    private let programsKey = "nsp.trainingPrograms"
    
    private init() {
        // Load settings
        if let data = UserDefaults.standard.data(forKey: settingsKey),
           let decoded = try? JSONDecoder().decode(AppSettings.self, from: data) {
            self.settings = decoded
        } else {
            self.settings = AppSettings()
        }
        
        // Load stats
        if let data = UserDefaults.standard.data(forKey: statsKey),
           let decoded = try? JSONDecoder().decode(UserStats.self, from: data) {
            self.userStats = decoded
        } else {
            self.userStats = UserStats()
        }
        
        // Load achievements
        if let data = UserDefaults.standard.data(forKey: achievementsKey),
           let decoded = try? JSONDecoder().decode([Achievement].self, from: data) {
            self.achievements = decoded
        } else {
            self.achievements = AchievementStore.defaultAchievements()
        }
        
        // Load programs
        if let data = UserDefaults.standard.data(forKey: programsKey),
           let decoded = try? JSONDecoder().decode([TrainingProgram].self, from: data) {
            self.trainingPrograms = decoded
        } else {
            self.trainingPrograms = TrainingProgramStore.defaultPrograms()
        }
    }
    
    func saveSettings() {
        if let data = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(data, forKey: settingsKey)
        }
    }
    
    func saveStats() {
        if let data = try? JSONEncoder().encode(userStats) {
            UserDefaults.standard.set(data, forKey: statsKey)
        }
    }
    
    func saveAchievements() {
        if let data = try? JSONEncoder().encode(achievements) {
            UserDefaults.standard.set(data, forKey: achievementsKey)
        }
    }
    
    func savePrograms() {
        if let data = try? JSONEncoder().encode(trainingPrograms) {
            UserDefaults.standard.set(data, forKey: programsKey)
        }
    }
    
    // Update stats when session completes
    func updateStats(with session: Session) {
        userStats.totalSessions += 1
        userStats.totalDuration += session.duration
        
        // Update best sync score
        if session.syncScore > userStats.bestSyncScore {
            userStats.bestSyncScore = session.syncScore
        }
        
        // Update average sync score
        let allSessions = SessionStore.shared.fetchSessions()
        if !allSessions.isEmpty {
            let sum = allSessions.reduce(0.0) { $0 + $1.syncScore }
            userStats.averageSyncScore = sum / Double(allSessions.count)
        }
        
        // Update perfect sync sessions
        if session.syncScore >= 90 {
            userStats.perfectSyncSessions += 1
        }
        
        // Update sessions by state
        let stateKey = session.state.rawValue
        userStats.sessionsByState[stateKey, default: 0] += 1
        
        // Update streak
        updateStreak()
        
        // Update achievements
        checkAchievements()
        
        saveStats()
        saveAchievements()
    }
    
    private func updateStreak() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        if let lastDate = userStats.lastSessionDate {
            let lastDay = calendar.startOfDay(for: lastDate)
            let daysDiff = calendar.dateComponents([.day], from: lastDay, to: today).day ?? 0
            
            if daysDiff == 0 {
                // Same day, no change
                return
            } else if daysDiff == 1 {
                // Consecutive day
                userStats.currentStreak += 1
            } else {
                // Streak broken
                if userStats.currentStreak > userStats.longestStreak {
                    userStats.longestStreak = userStats.currentStreak
                }
                userStats.currentStreak = 1
            }
        } else {
            // First session
            userStats.currentStreak = 1
        }
        
        userStats.lastSessionDate = Date()
        
        if userStats.currentStreak > userStats.longestStreak {
            userStats.longestStreak = userStats.currentStreak
        }
    }
    
    private func checkAchievements() {
        for index in achievements.indices {
            guard !achievements[index].isUnlocked else { continue }
            
            let requirement = achievements[index].requirement
            var progress: Double = 0.0
            var shouldUnlock = false
            
            switch requirement {
            case .totalSessions(let count):
                progress = min(1.0, Double(userStats.totalSessions) / Double(count))
                shouldUnlock = userStats.totalSessions >= count
                
            case .perfectSync(let sessions):
                progress = min(1.0, Double(userStats.perfectSyncSessions) / Double(sessions))
                shouldUnlock = userStats.perfectSyncSessions >= sessions
                
            case .streak(let days):
                progress = min(1.0, Double(userStats.currentStreak) / Double(days))
                shouldUnlock = userStats.currentStreak >= days
                
            case .totalDuration(let minutes):
                let totalMinutes = Int(userStats.totalDuration / 60)
                progress = min(1.0, Double(totalMinutes) / Double(minutes))
                shouldUnlock = totalMinutes >= minutes
                
            case .stateMastery(let state, let sessions):
                let stateCount = userStats.sessionsByState[state.rawValue] ?? 0
                progress = min(1.0, Double(stateCount) / Double(sessions))
                shouldUnlock = stateCount >= sessions
                
            case .averageSync(let score, let sessions):
                if userStats.totalSessions >= sessions {
                    progress = min(1.0, userStats.averageSyncScore / score)
                    shouldUnlock = userStats.averageSyncScore >= score
                }
            }
            
            achievements[index].progress = progress
            
            if shouldUnlock {
                achievements[index].isUnlocked = true
                achievements[index].unlockedDate = Date()
            }
        }
    }
}

class AchievementStore {
    static func defaultAchievements() -> [Achievement] {
        return [
            Achievement(
                title: "First Steps",
                description: "Complete your first session",
                icon: "star.fill",
                category: .consistency,
                requirement: .totalSessions(count: 1)
            ),
            Achievement(
                title: "Week Warrior",
                description: "Train for 7 days in a row",
                icon: "flame.fill",
                category: .consistency,
                requirement: .streak(days: 7)
            ),
            Achievement(
                title: "Month Master",
                description: "Train for 30 days in a row",
                icon: "crown.fill",
                category: .consistency,
                requirement: .streak(days: 30)
            ),
            Achievement(
                title: "Perfect Sync",
                description: "Achieve 90%+ sync in one session",
                icon: "target",
                category: .mastery,
                requirement: .perfectSync(sessions: 1)
            ),
            Achievement(
                title: "Sync Master",
                description: "Achieve 10 perfect sync sessions",
                icon: "star.circle.fill",
                category: .mastery,
                requirement: .perfectSync(sessions: 10)
            ),
            Achievement(
                title: "Activation Expert",
                description: "Complete 20 Activation sessions",
                icon: "bolt.fill",
                category: .exploration,
                requirement: .stateMastery(state: .activation, sessions: 20)
            ),
            Achievement(
                title: "Focus Master",
                description: "Complete 20 Focus sessions",
                icon: "target",
                category: .exploration,
                requirement: .stateMastery(state: .focus, sessions: 20)
            ),
            Achievement(
                title: "Recovery Specialist",
                description: "Complete 20 Recovery sessions",
                icon: "leaf.fill",
                category: .exploration,
                requirement: .stateMastery(state: .recovery, sessions: 20)
            ),
            Achievement(
                title: "Hour of Practice",
                description: "Train for 60 minutes total",
                icon: "clock.fill",
                category: .endurance,
                requirement: .totalDuration(minutes: 60)
            ),
            Achievement(
                title: "100 Sessions",
                description: "Complete 100 training sessions",
                icon: "trophy.fill",
                category: .endurance,
                requirement: .totalSessions(count: 100)
            )
        ]
    }
}

class TrainingProgramStore {
    static func defaultPrograms() -> [TrainingProgram] {
        return [
            TrainingProgram(
                name: "7-Day Focus Challenge",
                description: "Build focus and concentration in just one week",
                duration: 7,
                icon: "target",
                difficulty: .beginner,
                goalState: .focus,
                sessions: (1...7).map { day in
                    ProgramSession(
                        day: day,
                        state: .focus,
                        duration: 180 + Double(day * 30), // Increasing duration
                        description: "Day \(day): Focus training"
                    )
                }
            ),
            TrainingProgram(
                name: "Activation Mastery",
                description: "14 days to master pre-competition activation",
                duration: 14,
                icon: "bolt.fill",
                difficulty: .intermediate,
                goalState: .activation,
                sessions: (1...14).map { day in
                    ProgramSession(
                        day: day,
                        state: day % 2 == 0 ? .activation : .recovery,
                        duration: 240,
                        description: "Day \(day): Activation and recovery cycle"
                    )
                }
            ),
            TrainingProgram(
                name: "Complete Balance",
                description: "30-day comprehensive breathing program",
                duration: 30,
                icon: "circle.hexagongrid.fill",
                difficulty: .advanced,
                goalState: nil,
                sessions: (1...30).map { day in
                    let states: [PhysioState] = [.activation, .focus, .recovery, .balance]
                    let state = states[(day - 1) % states.count]
                    return ProgramSession(
                        day: day,
                        state: state,
                        duration: 180,
                        description: "Day \(day): \(state.displayName) training"
                    )
                }
            )
        ]
    }
}
