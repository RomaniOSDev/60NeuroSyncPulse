//
//  Session.swift
//  60NeuroSyncPulse
//
//  Created by Роман Главацкий on 21.01.2026.
//

import Foundation

struct Session: Identifiable, Codable {
    let id: UUID
    let date: Date
    let state: PhysioState
    let duration: TimeInterval
    let syncScore: Double
    let stability: Double
    let timeInZone: Double
    
    var targetWavePoints: [WavePoint]
    var userWavePoints: [WavePoint]
    
    struct WavePoint: Codable {
        let time: TimeInterval
        let value: Double
    }
}

struct SessionStats {
    let averageSyncScore: Double
    let stability: Double
    let timeInZone: Double
    let recommendation: String
}
