//
//  AppSettings.swift
//  60NeuroSyncPulse
//
//  Created by Роман Главацкий on 21.01.2026.
//

import Foundation

struct AppSettings: Codable {
    var defaultSessionDuration: TimeInterval // В секундах
    var enableHapticFeedback: Bool
    var enableSoundGuides: Bool
    var showWaveGuide: Bool
    var personalBaseline: TimeInterval? // Персональный базовый ритм из калибровки
    
    // Кастомные паттерны дыхания
    var customPatterns: [CustomBreathingPattern]
    
    init() {
        self.defaultSessionDuration = 180.0 // 3 минуты
        self.enableHapticFeedback = true
        self.enableSoundGuides = false
        self.showWaveGuide = true
        self.personalBaseline = nil
        self.customPatterns = []
    }
}

struct CustomBreathingPattern: Codable, Identifiable {
    let id: UUID
    var name: String
    var inhaleDuration: TimeInterval
    var holdDuration: TimeInterval
    var exhaleDuration: TimeInterval
    var description: String
    
    init(id: UUID = UUID(), name: String, inhaleDuration: TimeInterval, holdDuration: TimeInterval = 0, exhaleDuration: TimeInterval, description: String) {
        self.id = id
        self.name = name
        self.inhaleDuration = inhaleDuration
        self.holdDuration = holdDuration
        self.exhaleDuration = exhaleDuration
        self.description = description
    }
    
    var breathingPattern: BreathingPattern {
        BreathingPattern(
            inhaleDuration: inhaleDuration,
            holdDuration: holdDuration,
            exhaleDuration: exhaleDuration
        )
    }
}
