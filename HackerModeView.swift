//
//  HackerModeView.swift
//  QuantumLink
//
//  Play as Eve — intercept, measure, forward photons
//

import SwiftUI

struct HackerModeView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var appState: AppState
    @State private var interceptCount = 0
    @State private var showResult = false
    @State private var resultQber: Double = 0
    @State private var photonInterception = true
    @State private var noiseInjection = false
    @State private var detectorBlinding = false
    
    var body: some View {
        ScrollView {
                VStack(spacing: 24) {
                    Text("Play as Eve — the attacker")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.white)
                    
                    Text("Use your tools to intercept photons. Each interception disturbs the quantum channel and raises QBER.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                    
                    // Eve's tools
                    VStack(spacing: 16) {
                        hackerTool(
                            icon: "eye.fill",
                            title: "Intercept Photon",
                            desc: "Catch a photon in transit"
                        )
                        hackerTool(
                            icon: "waveform.path.ecg",
                            title: "Measure Polarization",
                            desc: "Collapse quantum state"
                        )
                        hackerTool(
                            icon: "arrow.right",
                            title: "Forward Photon",
                            desc: "Send (disturbed) to Bob"
                        )
                    }
                    
                    Text("Quantum disturbance detected — QBER rises")
                        .font(.caption)
                        .foregroundStyle(.red.opacity(0.9))
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Quantum Attack Mode")
                            .font(.headline)
                            .foregroundStyle(.white)
                        Toggle("Photon interception", isOn: $photonInterception)
                        Toggle("Noise injection", isOn: $noiseInjection)
                        Toggle("Detector blinding", isOn: $detectorBlinding)
                    }
                    .tint(.red)
                    .padding()
                    .background(.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    Divider()
                        .background(.white.opacity(0.3))
                    
                    if showResult {
                        VStack(spacing: 12) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.largeTitle)
                                .foregroundStyle(.red)
                            Text("QBER: \(String(format: "%.1f", resultQber))%")
                                .font(.title2.weight(.bold))
                                .foregroundStyle(.red)
                            Text("Your interceptions were detected!")
                                .foregroundStyle(.white.opacity(0.9))
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(.red.opacity(0.2))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    
                    Button {
                        appState.engine.eveEnabled = photonInterception
                        appState.engine.noiseInjectionEnabled = noiseInjection
                        appState.engine.detectorBlindingEnabled = detectorBlinding
                        appState.engine.reset()
                        appState.engine.eveEnabled = photonInterception
                        appState.engine.noiseInjectionEnabled = noiseInjection
                        appState.engine.detectorBlindingEnabled = detectorBlinding
                        appState.engine.startTransmission()
                        showResult = false
                        Task {
                            for _ in 0..<40 {
                                try? await Task.sleep(nanoseconds: 250_000_000)
                                await MainActor.run {
                                    if appState.engine.transmissionPhase == .complete {
                                        resultQber = appState.engine.qber
                                        showResult = true
                                        return
                                    }
                                }
                            }
                            await MainActor.run {
                                resultQber = appState.engine.qber
                                showResult = true
                            }
                        }
                    } label: {
                        Label("Run Attack Simulation", systemImage: "play.fill")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.red.opacity(0.4))
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    
                    if showResult, resultQber > 11 {
                        Text("Detector anomaly detected • Security protocol activated • Key exchange aborted")
                            .font(.caption)
                            .foregroundStyle(.red.opacity(0.9))
                            .multilineTextAlignment(.center)
                    }
                    
                    Spacer(minLength: 40)
                }
                .padding(24)
            }
            .background(spaceGradient)
            .navigationTitle("Hacker Mode")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(QuantumTheme.accent)
                }
            }
    }
    
    private func hackerTool(icon: String, title: String, desc: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.red)
                .frame(width: 40)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.white)
                Text(desc)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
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
