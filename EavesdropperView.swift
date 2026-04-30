//
//  EavesdropperView.swift
//  QuantumLink
//

import SwiftUI

struct EavesdropperView: View {
    @Bindable var appState: AppState
    @State private var initialQber: Double = 0
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Text("Eavesdropper Simulation")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Quick Assistant")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text("This screen teaches why Eve is dangerous. You will launch the actual attack process on a dedicated screen where the simulation runs step-by-step and shows QBER impact.")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.85))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(QuantumTheme.accent.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                Text("Simulate Eve's interception to see how it disturbs the quantum channel")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                
                VStack(alignment: .leading, spacing: 10) {
                    Text("How to use this screen")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text("1) Baseline: observe secure QBER without Eve.\n2) Tap \"Simulate Eve Attack\".\n3) Compare QBER before vs after attack.\n4) If QBER crosses 11%, the key must be discarded.")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.85))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(.red.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("When you tap \"Simulate Eve Attack\"")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text("1) App captures baseline QBER.\n2) Eve interception is enabled for Attempt 1.\n3) New transmission runs with disturbance.\n4) Then Attempt 2 runs with Eve disabled and QBER reset.\n5) You can compare both attempts and save the report.")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.85))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                Button {
                    appState.telemetry.logButtonClick(screen: "Eavesdropper", button: "SimulateEveAttack")
                    appState.logDecision("Enabled Eve attack flow", rationale: "Learner chose interception simulation to evaluate defense robustness.")
                    appState.navigate(to: .eveAttackProcess)
                } label: {
                    HStack {
                        Image(systemName: "eye.fill")
                        Text(appState.simplifiedJourneyEnabled ? "Run Eve Attack" : "Simulate Eve Attack (Open Process Screen)")
                    }
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.red.opacity(0.3))
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                
                MentorBubble(
                    title: "Qubit Mentor",
                    text: "If error rate exceeds 11%, the key becomes insecure and should be discarded."
                )
                
                if !appState.simplifiedJourneyEnabled {
                    Button {
                        appState.telemetry.logButtonClick(screen: "Eavesdropper", button: "ViewAnalytics")
                        appState.navigate(to: .analytics)
                    } label: {
                        Text("View Network Analytics")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                QuantumTheme.accentButtonGradient
                            )
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }
                
                Spacer(minLength: 40)
            }
            .padding(24)
        }
        .background(spaceGradient)
        .cyberpunkTheme(intensity: 1.1)
        .navigationTitle("Eavesdropper")
        .overlay(alignment: .bottom) {
            if appState.showWalkthrough && appState.walkthroughStep == .testEavesdropper {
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
            appState.telemetry.enterScreen("Eavesdropper")
            initialQber = appState.engine.qber
        }
        .onDisappear {
            appState.telemetry.leaveScreen("Eavesdropper")
        }
    }
    
    private var spaceGradient: some View {
        QuantumTheme.spaceGradient
            .ignoresSafeArea()
    }
}
