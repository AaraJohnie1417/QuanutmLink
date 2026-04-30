//
//  MissionChallengesView.swift
//  QuantumLink
//

import SwiftUI

struct MissionChallengesView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var appState: AppState
    
    struct ChallengeMission: Identifiable {
        let id = UUID()
        let title: String
        let detail: String
        let progress: Double
    }
    
    private var missions: [ChallengeMission] {
        let secure256 = appState.engine.siftedKey.count >= 256 && appState.engine.qber < 5
        let detectEve = appState.achievements.contains(.detectedEavesdropper)
        let optimize = appState.engine.beamAlignment > 85 && appState.engine.atmosphericNoise < 0.03
        return [
            ChallengeMission(
                title: "Mission 1: Generate 256-bit secure key",
                detail: "Target: key length >= 256 and QBER < 5%",
                progress: secure256 ? 1 : min(1, Double(appState.engine.siftedKey.count) / 256.0)
            ),
            ChallengeMission(
                title: "Mission 2: Detect eavesdropper attack",
                detail: "Run Eve mode and trigger security alert",
                progress: detectEve ? 1 : 0
            ),
            ChallengeMission(
                title: "Mission 3: Optimize satellite link",
                detail: "Improve alignment and reduce noise",
                progress: optimize ? 1 : ((appState.engine.beamAlignment / 100) + (1 - appState.engine.atmosphericNoise / 0.1)) / 2
            )
        ]
    }
    
    var body: some View {
        ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Complete challenges to master QKD simulation")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.8))
                    
                    ForEach(missions) { challenge in
                        challengeCard(challenge)
                    }
                    
                    Button {
                        appState.startMissionChallenge(.lowQber)
                    } label: {
                        Label("Start Challenge", systemImage: "play.fill")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                QuantumTheme.accentButtonGradient
                            )
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    
                    Spacer(minLength: 40)
                }
                .padding(24)
            }
            .background(spaceGradient)
            .navigationTitle("Mission Challenges")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(QuantumTheme.accent)
                }
            }
    }
    
    private func challengeCard(_ challenge: ChallengeMission) -> some View {
        HStack(spacing: 16) {
            Image(systemName: "star.fill")
                .font(.title2)
                .foregroundStyle(.yellow)
            VStack(alignment: .leading, spacing: 4) {
                Text(challenge.title)
                    .font(.headline)
                    .foregroundStyle(.white)
                Text(challenge.detail)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.75))
                ProgressView(value: min(1, max(0, challenge.progress)))
                    .tint(challenge.progress >= 1 ? .green : QuantumTheme.accent)
            }
            Spacer()
        }
        .padding()
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private var spaceGradient: some View {
        QuantumTheme.spaceGradient
            .ignoresSafeArea()
    }
}
