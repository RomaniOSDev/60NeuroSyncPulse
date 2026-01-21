//
//  SessionStore.swift
//  60NeuroSyncPulse
//
//  Created by Роман Главацкий on 21.01.2026.
//

import Foundation

/// Простое хранилище сессий, совместимое с iOS 16.6 (без SwiftData).
/// Сессии сохраняются как JSON в UserDefaults.
final class SessionStore {
    static let shared = SessionStore()
    
    private let storageKey = "nsp.sessions"
    private let queue = DispatchQueue(label: "nsp.sessionstore.queue")
    
    private init() {}
    
    func saveSession(_ session: Session) {
        queue.async {
            var sessions = self.fetchSessions()
            sessions.insert(session, at: 0)
            
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            do {
                let data = try encoder.encode(sessions)
                UserDefaults.standard.set(data, forKey: self.storageKey)
            } catch {
                print("Failed to encode sessions: \(error)")
            }
        }
    }
    
    func fetchSessions() -> [Session] {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else {
            return []
        }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        do {
            return try decoder.decode([Session].self, from: data)
        } catch {
            print("Failed to decode sessions: \(error)")
            return []
        }
    }
    
    func exportToCSV() -> String {
        let sessions = fetchSessions()
        var csv = "Date,State,Duration,Sync Score,Stability,Time in Zone\n"
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        
        for session in sessions {
            csv += "\(formatter.string(from: session.date)),\(session.state.rawValue),\(session.duration),\(session.syncScore),\(session.stability),\(session.timeInZone)\n"
        }
        
        return csv
    }
}
