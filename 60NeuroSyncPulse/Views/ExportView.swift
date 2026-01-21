//
//  ExportView.swift
//  60NeuroSyncPulse
//
//  Created by Роман Главацкий on 21.01.2026.
//

import SwiftUI

struct ExportView: View {
    let sessions: [Session]
    @Environment(\.dismiss) var dismiss
    
    var csvContent: String {
        var csv = "Date,State,Duration (s),Sync Score,Stability,Time in Zone (%)\n"
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        
        for session in sessions {
            csv += "\(formatter.string(from: session.date)),\(session.state.rawValue),\(Int(session.duration)),\(String(format: "%.2f", session.syncScore)),\(String(format: "%.2f", session.stability)),\(String(format: "%.2f", session.timeInZone))\n"
        }
        
        return csv
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.nspDeepSpace
                    .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    Text("Export Data")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("\(sessions.count) sessions available")
                        .font(.system(size: 16, weight: .regular))
                        .foregroundColor(.nspTextSecondary)
                    
                    ShareLink(item: csvContent, preview: SharePreview("NeuroSync Pulse Data", icon: "doc.text")) {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                            Text("Export CSV")
                        }
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.nspTargetPulse)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal, 40)
                    
                    Spacer()
                }
                .padding(.top, 40)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.nspTargetPulse)
                }
            }
        }
    }
}

#Preview {
    ExportView(sessions: [])
}
