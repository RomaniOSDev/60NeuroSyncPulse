//
//  Achievement.swift
//  60NeuroSyncPulse
//
//  Created by Роман Главацкий on 21.01.2026.
//

import Foundation

struct Achievement: Codable, Identifiable {
    let id: UUID
    let title: String
    let description: String
    let icon: String
    let category: AchievementCategory
    let requirement: AchievementRequirement
    var isUnlocked: Bool
    var unlockedDate: Date?
    var progress: Double // 0.0 to 1.0
    
    init(id: UUID = UUID(), title: String, description: String, icon: String, category: AchievementCategory, requirement: AchievementRequirement, isUnlocked: Bool = false, unlockedDate: Date? = nil, progress: Double = 0.0) {
        self.id = id
        self.title = title
        self.description = description
        self.icon = icon
        self.category = category
        self.requirement = requirement
        self.isUnlocked = isUnlocked
        self.unlockedDate = unlockedDate
        self.progress = progress
    }
}

enum AchievementCategory: String, Codable {
    case consistency = "Consistency"
    case mastery = "Mastery"
    case exploration = "Exploration"
    case endurance = "Endurance"
}

enum AchievementRequirement: Codable {
    case totalSessions(count: Int)
    case perfectSync(sessions: Int) // Сессий с sync > 90%
    case streak(days: Int)
    case totalDuration(minutes: Int)
    case stateMastery(state: PhysioState, sessions: Int)
    case averageSync(score: Double, sessions: Int)
}

struct UserStats: Codable {
    var totalSessions: Int
    var totalDuration: TimeInterval // В секундах
    var currentStreak: Int // Дни подряд
    var longestStreak: Int
    var lastSessionDate: Date?
    var bestSyncScore: Double
    var averageSyncScore: Double
    var sessionsByState: [String: Int] // State rawValue -> count
    var perfectSyncSessions: Int // Sync > 90%
    
    init() {
        self.totalSessions = 0
        self.totalDuration = 0
        self.currentStreak = 0
        self.longestStreak = 0
        self.lastSessionDate = nil
        self.bestSyncScore = 0
        self.averageSyncScore = 0
        self.sessionsByState = [:]
        self.perfectSyncSessions = 0
    }
    
    var totalDurationMinutes: Int {
        Int(totalDuration / 60)
    }
}
