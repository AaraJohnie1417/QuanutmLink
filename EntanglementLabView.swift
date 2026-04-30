import SwiftUI

struct EntanglementLabView: View {
    @Bindable var appState: AppState
    @State private var pairCount = 20
    @State private var aliceBasisMode: BasisMode = .random
    @State private var bobBasisMode: BasisMode = .random
    @State private var rows: [EntangledPairRow] = []

    enum BasisMode: String, CaseIterable {
        case random = "Random"
        case rectilinear = "Rectilinear (+)"
        case diagonal = "Diagonal (×)"
    }

    struct EntangledPairRow: Identifiable {
        let id = UUID()
        let pairIndex: Int
        let sourceBit: Int
        let aliceBasis: QKDBasis
        let bobBasis: QKDBasis
        let aliceBit: Int
        let bobBit: Int
        let kept: Bool
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Entanglement Lab (E91-style)")
                    .font(.title2.bold())
                    .foregroundStyle(.white)

                Text("Satellite distributes entangled photon pairs to Alice and Bob. Keep only outcomes measured in matching bases.")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.8))

                controlPanel
                counterPanel
                pairTable

                Button("Send Kept Bits to Key Generation") {
                    appState.engine.selectedProtocol = .e91
                    appState.engine.keyBits = rows.filter(\.kept).map {
                        KeyBit(
                            aliceBasis: $0.aliceBasis,
                            bobBasis: $0.bobBasis,
                            aliceBit: $0.aliceBit,
                            rawBit: $0.bobBit,
                            isMatch: true
                        )
                    }
                    appState.engine.rawKey = appState.engine.keyBits.map { String($0.rawBit) }.joined()
                    appState.engine.siftedKey = appState.engine.rawKey
                    appState.engine.qber = rows.filter { $0.kept && $0.aliceBit != $0.bobBit }.isEmpty ? 0 : 2
                    appState.engine.entangledPairsGenerated = rows.count
                    appState.engine.matchingBasesCount = rows.filter(\.kept).count
                    appState.engine.secureKeyBitsGenerated = rows.filter(\.kept).count
                    appState.appendMissionFeed("Entanglement Lab exported kept bits to key generation.")
                    appState.navigate(to: .keyGeneration)
                }
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .padding()
                .background(QuantumTheme.accent.opacity(0.3))
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(18)
        }
        .background(
            LinearGradient(
                colors: QuantumTheme.spaceGradientColors,
                startPoint: .top,
                endPoint: .bottom
            ).ignoresSafeArea()
        )
        .navigationTitle("Entanglement Lab")
        .onAppear {
            appState.telemetry.enterScreen("EntanglementLab")
            regenerate()
        }
        .onDisappear {
            appState.telemetry.leaveScreen("EntanglementLab")
        }
    }

    private var controlPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Pair Count: \(pairCount)")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.8))
                Slider(value: Binding(
                    get: { Double(pairCount) },
                    set: { pairCount = Int($0) }
                ), in: 8...64, step: 1)
                .tint(QuantumTheme.accent)
            }

            HStack {
                basisPicker("Alice Basis", selection: $aliceBasisMode)
                basisPicker("Bob Basis", selection: $bobBasisMode)
            }

            Button("Generate Entangled Pairs") {
                regenerate()
                appState.telemetry.logButtonClick(screen: "EntanglementLab", button: "GeneratePairs")
            }
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(.white.opacity(0.15))
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .padding()
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var counterPanel: some View {
        let matching = rows.filter(\.kept).count
        let secureBits = matching
        return HStack {
            stat("Entangled pairs", "\(rows.count)")
            stat("Matching bases", "\(matching)")
            stat("Secure key bits", "\(secureBits)")
        }
        .padding()
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var pairTable: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Pair-level outcomes")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)

            HStack {
                colHead("#")
                colHead("A Basis")
                colHead("B Basis")
                colHead("A Bit")
                colHead("B Bit")
                colHead("Keep?")
            }

            ForEach(rows.prefix(20)) { row in
                HStack {
                    colVal("\(row.pairIndex)")
                    colVal(row.aliceBasis.symbol)
                    colVal(row.bobBasis.symbol)
                    colVal("\(row.aliceBit)")
                    colVal("\(row.bobBit)")
                    Text(row.kept ? "✓" : "×")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(row.kept ? .green : .red)
                        .frame(maxWidth: .infinity)
                }
                .padding(.vertical, 2)
            }
        }
        .padding()
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func regenerate() {
        rows = (1...pairCount).map { i in
            let sourceBit = Int.random(in: 0...1)
            let aBasis = pickBasis(mode: aliceBasisMode)
            let bBasis = pickBasis(mode: bobBasisMode)
            let kept = aBasis == bBasis
            let aBit = sourceBit
            let bBit = kept ? sourceBit : Int.random(in: 0...1)
            return EntangledPairRow(
                pairIndex: i,
                sourceBit: sourceBit,
                aliceBasis: aBasis,
                bobBasis: bBasis,
                aliceBit: aBit,
                bobBit: bBit,
                kept: kept
            )
        }
    }

    private func pickBasis(mode: BasisMode) -> QKDBasis {
        switch mode {
        case .random:
            return Bool.random() ? .rectilinear : .diagonal
        case .rectilinear:
            return .rectilinear
        case .diagonal:
            return .diagonal
        }
    }

    private func basisPicker(_ title: String, selection: Binding<BasisMode>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.75))
            Picker(title, selection: selection) {
                ForEach(BasisMode.allCases, id: \.self) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.menu)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func stat(_ title: String, _ value: String) -> some View {
        VStack(spacing: 2) {
            Text(title).font(.caption2).foregroundStyle(.white.opacity(0.7))
            Text(value).font(.caption.bold()).foregroundStyle(QuantumTheme.accent)
        }
        .frame(maxWidth: .infinity)
    }

    private func colHead(_ text: String) -> some View {
        Text(text)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(.white.opacity(0.7))
            .frame(maxWidth: .infinity)
    }

    private func colVal(_ text: String) -> some View {
        Text(text)
            .font(.system(.caption, design: .monospaced))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
    }
}
