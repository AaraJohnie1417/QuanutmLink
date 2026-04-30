//
//  SettingsView.swift
//  QuantumLink
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var engine: QKDEngine
    
    var body: some View {
        Form {
                Section("QKD Protocol") {
                    Picker("Protocol", selection: Binding(
                        get: { engine.selectedProtocol },
                        set: { engine.selectedProtocol = $0 }
                    )) {
                        ForEach(QKDProtocol.allCases, id: \.self) { p in
                            Text(p.rawValue).tag(p)
                        }
                    }
                    Text(engine.protocolDescription)
                        .font(.caption)
                }
                Section("Communication Mode") {
                    Picker("Mode", selection: Binding(
                        get: { engine.communicationMode },
                        set: { engine.communicationMode = $0 }
                    )) {
                        ForEach(CommunicationMode.allCases, id: \.self) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Beam Precision: \(engine.beamPrecisionText)")
                        Text("Interception Risk: \(engine.interceptionRiskText)")
                        Text("Power Usage: \(engine.powerUsageText)")
                    }
                    .font(.caption)
                }
                Section("Photon Rate") {
                    Picker("Photons per transmission", selection: Binding(
                        get: { engine.photonCount },
                        set: { engine.photonCount = $0 }
                    )) {
                        ForEach([16, 24, 32, 48, 64], id: \.self) { n in
                            Text("\(n)").tag(n)
                        }
                    }
                }
                Section("Atmospheric Noise") {
                    Slider(value: Binding(
                        get: { engine.atmosphericNoise },
                        set: { engine.atmosphericNoise = $0 }
                    ), in: 0...0.1) {
                        Text("Noise level")
                    }
                    Text("\(String(format: "%.1f", engine.atmosphericNoise * 100))%")
                        .font(.caption)
                }
                Section("Satellite Speed") {
                    Slider(value: Binding(
                        get: { engine.photonSpeed },
                        set: { engine.photonSpeed = max(0.5, min(2, $0)) }
                    ), in: 0.5...2) {
                        Text("Animation speed")
                    }
                }
                Section("Phase 2 Controls") {
                    NavigationLink("Satellite Control") {
                        SatelliteControlView(engine: engine)
                    }
                    NavigationLink("Atmospheric Simulator") {
                        AtmosphericSimulatorView(engine: engine)
                    }
                }
                Section("Error Threshold") {
                    Text("QBER < 11% = Secure")
                        .font(.subheadline)
                    Text("Higher QBER suggests eavesdropping")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Simulation Controls")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
    }
}
