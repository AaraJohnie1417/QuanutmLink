//
//  SatelliteControlView.swift
//  QuantumLink
//
//  User controls satellite parameters — wrong alignment increases photon loss
//

import SwiftUI

struct SatelliteControlView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var engine: QKDEngine
    
    var body: some View {
        ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Adjust satellite parameters. Poor alignment increases photon loss during transmission.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.8))
                    
                    controlSlider(
                        title: "Orbit Height",
                        value: $engine.orbitHeight,
                        range: 50...100,
                        icon: "arrow.up.and.down"
                    )
                    controlSlider(
                        title: "Beam Alignment",
                        value: $engine.beamAlignment,
                        range: 50...100,
                        icon: "scope"
                    )
                    controlSlider(
                        title: "Mirror Angle",
                        value: $engine.mirrorAngle,
                        range: 50...100,
                        icon: "rectangle.portrait.rotate.270"
                    )
                    controlSlider(
                        title: "Laser Stabilization",
                        value: $engine.laserStabilization,
                        range: 50...100,
                        icon: "waveform.path.ecg"
                    )
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Alignment Score")
                            .font(.headline)
                            .foregroundStyle(.white)
                        let score = (engine.orbitHeight + engine.beamAlignment + engine.mirrorAngle + engine.laserStabilization) / 4
                        HStack {
                            ProgressView(value: score, total: 100)
                                .tint(score > 80 ? .green : (score > 60 ? .yellow : .red))
                            Text("\(Int(score))%")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.8))
                        }
                        Text(score > 80 ? "Optimal — minimal photon loss" : (score > 60 ? "Moderate — some photon loss" : "Poor — significant photon loss"))
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.6))
                    }
                    .padding()
                    .background(.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    Spacer(minLength: 40)
                }
                .padding(24)
            }
            .background(spaceGradient)
            .navigationTitle("Satellite Control")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(QuantumTheme.accent)
                }
            }
    }
    
    private func controlSlider(title: String, value: Binding<Double>, range: ClosedRange<Double>, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(QuantumTheme.accent)
                    .frame(width: 24)
                Text(title)
                    .foregroundStyle(.white)
                Spacer()
                Text("\(Int(value.wrappedValue))%")
                    .font(.caption)
                    .foregroundStyle(QuantumTheme.accent)
            }
            Slider(value: value, in: range, step: 5)
                .tint(QuantumTheme.accent)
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
