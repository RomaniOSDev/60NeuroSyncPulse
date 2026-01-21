//
//  AdvancedStatsView.swift
//  60NeuroSyncPulse
//
//  Created by Роман Главацкий on 21.01.2026.
//

import SwiftUI

struct AdvancedStatsView: View {
    @StateObject private var settingsStore = SettingsStore.shared
    @State private var sessions: [Session] = []
    @State private var selectedTimeRange: TimeRange = .week
    
    enum TimeRange: String, CaseIterable {
        case week = "Week"
        case month = "Month"
        case all = "All Time"
    }
    
    var filteredSessions: [Session] {
        let calendar = Calendar.current
        let now = Date()
        
        switch selectedTimeRange {
        case .week:
            let weekAgo = calendar.date(byAdding: .day, value: -7, to: now) ?? now
            return sessions.filter { $0.date >= weekAgo }
        case .month:
            let monthAgo = calendar.date(byAdding: .month, value: -1, to: now) ?? now
            return sessions.filter { $0.date >= monthAgo }
        case .all:
            return sessions
        }
    }
    
    var body: some View {
        ZStack {
            Color.nspDeepSpace
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 16) {
                        HStack {
                            Text("Statistics")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.white)
                            
                            Spacer()
                        }
                        
                        Picker("", selection: $selectedTimeRange) {
                            ForEach(TimeRange.allCases, id: \.self) { range in
                                Text(range.rawValue).tag(range)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    
                    // Stats Overview
                    StatsOverviewView(stats: settingsStore.userStats, sessions: filteredSessions)
                        .padding(.horizontal, 20)
                    
                    // Heatmap
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Activity Heatmap")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                        
                        ActivityHeatmap(sessions: filteredSessions)
                            .frame(height: 200)
                            .background(Color.nspBaseWave.opacity(0.2))
                            .cornerRadius(16)
                    }
                    .padding(.horizontal, 20)
                    
                    // State Distribution
                    VStack(alignment: .leading, spacing: 12) {
                        Text("State Distribution")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                        
                        StateDistributionChart(sessions: filteredSessions)
                            .frame(height: 200)
                            .background(Color.nspBaseWave.opacity(0.2))
                            .cornerRadius(16)
                    }
                    .padding(.horizontal, 20)
                    
                    // Time of Day Analysis
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Activity by Time of Day")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                        
                        TimeOfDayChart(sessions: filteredSessions)
                            .frame(height: 200)
                            .background(Color.nspBaseWave.opacity(0.2))
                            .cornerRadius(16)
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            sessions = SessionStore.shared.fetchSessions()
        }
    }
}

struct StatsOverviewView: View {
    let stats: UserStats
    let sessions: [Session]
    
    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
            StatCard(title: "Total Sessions", value: "\(stats.totalSessions)", icon: "repeat")
            StatCard(title: "Current Streak", value: "\(stats.currentStreak) days", icon: "flame.fill")
            StatCard(title: "Best Sync", value: "\(Int(stats.bestSyncScore))%", icon: "star.fill")
            StatCard(title: "Total Time", value: "\(stats.totalDurationMinutes) min", icon: "clock.fill")
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(.nspTargetPulse)
            
            Text(value)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
            
            Text(title)
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(.nspTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.nspBaseWave.opacity(0.2))
        .cornerRadius(16)
    }
}

struct ActivityHeatmap: View {
    let sessions: [Session]
    
    var heatmapData: [(date: Date, count: Int)] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        var data: [(date: Date, count: Int)] = []
        
        // Last 7 weeks (49 days)
        for i in 0..<49 {
            if let date = calendar.date(byAdding: .day, value: -i, to: today) {
                let count = sessions.filter { calendar.isDate($0.date, inSameDayAs: date) }.count
                data.append((date: date, count: count))
            }
        }
        
