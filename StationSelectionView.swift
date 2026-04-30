//
//  StationSelectionView.swift
//  QuantumLink
//

import SwiftUI

struct StationSelectionView: View {
    @Bindable var appState: AppState
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Text("Select Ground Stations")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)
                
                if let challenge = appState.activeChallenge {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "flag.checkered")
                                .foregroundStyle(.yellow)
                            Text("Challenge active")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.white)
                            Spacer()
                            Button("End") {
                                appState.activeChallenge = nil
                            }
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(QuantumTheme.accent)
                        }
                        Text(challenge.description)
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.88))
                        Text("Confirm your stations and run the full QKD flow to complete the goals on the Challenges screen.")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.65))
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.yellow.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(.yellow.opacity(0.35), lineWidth: 1)
                    )
                }
                
                if appState.beginnerGuidedMode {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("What you do")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                        Text("Pick one station for Alice and one for Bob, then tap Confirm Link.")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.85))
                        Text("Why it matters")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                        Text("These two stations are the endpoints for your secure quantum key mission.")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.85))
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(QuantumTheme.accent.opacity(0.14))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                } else {
                    Text("Choose Alice and Bob's ground station locations")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.7))
                }
                
                // Station list
                VStack(spacing: 12) {
                    ForEach(appState.stations) { station in
                        stationRow(station)
                    }
                }
                
                // Selection summary
                HStack(spacing: 24) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Alice")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.6))
                        Text(appState.aliceStation?.name ?? "—")
                            .font(.headline)
                            .foregroundStyle(QuantumTheme.accent)
                    }
                    Image(systemName: "arrow.left.arrow.right")
                        .foregroundStyle(.white.opacity(0.5))
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Bob")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.6))
                        Text(appState.bobStation?.name ?? "—")
                            .font(.headline)
                            .foregroundStyle(QuantumTheme.accent)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                // Route visualization
                if let alice = appState.aliceStation, let bob = appState.bobStation {
                    HStack(spacing: 12) {
                        Text(alice.name)
                            .font(.caption)
                            .foregroundStyle(.green)
                        Image(systemName: "arrow.right")
                            .font(.caption)
                            .foregroundStyle(QuantumTheme.accent)
                        Image(systemName: "satellite.antenna")
                            .foregroundStyle(QuantumTheme.accent)
                        Image(systemName: "arrow.right")
                            .font(.caption)
                            .foregroundStyle(QuantumTheme.accent)
                        Text(bob.name)
                            .font(.caption)
                            .foregroundStyle(.green)
                    }
                }
                
                Button {
                    appState.telemetry.logButtonClick(screen: "StationSelection", button: "ConfirmLink")
                    appState.logDecision("Stations selected", rationale: "Selected mission endpoints before transmission.")
                    if appState.missionStoryModeEnabled {
                        appState.setMissionStep(.satellitePass)
                    }
                    appState.navigate(to: .satellitePass)
                    appState.appendMissionFeed("Ground stations linked: \(appState.aliceStationName) → satellite → \(appState.bobStationName).")
                } label: {
                    Text("Confirm Link")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            (appState.aliceStation != nil && appState.bobStation != nil && appState.aliceStation != appState.bobStation)
                                ? QuantumTheme.accentButtonGradient
                                : LinearGradient(colors: [.gray, .gray], startPoint: .leading, endPoint: .trailing)
                        )
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .disabled(appState.aliceStation == nil || appState.bobStation == nil || appState.aliceStation == appState.bobStation)
            }
            .padding(24)
        }
        .background(spaceGradient)
        .cyberpunkTheme(intensity: 0.9)
        .navigationTitle("Stations")
        .onAppear {
            appState.telemetry.enterScreen("StationSelection")
            if appState.aliceStation == nil { appState.aliceStation = appState.stations[0] }
            if appState.bobStation == nil { appState.bobStation = appState.stations[1] }
        }
        .onDisappear {
            appState.telemetry.leaveScreen("StationSelection")
        }
        .toolbar {
            if !appState.beginnerGuidedMode {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Explain This Step") {
                        appState.telemetry.logButtonClick(screen: "StationSelection", button: "ExplainStep")
                        appState.notifyAssistant("Alice and Bob are chosen as endpoints. The satellite relays quantum photons between these stations.")
                    }
                    .font(.caption)
                    .foregroundStyle(QuantumTheme.accent)
                }
            }
        }
    }
    
    private func stationRow(_ station: GroundStation) -> some View {
        HStack {
            Image(systemName: station.icon)
                .foregroundStyle(QuantumTheme.accent)
                .frame(width: 32)
            Text(station.name)
                .foregroundStyle(.white)
            Spacer()
            HStack(spacing: 16) {
                Button {
                    appState.aliceStation = station
                } label: {
                    Text("Alice")
                        .font(.caption)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(appState.aliceStation == station ? QuantumTheme.accent : Color.white.opacity(0.2))
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                }
                Button {
                    appState.bobStation = station
                } label: {
                    Text("Bob")
                        .font(.caption)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(appState.bobStation == station ? QuantumTheme.accent : Color.white.opacity(0.2))
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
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
