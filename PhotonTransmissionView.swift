//
//  PhotonTransmissionView.swift
//  QuantumLink
//

import SwiftUI

struct PhotonTransmissionView: View {
    @Bindable var appState: AppState
    @State private var selectedPhoton: PhotonPacket?
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Text("Photon Transmission")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(appState.beginnerGuidedMode ? "What you do" : "Quick Assistance")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text(appState.beginnerGuidedMode
                         ? "Watch the QBER gauge while photons move. Lower QBER is safer. When transmission ends, continue."
                         : "This screen shows live photon travel from Alice to Bob via satellite. Watch the live QBER gauge: lower values mean cleaner transmission, while higher values indicate noise or possible interception. When transmission completes, continue to Basis Selection to keep only matching-basis bits.")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.85))
                    if appState.beginnerGuidedMode {
                        Text("Why it matters: if QBER goes too high (around 11%+), the key may be unsafe.")
                            .font(.caption2)
                            .foregroundStyle(QuantumTheme.accent)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(QuantumTheme.accent.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 12))

                Text("Protocol Selected: \(appState.engine.selectedProtocol.rawValue)")
                    .font(.caption)
                    .foregroundStyle(QuantumTheme.accent)
                Text(appState.engine.protocolDescription)
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.75))
                
                // Visual: Alice → photons → Bob
                HStack(spacing: 12) {
                    stationLabel(appState.aliceStationName)
                    photonStream
                    stationLabel(appState.bobStationName)
                }
                .padding()
                
                if !appState.beginnerGuidedMode {
                    bitTransferVisualizer
                    polarizationVisualizer
                    entanglementDistributionPanel
                }
                
                // QBER Live Gauge
                QBERLiveGaugeView(
                    qber: appState.engine.transmissionPhase == .complete
                        ? appState.engine.qber
                        : appState.engine.liveQber,
                    isLive: appState.engine.transmissionPhase != .complete && appState.engine.isTransmitting
                )
                
                qberAttributionPanel
                
                // Stats panel
                VStack(spacing: 16) {
                    statRow("Photon Sent", "\(appState.engine.photonSent)")
                    statRow("Photon Received", "\(appState.engine.photonReceived)")
                    statRow("Live QBER", String(format: "%.1f%%", appState.engine.liveQber))
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 12))

                if !appState.beginnerGuidedMode {
                    SignalAnalysisPanel(engine: appState.engine)
                    missionDashboardPanel
                    
                    MentorBubble(
                        title: "Dr. Photon",
                        text: "Tip: if error rate exceeds 11%, the generated key is considered insecure."
                    )
                }
                
                // Auto-advance when complete
                if appState.engine.transmissionPhase == .complete {
                    Button {
                        appState.telemetry.logButtonClick(screen: "PhotonTransmission", button: "ContinueBasisSelection")
                        if appState.missionStoryModeEnabled {
                            appState.setMissionStep(.basisReconciliation)
                        }
                        appState.navigate(to: .basisSelection)
                        appState.appendMissionFeed("Matching bases detected. Moving to basis selection.")
                    } label: {
                        Text("Continue to Basis Selection")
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
                
                if !appState.beginnerGuidedMode {
                    Button("Explain This Step") {
                        appState.telemetry.logButtonClick(screen: "PhotonTransmission", button: "ExplainStep")
                        appState.notifyAssistant("Photons carry encoded states from Alice through the satellite to Bob. Live QBER estimates error/eavesdropping risk during transit.")
                    }
                    .font(.caption)
                    .foregroundStyle(QuantumTheme.accent)
                }
                
                Spacer(minLength: 40)
            }
            .padding(24)
        }
        .background(spaceGradient)
        .cyberpunkTheme(intensity: 1.0)
        .navigationTitle("Photon Stream")
        .onAppear {
            appState.telemetry.enterScreen("PhotonTransmission")
            appState.appendMissionFeed("Photon transmission started.")
            if appState.showWalkthrough && appState.walkthroughStep == .watchPhotons {
                appState.advanceWalkthrough()
            }
        }
        .onDisappear {
            appState.telemetry.leaveScreen("PhotonTransmission")
        }
        .sheet(item: $selectedPhoton) { photon in
            PhotonInspectorView(photon: photon)
        }
    }
    
    private func stationLabel(_ name: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: "antenna.radiowaves.left.and.right")
                .font(.title2)
                .foregroundStyle(.green)
            Text(name)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.9))
        }
        .frame(width: 70)
    }
    
    private var photonStream: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(.white.opacity(0.1))
                    .frame(height: 44)
                
                Image(systemName: "satellite.antenna")
                    .font(.caption)
                    .foregroundStyle(QuantumTheme.accent)
                    .position(x: geo.size.width / 2, y: 22)
                
                ForEach(appState.engine.photons) { photon in
                    Text(photon.polarization.rawValue)
                        .font(.system(size: 18, weight: .bold, design: .monospaced))
                        .foregroundStyle(photon.isIntercepted ? .red : QuantumTheme.accent)
                        .position(x: geo.size.width * photon.position, y: 22)
                        .onTapGesture { selectedPhoton = photon }
                }
            }
        }
        .frame(height: 50)
    }
    
    private var bitTransferVisualizer: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Interactive Bit Transfer")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
            HStack {
                Text(String(appState.engine.rawKey.prefix(8)).padding(toLength: 8, withPad: "0", startingAt: 0))
                    .font(.system(.caption, design: .monospaced))
                    .foregroundStyle(QuantumTheme.accent)
                Spacer()
                Text("↓ photons ↓")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.7))
                Spacer()
                Text(String(appState.engine.rawKey.prefix(8)).padding(toLength: 8, withPad: "0", startingAt: 0))
                    .font(.system(.caption, design: .monospaced))
                    .foregroundStyle(.green)
            }
        }
        .padding()
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var polarizationVisualizer: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Photon Polarization Visualizer")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
            HStack(spacing: 14) {
                polarizationItem("↕", "Vertical")
                polarizationItem("↔", "Horizontal")
                polarizationItem("↗", "Diagonal")
            }
        }
        .padding()
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func polarizationItem(_ glyph: String, _ label: String) -> some View {
        VStack(spacing: 3) {
            Text(glyph).font(.title3).foregroundStyle(QuantumTheme.accent)
            Text(label).font(.caption2).foregroundStyle(.white.opacity(0.8))
        }
        .frame(maxWidth: .infinity)
    }

    private var entanglementDistributionPanel: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Satellite Entanglement Distribution")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
            HStack(spacing: 10) {
                distributionCol("Satellite", "🛰")
                VStack(spacing: 2) {
                    Text("↓").foregroundStyle(QuantumTheme.accent)
                    Text("↓").foregroundStyle(QuantumTheme.accent)
                }
                distributionCol("Photon A", "| / — \\")
                distributionCol("Photon B", "| / — \\")
                distributionCol("Alice/Bob", "Key")
            }
            HStack {
                statChip("Pairs", "\(appState.engine.entangledPairsGenerated)")
                statChip("Matching", "\(appState.engine.matchingBasesCount)")
                statChip("Secure Bits", "\(appState.engine.secureKeyBitsGenerated)")
            }
        }
        .padding()
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var missionDashboardPanel: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Quantum Dashboard")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
            statRow("Photon Rate", "\(Int(Double(appState.engine.photonCount) * appState.engine.communicationSpeedFactor * 12)) photons/s")
            statRow("Error Rate", String(format: "%.1f%%", appState.engine.liveQber))
            let loss = max(0, appState.engine.photonCount - appState.engine.liveArrivedCount)
            let lossPct = appState.engine.photonCount > 0 ? Double(loss) / Double(appState.engine.photonCount) * 100 : 0
            statRow("Channel Loss", String(format: "%.1f%%", lossPct))
            let keyRate = appState.engine.liveArrivedCount > 0 ? Double(appState.engine.matchingBasesCount) / Double(appState.engine.liveArrivedCount) * 100 : 0
            statRow("Secure Key Rate", String(format: "%.1f bits/s", keyRate))
        }
        .padding()
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var qberAttributionPanel: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(appState.beginnerGuidedMode ? "Why QBER changed" : "QBER Attribution")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
            ForEach(appState.beginnerGuidedMode ? Array(appState.qberAttributionItems.prefix(2)) : appState.qberAttributionItems) { item in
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
                        .foregroundStyle(.white.opacity(0.7))
                }
            }
        }
        .padding()
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func distributionCol(_ title: String, _ value: String) -> some View {
        VStack(spacing: 2) {
            Text(title).font(.caption2).foregroundStyle(.white.opacity(0.75))
            Text(value).font(.caption2).foregroundStyle(QuantumTheme.accent)
        }
        .frame(maxWidth: .infinity)
    }

    private func statChip(_ title: String, _ value: String) -> some View {
        VStack(spacing: 2) {
            Text(title).font(.caption2).foregroundStyle(.white.opacity(0.7))
            Text(value).font(.caption.bold()).foregroundStyle(QuantumTheme.accent)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
    
    private func statRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(.white.opacity(0.8))
            Spacer()
            Text(value)
                .font(.system(.body, design: .monospaced))
                .foregroundStyle(QuantumTheme.accent)
        }
    }
    
    private var spaceGradient: some View {
        QuantumTheme.spaceGradient
            .ignoresSafeArea()
    }
}
