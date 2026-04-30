//
//  NetworkAnalyticsView.swift
//  QuantumLink
//

import SwiftUI

struct NetworkAnalyticsView: View {
    @Bindable var appState: AppState
    let engine: QKDEngine
    @State private var exportJSONURL: URL?
    @State private var exportCSVURL: URL?
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Text("Network Analytics")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)
                
                // Simple stat cards
                VStack(spacing: 16) {
                    analyticsCard(
                        title: "Transmission Success Rate",
                        value: engine.totalCompared > 0 ? "\(Int((1 - Double(engine.errorCount) / Double(engine.totalCompared)) * 100))%" : "—",
                        icon: "chart.line.uptrend.xyaxis"
                    )
                    analyticsCard(
                        title: "Photon Loss",
                        value: "\(max(0, engine.photonSent - engine.photonReceived))",
                        icon: "minus.circle"
                    )
                    analyticsCard(
                        title: "QBER",
                        value: String(format: "%.1f%%", engine.qber),
                        icon: "percent",
                        color: engine.qber < 5 ? .green : (engine.qber < 11 ? .yellow : .red)
                    )
                    analyticsCard(
                        title: "Key Length Generated",
                        value: "\(engine.siftedKey.count) bits",
                        icon: "number"
                    )
                }
                
                qberAttributionPanel
                
                if appState.eveAttempt != nil && appState.cleanAttempt != nil {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Mission Evaluation")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                        Text("Grade: \(appState.missionGradeLetter)")
                            .font(.headline)
                            .foregroundStyle(.green)
                        Text("Badges: \(appState.missionBadges.isEmpty ? "None" : appState.missionBadges.joined(separator: ", "))")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.85))
                        if let delta = appState.qberDeltaText {
                            Text(delta)
                                .font(.caption2)
                                .foregroundStyle(QuantumTheme.accent)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.green.opacity(0.14))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                
                if !appState.simplifiedJourneyEnabled {
                    VStack(spacing: 16) {
                        analyticsCard(
                            title: "Total Simulations Run",
                            value: "\(appState.telemetry.simulations.count)",
                            icon: "number.square"
                        )
                        analyticsCard(
                            title: "Average Key Length",
                            value: String(format: "%.0f bits", appState.telemetry.averageKeyLength),
                            icon: "key"
                        )
                        analyticsCard(
                            title: "Average QBER",
                            value: String(format: "%.2f%%", appState.telemetry.averageQBER),
                            icon: "waveform.badge.exclamationmark",
                            color: appState.telemetry.averageQBER < 5 ? .green : (appState.telemetry.averageQBER < 11 ? .yellow : .red)
                        )
                        analyticsCard(
                            title: "Attack Detection Rate",
                            value: String(format: "%.1f%%", appState.telemetry.attackDetectionRate),
                            icon: "eye.trianglebadge.exclamationmark"
                        )
                        analyticsCard(
                            title: "Tutorial Completed / Skipped",
                            value: "\(appState.telemetry.tutorialCompletedCount) / \(appState.telemetry.tutorialSkippedCount)",
                            icon: "graduationcap"
                        )
                    }
                    
                    VStack(alignment: .leading, spacing: 10) {
                        Text("AI Pattern Insight")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                        Text(aiTip)
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.85))
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Most Used Features")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                        if appState.telemetry.mostUsedFeatures.isEmpty {
                            Text("No usage events yet.")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.75))
                        } else {
                            ForEach(Array(appState.telemetry.mostUsedFeatures.prefix(4).enumerated()), id: \.offset) { _, item in
                                Text("• \(item.0): \(item.1)")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.85))
                            }
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    VStack(spacing: 12) {
                        Button {
                            appState.telemetry.logButtonClick(screen: "Analytics", button: "OpenResearchReport")
                            appState.navigate(to: .researchReport)
                        } label: {
                            Text("Open Research Report")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(QuantumTheme.accent.opacity(0.25))
                                .foregroundStyle(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        
                        Button {
                            exportJSONURL = appState.telemetry.exportJSON()
                            appState.telemetry.logButtonClick(screen: "Analytics", button: "ExportJSON")
                        } label: {
                            Text("Export Dataset (JSON)")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(.white.opacity(0.12))
                                .foregroundStyle(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        
                        Button {
                            exportCSVURL = appState.telemetry.exportCSV()
                            appState.telemetry.logButtonClick(screen: "Analytics", button: "ExportCSV")
                        } label: {
                            Text("Export Dataset (CSV)")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(.white.opacity(0.12))
                                .foregroundStyle(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        
                        if let exportJSONURL {
                            ShareLink("Share JSON File", item: exportJSONURL)
                                .foregroundStyle(QuantumTheme.accent)
                        }
                        if let exportCSVURL {
                            ShareLink("Share CSV File", item: exportCSVURL)
                                .foregroundStyle(QuantumTheme.accent)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Global Quantum Simulation Map (Prototype)")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                        Text("Simulations on this device: \(appState.telemetry.simulations.count)")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.85))
                        Text("Avg QBER across runs: \(String(format: "%.2f", appState.telemetry.averageQBER))%")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.85))
                        Text("Most used route: \(appState.aliceStationName) ↔ \(appState.bobStationName)")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.85))
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                
                if engine.qber < 11 {
                    HStack {
                        Image(systemName: "checkmark.shield.fill")
                            .foregroundStyle(.green)
                        Text("Secure Link Established")
                            .fontWeight(.medium)
                            .foregroundStyle(.green)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(.green.opacity(0.2))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                
                Button {
                    appState.telemetry.logButtonClick(screen: "Analytics", button: "ViewResults")
                    appState.completeSimulation()
                    appState.navigate(to: .results)
                } label: {
                    Text("View Simulation Results")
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
        .cyberpunkTheme(intensity: 0.85)
        .navigationTitle("Analytics")
        .onAppear {
            appState.telemetry.enterScreen("Analytics")
            if appState.missionStoryModeEnabled {
                appState.setMissionStep(.completed)
                appState.appendMissionFeed("Mission Story completed. Analytics reviewed.")
            }
        }
        .onDisappear {
            appState.telemetry.leaveScreen("Analytics")
        }
    }
    
    private var aiTip: String {
        let highNoiseRuns = appState.telemetry.simulations.filter { $0.noiseLevel > 0.03 }
        if !highNoiseRuns.isEmpty {
            let insecure = highNoiseRuns.filter { $0.qber > 11 }.count
            let ratio = Double(insecure) / Double(highNoiseRuns.count) * 100
            return "Runs with higher noise frequently fail key security. In your data, \(String(format: "%.0f", ratio))% of high-noise runs exceeded safe QBER."
        }
        return "Tip: try increasing atmospheric noise above 3% and compare QBER trends."
    }
    
    private func analyticsCard(title: String, value: String, icon: String, color: Color = QuantumTheme.accent) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
                .frame(width: 36)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
                Text(value)
                    .font(.headline)
                    .foregroundStyle(.white)
            }
            Spacer()
        }
        .padding()
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private var qberAttributionPanel: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("QBER Attribution Panel")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
            ForEach(appState.qberAttributionItems) { item in
                VStack(alignment: .leading, spacing: 3) {
                    HStack {
                        Text(item.title)
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.85))
                        Spacer()
                        Text("\(Int(item.score))")
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(QuantumTheme.accent)
                    }
                    ProgressView(value: min(100, max(0, item.score)), total: 100)
                        .tint(QuantumTheme.accent)
                    Text(item.detail)
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.72))
                }
            }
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
