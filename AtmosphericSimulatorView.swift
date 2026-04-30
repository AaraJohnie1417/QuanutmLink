//
//  AtmosphericSimulatorView.swift
//  QuantumLink
//
//  Environmental factors affecting photon transmission
//

import SwiftUI

struct AtmosphericSimulatorView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var engine: QKDEngine
    @State private var aiMessage = "AI Analysis: monitoring channel..."
    
    var body: some View {
        ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Environmental factors affect photon transmission. Adjust to see impact on photon loss and polarization errors.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.8))
                    
                    atmosphereSlider(
                        title: "Cloud Cover",
                        value: $engine.cloudCover,
                        icon: "cloud.fill"
                    )
                    atmosphereSlider(
                        title: "Solar Radiation",
                        value: $engine.solarRadiation,
                        icon: "sun.max.fill"
                    )
                    atmosphereSlider(
                        title: "Atmospheric Turbulence",
                        value: $engine.atmosphericTurbulence,
                        icon: "wind"
                    )
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Impact")
                            .font(.headline)
                            .foregroundStyle(.white)
                        HStack(spacing: 16) {
                            impactItem(icon: "minus.circle", label: "Photon Loss", severity: engine.atmosphericPenalty)
                            impactItem(icon: "arrow.triangle.2.circlepath", label: "Polarization Errors", severity: engine.atmosphericPenalty)
                        }
                        .padding()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("AI Optimization Layer")
                            .font(.headline)
                            .foregroundStyle(.white)
                        Text(aiMessage)
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.85))
                        Button("Apply Fix") {
                            let oldRate = engine.photonCount
                            let oldNoise = engine.atmosphericNoise
                            engine.applyAIOptimization()
                            aiMessage = "Applied: Photon Rate \(oldRate)/s -> \(engine.photonCount)/s, Error Noise \(Int(oldNoise * 100))% -> \(Int(engine.atmosphericNoise * 100))%."
                        }
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(QuantumTheme.accent.opacity(0.25))
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    Spacer(minLength: 40)
                }
                .padding(24)
            }
            .background(spaceGradient)
            .navigationTitle("Atmospheric Simulator")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(QuantumTheme.accent)
                }
            }
    }
    
    private func atmosphereSlider(title: String, value: Binding<Double>, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(.orange)
                    .frame(width: 24)
                Text(title)
                    .foregroundStyle(.white)
                Spacer()
                Text("\(Int(value.wrappedValue * 100))%")
                    .font(.caption)
                    .foregroundStyle(.orange)
            }
            Slider(value: value, in: 0...0.8, step: 0.1)
                .tint(.orange)
        }
        .padding()
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private func impactItem(icon: String, label: String, severity: Double) -> some View {
        let level = severity < 0.2 ? "Low" : (severity < 0.5 ? "Medium" : "High")
        let color: Color = severity < 0.2 ? .green : (severity < 0.5 ? .yellow : .red)
        return VStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundStyle(color)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.8))
            Text(level)
                .font(.caption.weight(.bold))
                .foregroundStyle(color)
        }
        .frame(maxWidth: .infinity)
    }
    
    private var spaceGradient: some View {
        QuantumTheme.spaceGradient
            .ignoresSafeArea()
    }
}
