//
//  OnboardingView.swift
//  60NeuroSyncPulse
//
//  Created by Роман Главацкий on 21.01.2026.
//

import SwiftUI

struct OnboardingView: View {
    let onFinish: () -> Void
    @State private var currentPage: Int = 0

    var body: some View {
        ZStack {
            Color.nspDeepSpace
                .ignoresSafeArea()

            VStack {
                HStack {
                    Spacer()
                    Button("Skip") {
                        onFinish()
                    }
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.nspTextSecondary)
                    .padding(.top, 16)
                    .padding(.trailing, 24)
                }

                TabView(selection: $currentPage) {
                    OnboardingPage(
                        title: "Sync Your Breath",
                        subtitle: "Visualize your breathing waves and align with optimal patterns for activation, focus and recovery.",
                        iconName: "waveform.path.ecg"
                    )
                    .tag(0)

                    OnboardingPage(
                        title: "Measure Synchronization",
                        subtitle: "Live sync score, stability and time in zone help you understand how well you control your state.",
                        iconName: "target"
                    )
                    .tag(1)

                    OnboardingPage(
                        title: "Train Like an Athlete",
                        subtitle: "Use programs, progress tracking and achievements to build a breathing practice that supports performance.",
                        iconName: "trophy.fill"
                    )
                    .tag(2)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))

                HStack(spacing: 8) {
                    ForEach(0..<3) { index in
                        Circle()
                            .fill(index == currentPage ? Color.nspTargetPulse : Color.nspBaseWave)
                            .frame(width: 8, height: 8)
                    }
                }
                .padding(.top, 16)

                Button(action: {
                    if currentPage < 2 {
                        withAnimation {
                            currentPage += 1
                        }
                    } else {
                        onFinish()
                    }
                }) {
                    Text(currentPage < 2 ? "Next" : "Get Started")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.nspTargetPulse)
                        .cornerRadius(16)
                        .padding(.horizontal, 32)
                        .padding(.bottom, 32)
                }
            }
        }
    }
}

struct OnboardingPage: View {
    let title: String
    let subtitle: String
    let iconName: String

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: iconName)
                .font(.system(size: 72))
                .foregroundColor(.nspTargetPulse)

            Text(title)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Text(subtitle)
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(.nspTextSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .padding(.horizontal, 32)

            Spacer()
        }
    }
}

#Preview {
    OnboardingView(onFinish: {})
}

