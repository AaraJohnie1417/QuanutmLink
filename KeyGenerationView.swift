//
//  KeyGenerationView.swift
//  QuantumLink
//

import SwiftUI

struct KeyGenerationView: View {
    @Bindable var appState: AppState
    @State private var revealedCount = 0
    let engine: QKDEngine
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Text("Key Generation")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)
                
                VStack(alignment: .leading, spacing: 10) {
                    Text("What this screen teaches")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text("1) Raw Key includes all received bits.\n2) Filtered Key keeps only matching bases.\n3) Check Key Strength and QBER rule: secure only if QBER < 11%.")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.85))
                    Text("Next action: If key is secure, open \"Send a Message Securely\". If compromised, run eavesdropper simulation.")
                        .font(.caption2)
                        .foregroundStyle(QuantumTheme.accent)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(QuantumTheme.accent.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                // Raw Key
                VStack(alignment: .leading, spacing: 8) {
                    Text("Raw Key")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.6))
                    Text(engine.rawKey)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.8))
                        .lineLimit(2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                // Filtered Key (animated)
                VStack(alignment: .leading, spacing: 8) {
                    Text("Filtered Key")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.6))
                    Text(String(engine.siftedKey.prefix(revealedCount)))
                        .font(.system(size: 14, design: .monospaced))
                        .foregroundStyle(.green)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                // Key strength
                HStack {
                    Image(systemName: engine.isKeySecure ? "lock.shield.fill" : "exclamationmark.shield.fill")
                        .foregroundStyle(engine.isKeySecure ? .green : .red)
                    Text("Key Strength: \(engine.isKeySecure ? "Secure" : "Compromised")")
                        .font(.headline)
                        .foregroundStyle(engine.isKeySecure ? .green : .red)
                }
                
                Text(engine.isKeySecure
                     ? "Interpretation: The sifted key can be used for encryption."
                     : "Interpretation: Error rate is too high. Discard this key and generate a new run.")
                    .font(.caption)
                    .foregroundStyle(engine.isKeySecure ? .green.opacity(0.9) : .red.opacity(0.9))
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                Button {
                    appState.telemetry.logButtonClick(screen: "KeyGeneration", button: "OpenEavesdropper")
                    if appState.missionStoryModeEnabled {
                        appState.setMissionStep(.eavesdropperDetection)
                    }
                    appState.navigate(to: .eavesdropper)
                } label: {
                    Text("Eavesdropper Simulation")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            QuantumTheme.accentButtonGradient
                        )
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                
                if !appState.simplifiedJourneyEnabled {
                    Button {
                        appState.telemetry.logButtonClick(screen: "KeyGeneration", button: "OpenSecureMessage")
                        if appState.missionStoryModeEnabled {
                            appState.setMissionStep(.secureMessaging)
                        }
                        appState.navigate(to: .secureMessage)
                    } label: {
                        Text("Send a Message Securely ✉️")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.white.opacity(0.14))
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }
                
                Button("Explain This Step") {
                    appState.telemetry.logButtonClick(screen: "KeyGeneration", button: "ExplainStep")
                    appState.notifyAssistant("Alice and Bob keep only bits measured in matching bases. Those sifted bits form the shared secret key.")
                }
                .font(.caption)
                .foregroundStyle(QuantumTheme.accent)
                
                Spacer(minLength: 40)
            }
            .padding(24)
        }
        .background(spaceGradient)
        .cyberpunkTheme(intensity: 0.95)
        .navigationTitle("Key Generation")
        .overlay(alignment: .bottom) {
            if appState.showWalkthrough && appState.walkthroughStep == .reviewKey {
                GuidedWalkthroughOverlay(
                    step: appState.walkthroughStep,
                    onNext: { appState.advanceWalkthrough() },
                    onDismiss: { appState.dismissWalkthrough() }
                )
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }
        }
        .onAppear {
            appState.telemetry.enterScreen("KeyGeneration")
            animateKeyReveal()
            appState.appendMissionFeed("Secure key generated.")
            if engine.isKeySecure {
                appState.unlock(.firstSecureKey)
            }
            if engine.qber < 3, engine.totalCompared > 0 {
                appState.unlock(.lowQber)
            }
        }
        .onDisappear {
            appState.telemetry.leaveScreen("KeyGeneration")
        }
    }
    
    private func animateKeyReveal() {
        let total = engine.siftedKey.count
        guard total > 0 else { return }
        for i in 1...total {
            let count = i
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(count) * 0.05) {
                revealedCount = min(count, total)
            }
        }
    }
    
    private var spaceGradient: some View {
        QuantumTheme.spaceGradient
            .ignoresSafeArea()
    }
}
