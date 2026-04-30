//
//  BasisSelectionView.swift
//  QuantumLink
//

import SwiftUI

struct BasisSelectionView: View {
    @Bindable var appState: AppState
    let engine: QKDEngine
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Text("Basis Selection (\(engine.selectedProtocol.rawValue) Protocol)")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(engine.selectedProtocol == .bb84 ? "BB84 Reconciliation Step" : "Protocol Reconciliation Step")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text("Compare Alice and Bob measurement bases. Keep bits only where the bases match. Discard all others.")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.85))
                    Text("Next: Continue to Key Generation to check QBER and key security.")
                        .font(.caption2)
                        .foregroundStyle(QuantumTheme.accent)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(QuantumTheme.accent.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                Text("Matching bases create secure key bits")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.7))
                Text("Basis reconciliation started")
                    .font(.caption)
                    .foregroundStyle(QuantumTheme.accent)
                
                // Basis table
                VStack(alignment: .leading, spacing: 16) {
                    basisRow("Alice Basis:", bases: engine.aliceBases)
                    basisRow("Bob Basis:", bases: engine.bobBases)
                    basisMatchRow
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                let validBits = engine.keyBits.filter { $0.isMatch }.count
                HStack {
                    Image(systemName: "key.fill")
                        .foregroundStyle(QuantumTheme.accent)
                    Text("Valid Key Bits Generated: \(validBits)")
                        .font(.headline)
                        .foregroundStyle(.white)
                }
                
                Button {
                    if appState.missionStoryModeEnabled {
                        appState.setMissionStep(.keySecurityCheck)
                    }
                    appState.navigate(to: .keyGeneration)
                } label: {
                    Text("Continue to Key Generation")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            QuantumTheme.accentButtonGradient
                        )
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                
                Text("BB84 rule: matching basis = potential key bit, mismatched basis = discard.")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.75))
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                Spacer(minLength: 40)
            }
            .padding(24)
        }
        .background(spaceGradient)
        .cyberpunkTheme(intensity: 0.9)
        .navigationTitle("Basis Selection")
    }
    
    private func basisRow(_ label: String, bases: [QKDBasis]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.6))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 4) {
                    ForEach(Array(bases.prefix(48).enumerated()), id: \.offset) { _, b in
                        Text(b.symbol)
                            .font(.system(size: 14, design: .monospaced))
                            .foregroundStyle(QuantumTheme.accent)
                            .frame(width: 16, alignment: .center)
                    }
                }
                .padding(.horizontal, 2)
            }
        }
    }
    
    private var basisMatchRow: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Matching Basis:")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.6))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 4) {
                    ForEach(Array(engine.keyBits.prefix(48).enumerated()), id: \.element.id) { _, bit in
                        Text(bit.isMatch ? "✓" : "·")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(bit.isMatch ? .green : .white.opacity(0.3))
                            .frame(width: 16, alignment: .center)
                    }
                }
                .padding(.horizontal, 2)
            }
        }
    }
    
    private var spaceGradient: some View {
        QuantumTheme.spaceGradient
            .ignoresSafeArea()
    }
}
