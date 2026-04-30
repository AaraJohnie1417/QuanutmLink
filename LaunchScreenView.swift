//
//  LaunchScreenView.swift
//  QuantumLink
//

import SwiftUI

struct LaunchScreenView: View {
    @Bindable var appState: AppState
    @State private var orbitRotation: Double = 0
    @State private var photonOpacity: Double = 0.3
    
    var body: some View {
        ZStack {
            // Space background
            LinearGradient(
                colors: QuantumTheme.spaceGradientColors,
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // Stars
            ForEach(0..<30, id: \.self) { i in
                Circle()
                    .fill(.white)
                    .frame(width: CGFloat.random(in: 1...2), height: CGFloat.random(in: 1...2))
                    .position(
                        x: CGFloat.random(in: 0...400),
                        y: CGFloat.random(in: 0...900)
                    )
                    .opacity(Double.random(in: 0.3...0.8))
            }
            
            VStack(spacing: 40) {
                Spacer()
                
                // Earth
                ZStack {
                    Image(systemName: "globe.americas.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [QuantumTheme.accentDeep.opacity(0.9), QuantumTheme.accent.opacity(0.55)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    // Satellite orbit
                    Circle()
                        .stroke(QuantumTheme.accent.opacity(0.4), lineWidth: 1)
                        .frame(width: 140, height: 140)
                        .rotationEffect(.degrees(orbitRotation))
                    
                    Image(systemName: "satellite.antenna")
                        .font(.system(size: 24))
                        .foregroundStyle(QuantumTheme.accent)
                        .offset(x: 70)
                        .rotationEffect(.degrees(orbitRotation))
                }
                .padding(.bottom, 20)
                
                // Photon beam effect
                HStack(spacing: 4) {
                    ForEach(0..<5, id: \.self) { _ in
                        Circle()
                            .fill(QuantumTheme.accent.opacity(photonOpacity))
                            .frame(width: 6, height: 6)
                    }
                }
                
                VStack(spacing: 8) {
                    Text("QuantumLink")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text("Satellite Quantum Key Distribution Simulator")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                }
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("Learn by doing — like a course path")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text("Nine short lessons in order: setup → satellite link → photons → bases → key safety → Eve → secure message → analytics → mission report. Each screen tells you what you’re practicing.")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.88))
                    LearningJourneyStripView(currentStep: .launchSetup)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .padding(.horizontal, 32)
                
                Spacer()
                
                VStack(spacing: 16) {
                    Button {
                        appState.telemetry.logButtonClick(screen: "Launch", button: "StartSimplifiedMission")
                        appState.startSimplifiedJourney()
                    } label: {
                        Text("Start Simplified Mission")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                QuantumTheme.accentButtonGradient
                            )
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    
                    Button {
                        appState.telemetry.logButtonClick(screen: "Launch", button: "StartFullExperience")
                        appState.startFullExperience()
                    } label: {
                        Text("Explore Full Experience")
                            .fontWeight(.medium)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.white.opacity(0.08))
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    
                    Button {
                        appState.telemetry.logButtonClick(screen: "Launch", button: "LearnQKD")
                        appState.hasLaunched = true
                        appState.navigationPath = []
                        appState.showLearningSheet = true
                    } label: {
                        Text("Concept primer (QKD basics)")
                            .fontWeight(.medium)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.white.opacity(0.1))
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 60)
            }
        }
        .cyberpunkTheme(intensity: 0.8)
        .onAppear {
            appState.telemetry.enterScreen("Launch")
            withAnimation(.linear(duration: 8).repeatForever(autoreverses: false)) {
                orbitRotation = 360
            }
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                photonOpacity = 0.8
            }
        }
        .onDisappear {
            appState.telemetry.leaveScreen("Launch")
        }
    }
}
