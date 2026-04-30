//
//  SimulationResultsView.swift
//  QuantumLink
//

import SwiftUI

struct SimulationResultsView: View {
    @Bindable var appState: AppState
    let engine: QKDEngine
    @State private var exportedURL: URL?
    
    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                // Success/status badge
                VStack(spacing: 12) {
                    Image(systemName: engine.isKeySecure ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(engine.isKeySecure ? .green : .red)
                    Text(engine.isKeySecure ? "SUCCESS" : "KEY DISCARDED")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(engine.isKeySecure ? .green : .red)
                }
                .padding(.top, 20)
                
                if appState.beginnerGuidedMode {
                    beginnerSummaryCard
                } else {
                    // Stats
                    VStack(spacing: 16) {
                        resultRow("Secure Key Generated", "\(engine.siftedKey.count) bits")
                        resultRow("Transmission Duration", "\(Int(appState.transmissionDuration)) seconds")
                        resultRow("QBER", String(format: "%.1f%%", engine.qber))
                        resultRow("Status", engine.isKeySecure ? "Secure" : "Eavesdropping detected")
                    }
                    .padding()
                    .background(.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("SOP Recommendation")
                            .font(.headline)
                            .foregroundStyle(.white)
                        Text(appState.sopRecommendation)
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.85))
                    }
                    .padding()
                    .background(.orange.opacity(0.13))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    if let eve = appState.eveAttempt, let clean = appState.cleanAttempt {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Attempt Comparison")
                                .font(.headline)
                                .foregroundStyle(.white)
                            resultRow("Attempt 1 (Eve) QBER", "\(String(format: "%.1f", eve.qber))%")
                            resultRow("Attempt 2 (Clean) QBER", "\(String(format: "%.1f", clean.qber))%")
                            resultRow("QBER Difference", "\(String(format: "%.1f", eve.qber - clean.qber))%")
                            resultRow("Key Bits Difference", "\(clean.keyBits - eve.keyBits)")
                            Text(appState.attemptsComparisonText)
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.85))
                            Divider().background(.white.opacity(0.2))
                            resultRow("Mission Grade", appState.missionGradeLetter)
                            if appState.missionBadges.isEmpty {
                                Text("Badges: none yet")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.75))
                            } else {
                                Text("Badges: \(appState.missionBadges.joined(separator: ", "))")
                                    .font(.caption)
                                    .foregroundStyle(QuantumTheme.accent)
                            }
                            Text(appState.operationalRecommendation)
                                .font(.caption2)
                                .foregroundStyle(.green.opacity(0.9))
                        }
                        .padding()
                        .background(.green.opacity(0.14))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        
                        Button {
                            exportedURL = appState.exportAttemptsComparisonFile()
                        } label: {
                            Text("Save Comparison File")
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(.green.opacity(0.26))
                                .foregroundStyle(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        
                        if let exportedURL {
                            ShareLink("Share Saved Comparison", item: exportedURL)
                                .foregroundStyle(QuantumTheme.accent)
                        }
                        
                        if !appState.replayNarration.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Replay With Narration")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                Text(appState.replayNarration[appState.replayIndex].title)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(QuantumTheme.accent)
                                Text(appState.replayNarration[appState.replayIndex].caption)
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.85))
                                Button("Next Narration Step") {
                                    appState.advanceReplayNarration()
                                }
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(QuantumTheme.accent)
                                Button(appState.isReplayPlaying ? "Narration Playing..." : "Play Narration") {
                                    appState.playReplayNarration()
                                }
                                .disabled(appState.isReplayPlaying)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(QuantumTheme.accent)
                            }
                            .padding()
                            .background(.white.opacity(0.08))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        
                        if !appState.decisionTimeline.isEmpty {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Decision Log Timeline")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                ForEach(appState.decisionTimeline.prefix(6)) { entry in
                                    Text("• [\(timeString(entry.timestamp))] \(entry.action) (\(entry.missionStep)) — \(entry.rationale)")
                                        .font(.caption)
                                        .foregroundStyle(.white.opacity(0.85))
                                }
                            }
                            .padding()
                            .background(.white.opacity(0.08))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }

                VStack(spacing: 16) {
                    Button {
                        appState.telemetry.logButtonClick(screen: "Results", button: "RunAgain")
                        appState.engine.reset()
                        appState.transmissionStartTime = Date()
                        appState.engine.startTransmission()
                        appState.appendMissionFeed("Simulation restarted.")
                        appState.navigationPath = [appState.beginnerGuidedMode ? .stationSelection : .photonTransmission]
                    } label: {
                        Text(appState.beginnerGuidedMode ? "Start New Guided Mission" : "Run Again")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                QuantumTheme.accentButtonGradient
                            )
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    
                    if !appState.beginnerGuidedMode {
                        Button {
                            appState.telemetry.logButtonClick(screen: "Results", button: "ChangeStations")
                            appState.engine.reset()
                            appState.navigationPath = [.stationSelection]
                        } label: {
                            Text("Change Stations")
                                .fontWeight(.medium)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(.white.opacity(0.1))
                                .foregroundStyle(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }

                }
                
                Spacer(minLength: 40)
            }
            .padding(24)
        }
        .background(spaceGradient)
        .navigationTitle("Results")
        .navigationBarBackButtonHidden(true)
        .onAppear {
            appState.telemetry.enterScreen("Results")
        }
        .onDisappear {
            appState.telemetry.leaveScreen("Results")
        }
    }
    
    private func resultRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(.white.opacity(0.8))
            Spacer()
            Text(value)
                .font(.headline)
                .foregroundStyle(.white)
        }
    }
    
    private func timeString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .medium
        formatter.dateStyle = .none
        return formatter.string(from: date)
    }
    
    private var spaceGradient: some View {
        QuantumTheme.spaceGradient
            .ignoresSafeArea()
    }
    
    private var beginnerSummaryCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Mission Outcome")
                .font(.headline)
                .foregroundStyle(.white)
            Text(beginnerHeadlineInsight)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(QuantumTheme.accent)
            resultRow("Mission Grade", appState.missionGradeLetter)
            Text("Recommended action: \(appState.sopRecommendation)")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.9))
            Button {
                exportedURL = appState.exportAttemptsComparisonFile()
            } label: {
                Text("Export Mission Report")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.green.opacity(0.26))
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            if let exportedURL {
                ShareLink("Share Exported Report", item: exportedURL)
                    .foregroundStyle(QuantumTheme.accent)
            }
        }
        .padding()
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private var beginnerHeadlineInsight: String {
        guard let eve = appState.eveAttempt, let clean = appState.cleanAttempt else {
            return engine.isKeySecure
                ? "Secure key established and message encrypted successfully."
                : "Key was not secure. Retry the guided mission."
        }
        let drop = eve.qber - clean.qber
        if drop > 0 {
            return "Clean recovery reduced QBER by \(String(format: "%.1f", drop))% versus Eve attack."
        }
        return "Clean recovery did not improve QBER in this run. Check channel conditions and retry."
    }
}
