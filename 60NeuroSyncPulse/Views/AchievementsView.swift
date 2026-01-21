//
//  AchievementsView.swift
//  60NeuroSyncPulse
//
//  Created by Роман Главацкий on 21.01.2026.
//

import SwiftUI

struct AchievementsView: View {
    @StateObject private var settingsStore = SettingsStore.shared
    
    var unlockedCount: Int {
        settingsStore.achievements.filter { $0.isUnlocked }.count
    }
    
    var body: some View {
        ZStack {
            Color.nspDeepSpace
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text("Achievements")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("\(unlockedCount) of \(settingsStore.achievements.count) unlocked")
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(.nspTextSecondary)
                    }
                    .padding(.top, 20)
                    
                    // Stats Summary
                    HStack(spacing: 16) {
                        StatBox(
                            title: "Current Streak",
                            value: "\(settingsStore.userStats.currentStreak)",
                            icon: "flame.fill"
                        )
                        
                        StatBox(
                            title: "Longest Streak",
                            value: "\(settingsStore.userStats.longestStreak)",
                            icon: "crown.fill"
                        )
                        
                        StatBox(
                            title: "Total Sessions",
                            value: "\(settingsStore.userStats.totalSessions)",
                            icon: "repeat"
                        )
                    }
                    .padding(.horizontal, 20)
                    
                    // Achievements by Category
                    ForEach(AchievementCategory.allCases, id: \.self) { category in
                        AchievementCategorySection(
                            category: category,
                            achievements: settingsStore.achievements.filter { $0.category == category }
                        )
                    }
                }
                .padding(.bottom, 40)
            }
        }
    }
}

struct StatBox: View {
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
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.nspBaseWave.opacity(0.2))
        .cornerRadius(16)
    }
}

struct AchievementCategorySection: View {
    let category: AchievementCategory
    let achievements: [Achievement]
    
    var categoryTitle: String {
        category.rawValue
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(categoryTitle)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 20)
            
            ForEach(achievements) { achievement in
                AchievementRow(achievement: achievement)
            }
        }
    }
}

struct AchievementRow: View {
    let achievement: Achievement
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(achievement.isUnlocked ? Color.nspTargetPulse.opacity(0.2) : Color.nspBaseWave.opacity(0.3))
                    .frame(width: 60, height: 60)
                
                Image(systemName: achievement.icon)
                    .font(.system(size: 28))
                    .foregroundColor(achievement.isUnlocked ? .nspTargetPulse : .nspTextSecondary)
            }
            
            // Details
            VStack(alignment: .leading, spacing: 4) {
                Text(achievement.title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(achievement.isUnlocked ? .white : .nspTextSecondary)
                
                Text(achievement.description)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.nspTextSecondary)
                
                if !achievement.isUnlocked && achievement.progress > 0 {
                    SwiftUI.ProgressView(value: achievement.progress)
                        .tint(.nspTargetPulse)
                        .background(Color.nspBaseWave.opacity(0.3))
                }
                
                if let date = achievement.unlockedDate {
                    Text("Unlocked \(formatDate(date))")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(.nspTargetPulse)
                }
            }
            
            Spacer()
            
            if achievement.isUnlocked {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.nspTargetPulse)
            }
        }
        .padding()
        .background(achievement.isUnlocked ? Color.nspTargetPulse.opacity(0.1) : Color.nspBaseWave.opacity(0.2))
        .cornerRadius(16)
        .padding(.horizontal, 20)
        .opacity(achievement.isUnlocked ? 1.0 : 0.7)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

extension AchievementCategory: CaseIterable {
    static var allCases: [AchievementCategory] {
        [.consistency, .mastery, .exploration, .endurance]
    }
}

#Preview {
    AchievementsView()
}
