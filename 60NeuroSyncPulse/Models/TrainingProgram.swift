//
//  TrainingProgram.swift
//  60NeuroSyncPulse
//
//  Created by Роман Главацкий on 21.01.2026.
//

import Foundation

struct TrainingProgram: Codable, Identifiable {
    let id: UUID
    let name: String
    let description: String
    let duration: Int // Дни
    let icon: String
    let difficulty: ProgramDifficulty
    let goalState: PhysioState?
    let sessions: [ProgramSession]
    var progress: ProgramProgress
    
    init(id: UUID = UUID(), name: String, description: String, duration: Int, icon: String, difficulty: ProgramDifficulty, goalState: PhysioState? = nil, sessions: [ProgramSession], progress: ProgramProgress = ProgramProgress()) {
        self.id = id
        self.name = name
        self.description = description
        self.duration = duration
        self.icon = icon
        self.difficulty = difficulty
        self.goalState = goalState
        self.sessions = sessions
        self.progress = progress
    }
    
    var completionPercentage: Double {
        guard duration > 0 else { return 0 }
        return Double(progress.completedDays) / Double(duration) * 100
    }
    
    var isCompleted: Bool {
        progress.completedDays >= duration
    }
}

struct ProgramSession: Codable, Identifiable {
    let id: UUID
    let day: Int
    let state: PhysioState
    let duration: TimeInterval
    let targetSyncScore: Double?
    let description: String
    
    init(id: UUID = UUID(), day: Int, state: PhysioState, duration: TimeInterval, targetSyncScore: Double? = nil, description: String) {
        self.id = id
        self.day = day
        self.state = state
        self.duration = duration
        self.targetSyncScore = targetSyncScore
        self.description = description
    }
}

struct ProgramProgress: Codable {
    var startedDate: Date?
    var completedDays: Int
    var completedSessions: [UUID] // IDs завершенных сессий
    var bestScores: [UUID: Double] // Лучший sync score для каждой сессии
    
    init() {
        self.startedDate = nil
        self.completedDays = 0
        self.completedSessions = []
        self.bestScores = [:]
    }
}

enum ProgramDifficulty: String, Codable, CaseIterable {
    case beginner = "Beginner"
    case intermediate = "Intermediate"
    case advanced = "Advanced"
    
    var color: String {
        switch self {
        case .beginner: return "green"
        case .intermediate: return "orange"
        case .advanced: return "red"
        }
    }
}
