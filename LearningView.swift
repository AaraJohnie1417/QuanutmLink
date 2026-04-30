//
//  LearningView.swift
//  QuantumLink
//

import SwiftUI

struct LearningView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    learningSection(
                        icon: "light.max",
                        title: "Quantum Photons",
                        content: "Photons are particles of light. In QKD, each photon carries one bit of information encoded in its polarization state. Measuring a photon collapses its state."
                    )
                    learningSection(
                        icon: "arrow.up.arrow.down",
                        title: "Polarization States",
                        content: "Photons can be polarized: vertical (|), horizontal (—), diagonal (/), or anti-diagonal (\\). Alice encodes bits using these states. Bob measures in a random basis."
                    )
                    learningSection(
                        icon: "key.fill",
                        title: "BB84 Protocol",
                        content: "Alice sends photons in random rectilinear (+) or diagonal (×) basis. Bob measures in random basis. They keep only bits where bases matched. Any eavesdropping causes detectable errors."
                    )
                    learningSection(
                        icon: "satellite.antenna",
                        title: "Satellite Communication",
                        content: "Ground-to-ground QKD is limited by fiber loss. Satellites can relay quantum keys over long distances. China's Micius satellite demonstrated this in 2017."
                    )
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Real Satellite Demonstration")
                            .font(.headline)
                            .foregroundStyle(.white)
                        Text("Micius successfully demonstrated satellite-to-ground quantum encryption, distributing keys between Beijing and Vienna.")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.8))
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(QuantumTheme.accent.opacity(0.2))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    Spacer(minLength: 40)
                }
                .padding(24)
            }
            .background(spaceGradient)
            .navigationTitle("Learn QKD")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundStyle(QuantumTheme.accent)
                }
            }
    }
    
    private func learningSection(icon: String, title: String, content: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(QuantumTheme.accent)
                    .frame(width: 36)
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.white)
            }
            Text(content)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.85))
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private var spaceGradient: some View {
        QuantumTheme.spaceGradient
            .ignoresSafeArea()
    }
}