        return data.reversed()
    }
    
    var maxCount: Int {
        heatmapData.map { $0.count }.max() ?? 1
    }
    
    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 4) {
                ForEach(0..<7, id: \.self) { weekIndex in
                    VStack(spacing: 4) {
                        ForEach(0..<7, id: \.self) { dayIndex in
                            let index = weekIndex * 7 + dayIndex
                            if index < heatmapData.count {
                                let item = heatmapData[index]
                                let intensity = Double(item.count) / Double(max(maxCount, 1))
                                
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(colorForIntensity(intensity))
                                    .frame(width: 24, height: 24)
                            } else {
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(Color.clear)
                                    .frame(width: 24, height: 24)
                            }
                        }
                    }
                }
            }
            
            HStack {
                Text("Less")
                    .font(.system(size: 10))
                    .foregroundColor(.nspTextSecondary)
                
                HStack(spacing: 4) {
                    ForEach(0..<5) { i in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(colorForIntensity(Double(i) / 4.0))
                            .frame(width: 12, height: 12)
                    }
                }
                
                Text("More")
                    .font(.system(size: 10))
                    .foregroundColor(.nspTextSecondary)
            }
        }
        .padding()
    }
    
    private func colorForIntensity(_ intensity: Double) -> Color {
        if intensity == 0 {
            return Color.nspBaseWave.opacity(0.2)
        }
        let alpha = 0.3 + (intensity * 0.7)
        return Color.nspTargetPulse.opacity(alpha)
    }
}

struct StateDistributionChart: View {
    let sessions: [Session]
    
    var distribution: [PhysioState: Int] {
        var dict: [PhysioState: Int] = [:]
        for session in sessions {
            dict[session.state, default: 0] += 1
        }
        return dict
    }
    
    var total: Int {
        sessions.count
    }
    
    var body: some View {
        VStack(spacing: 16) {
            ForEach(PhysioState.allCases) { state in
                let count = distribution[state] ?? 0
                let percentage = total > 0 ? Double(count) / Double(total) : 0.0
                
                HStack(spacing: 8) {
                    Image(systemName: state.icon)
                        .foregroundColor(.nspTargetPulse)
                        .frame(width: 20)
                    
                    Text(state.displayName)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text("\(count)")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.nspTextSecondary)
                        .frame(width: 30, alignment: .trailing)
                    
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.nspBaseWave.opacity(0.3))
                            
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.nspTargetPulse)
                                .frame(width: geometry.size.width * CGFloat(percentage))
                        }
                    }
                    .frame(height: 8)
                    .frame(width: 80)
                }
            }
        }
        .padding()
    }
}

struct TimeOfDayChart: View {
    let sessions: [Session]
    
    var hourlyDistribution: [Int: Int] {
        let calendar = Calendar.current
        var dict: [Int: Int] = [:]
        
        for session in sessions {
            let hour = calendar.component(.hour, from: session.date)
            dict[hour, default: 0] += 1
        }
        
        return dict
    }
    
    var maxCount: Int {
        hourlyDistribution.values.max() ?? 1
    }
    
    var body: some View {
        GeometryReader { geometry in
            let barWidth = (geometry.size.width - 20 - (23 * 4)) / 24 // Subtract padding and spacing
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .bottom, spacing: 4) {
                    ForEach(0..<24, id: \.self) { hour in
                        let count = hourlyDistribution[hour] ?? 0
                        let height = maxCount > 0 ? CGFloat(count) / CGFloat(maxCount) : 0
                        
                        VStack(spacing: 4) {
                            if count > 0 {
                                Text("\(count)")
                                    .font(.system(size: 8))
                                    .foregroundColor(.nspTextSecondary)
                            } else {
                                Text("")
                                    .font(.system(size: 8))
                            }
                            
                            RoundedRectangle(cornerRadius: 2)
                                .fill(count > 0 ? Color.nspTargetPulse : Color.nspBaseWave.opacity(0.2))
                                .frame(width: max(8, barWidth), height: max(4, height * 100))
                            
                            if hour % 6 == 0 {
                                Text("\(hour)h")
                                    .font(.system(size: 8))
                                    .foregroundColor(.nspTextSecondary)
                            } else {
                                Text("")
                                    .font(.system(size: 8))
                            }
                        }
                        .frame(width: max(8, barWidth))
                    }
                }
                .padding(.horizontal, 10)
            }
        }
    }
}

#Preview {
    AdvancedStatsView()
}
