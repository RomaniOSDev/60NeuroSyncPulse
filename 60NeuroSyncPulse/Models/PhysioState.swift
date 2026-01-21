//
//  PhysioState.swift
//  60NeuroSyncPulse
//
//  Created by Роман Главацкий on 21.01.2026.
//

import Foundation

enum PhysioState: String, CaseIterable, Identifiable, Codable {
    case activation = "Activation"
    case focus = "Focus"
    case recovery = "Recovery"
    case balance = "Balance"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .activation:
            return "Activation"
        case .focus:
            return "Focus"
        case .recovery:
            return "Recovery"
        case .balance:
            return "Balance"
        }
    }
    
    var description: String {
        switch self {
        case .activation:
            return "Enhances alertness and reaction"
        case .focus:
            return "Improves concentration before approach"
        case .recovery:
            return "Rest between loads, parasympathetic stimulation"
        case .balance:
            return "General calm and balance"
        }
    }
    
    var icon: String {
        switch self {
        case .activation:
            return "bolt.fill"
        case .focus:
            return "target"
        case .recovery:
            return "leaf.fill"
        case .balance:
            return "circle.hexagongrid.fill"
        }
    }
    
    var breathingPattern: BreathingPattern {
        switch self {
        case .activation:
            return BreathingPattern(inhaleDuration: 2.0, exhaleDuration: 4.0)
        case .focus:
            return BreathingPattern(inhaleDuration: 4.0, exhaleDuration: 4.0)
        case .recovery:
            return BreathingPattern(inhaleDuration: 6.0, exhaleDuration: 3.0)
        case .balance:
            return BreathingPattern(inhaleDuration: 4.0, holdDuration: 7.0, exhaleDuration: 8.0)
        }
    }
}

struct BreathingPattern {
    let inhaleDuration: TimeInterval
    var holdDuration: TimeInterval = 0
    let exhaleDuration: TimeInterval
    
    var totalCycleDuration: TimeInterval {
        inhaleDuration + holdDuration + exhaleDuration
    }
}
