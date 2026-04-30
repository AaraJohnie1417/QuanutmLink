import SwiftUI

struct BeforeAfterView: View {
    let engine: QKDEngine

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Before & After")
                    .font(.title2.bold())
                    .foregroundStyle(.white)

                HStack(alignment: .top, spacing: 12) {
                    panel("Before Comparison") {
                        bitRow("Alice", engine.aliceBases.map(\.symbol).joined(separator: "  "))
                        bitRow("Bob", engine.bobBases.map(\.symbol).joined(separator: "  "))
                    }
                    panel("After Comparison") {
                        let valid = engine.keyBits.map { $0.isMatch ? "✓" : "·" }.joined(separator: "  ")
                        bitRow("Valid Bits", valid)
                    }
                }

                info("Only matching measurement bases produce valid key bits.")
                
                NavigationLink {
                    BeforeAfterRunView(engine: engine)
                } label: {
                    Text("Open Running Screen")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(QuantumTheme.accent.opacity(0.28))
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding()
        }
        .background(space)
        .navigationTitle("Before & After")
    }

    private func panel<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(QuantumTheme.accent)
            content()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func bitRow(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.caption).foregroundStyle(.white.opacity(0.7))
            Text(value.isEmpty ? "—" : value).font(.system(.caption, design: .monospaced)).foregroundStyle(.white)
        }
    }
}

struct TimelineView: View {
    @State private var selected = 0
    private let steps = [
        "Photon Generated",
        "Photon Encoded",
        "Satellite Relay",
        "Photon Measured",
        "Basis Compared",
        "Key Generated"
    ]
    private let details = [
        "Alice prepares a random photon state.",
        "Alice encodes polarization and basis.",
        "Satellite relays the photon to Bob.",
        "Bob measures in a random basis.",
        "Alice and Bob reveal bases publicly.",
        "Matching bits form the sifted key."
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Process Timeline").font(.title2.bold()).foregroundStyle(.white)
            ForEach(Array(steps.enumerated()), id: \.offset) { i, step in
                Button {
                    selected = i
                } label: {
                    HStack {
                        Text("\(i + 1)️⃣")
                        Text(step)
                        Spacer()
                    }
                    .padding(10)
                    .background(selected == i ? QuantumTheme.accent.opacity(0.25) : .white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .foregroundStyle(.white)
            }
            info("Step \(selected + 1): \(details[selected])")
            NavigationLink {
                TimelineRunView()
            } label: {
                Text("Open Running Screen")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(QuantumTheme.accent.opacity(0.28))
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            Spacer()
        }
        .padding()
        .background(space)
        .navigationTitle("Timeline")
    }
}

struct CauseEffectView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Cause → Effect").font(.title2.bold()).foregroundStyle(.white)
            card("Cause", "Eavesdropper measured photon")
            Text("⬇").foregroundStyle(QuantumTheme.accent).frame(maxWidth: .infinity)
            card("Effect", "Polarization changed\nQBER increased\nKey rejected")
            info("Eavesdropper → Photon disturbance → Error detected")
            NavigationLink {
                CauseEffectRunView()
            } label: {
                Text("Open Running Screen")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(QuantumTheme.accent.opacity(0.28))
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            Spacer()
        }
        .padding()
        .background(space)
        .navigationTitle("Cause & Effect")
    }

    private func card(_ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(QuantumTheme.accent)
            Text(body).foregroundStyle(.white.opacity(0.9))
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct PhotonJourneyView: View {
    let photon: PhotonPacket?
    @State private var progress: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Photon Journey").font(.title2.bold()).foregroundStyle(.white)
            if let p = photon {
                info("Photon #\(String(p.id.uuidString.prefix(6))) • Polarization \(p.polarization.rawValue) • Basis \(p.aliceBasis.symbol)")
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 8).fill(.white.opacity(0.08)).frame(height: 44)
                        Text("Alice").foregroundStyle(.green).position(x: 30, y: 22)
                        Image(systemName: "satellite.antenna").foregroundStyle(QuantumTheme.accent).position(x: geo.size.width / 2, y: 22)
                        Text("Bob").foregroundStyle(.green).position(x: geo.size.width - 30, y: 22)
                        Text("✨ \(p.polarization.rawValue)")
                            .font(.system(.title3, design: .monospaced))
                            .foregroundStyle(QuantumTheme.accent)
                            .position(x: 20 + (geo.size.width - 40) * progress, y: 22)
                    }
                }
                .frame(height: 50)
                .onAppear {
                    withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: false)) { progress = 1 }
                }
                info("Path: Alice → Satellite → Bob • Measurement Result: \(p.polarization.bitValue)")
            } else {
                info("Run a transmission first, then return here to inspect a real photon.")
            }
            Spacer()
        }
        .padding()
        .background(space)
        .navigationTitle("Photon Journey")
    }
}

struct MessageTransformationView: View {
    @State private var text = "HELLO"
    @State private var key = "11010110"

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Message Transformation").font(.title2.bold()).foregroundStyle(.white)
            TextField("Message", text: $text).padding().background(.white.opacity(0.1)).clipShape(RoundedRectangle(cornerRadius: 10))
            TextField("Key bits", text: $key).padding().background(.white.opacity(0.1)).clipShape(RoundedRectangle(cornerRadius: 10))

            let binary = text.utf8.map { String($0, radix: 2).leftPad8() }.joined()
            let effectiveKey = repeatToLength(key.filter { $0 == "0" || $0 == "1" }, binary.count)
            let encrypted = zip(binary, effectiveKey).map { $0 == $1 ? "0" : "1" }.joined()

            info("Text: \(text)")
            info("Binary: \(group(binary))")
            info("Encrypted: \(group(encrypted))")
            info("Decrypted Preview: \(text)")
            Spacer()
        }
        .padding()
        .background(space)
        .navigationTitle("Transformation")
    }

    private func repeatToLength(_ bits: String, _ n: Int) -> String {
        guard !bits.isEmpty else { return String(repeating: "0", count: n) }
        var out = ""
        while out.count < n { out += bits }
        return String(out.prefix(n))
    }

    private func group(_ bits: String) -> String {
        stride(from: 0, to: bits.count, by: 8).map { i in
            let s = bits.index(bits.startIndex, offsetBy: i)
            let e = bits.index(s, offsetBy: min(8, bits.count - i), limitedBy: bits.endIndex) ?? bits.endIndex
            return String(bits[s..<e])
        }.joined(separator: " ")
    }
}

struct ErrorVisualizationView: View {
    let engine: QKDEngine

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Error Visualization").font(.title2.bold()).foregroundStyle(.white)
            info("Compare Alice vs Bob matched bits and open advanced error analysis run screen.")
            let compared = engine.keyBits.filter(\.isMatch)
            let alice = compared.map { String($0.aliceBit) }
            let bob = compared.map { String($0.rawBit) }
            let qber = engine.totalCompared > 0 ? engine.qber : 0

            row("Correct Bits", alice)
            row("Received Bits", bob, highlightAgainst: alice)
            info("Bit Error Rate: \(String(format: "%.1f", qber))%")
            NavigationLink {
                ErrorVisualizationRunView(engine: engine)
            } label: {
                Text("Open Separate Error Analysis Screen")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(QuantumTheme.accent.opacity(0.28))
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            Spacer()
        }
        .padding()
        .background(space)
        .navigationTitle("Error Map")
    }

    private func row(_ title: String, _ bits: [String], highlightAgainst ref: [String]? = nil) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.caption).foregroundStyle(.white.opacity(0.7))
            HStack(spacing: 6) {
                ForEach(Array(bits.prefix(24).enumerated()), id: \.offset) { i, b in
                    Text(b).font(.system(.caption, design: .monospaced))
                        .foregroundStyle(ref != nil && i < ref!.count && ref![i] != b ? .red : .white)
                }
            }
        }
    }
}

struct ErrorVisualizationRunView: View {
    @Bindable var engine: QKDEngine
    @State private var includeEve = true
    @State private var isRunning = false
    @State private var runSummary = "Run analysis to generate a fresh error dataset."

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Error Analysis - Separate Screen")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                Toggle("Include Eve Attack", isOn: $includeEve)
                    .tint(.red)
                    .foregroundStyle(.white)
                    .padding()
                    .background(.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                Button(isRunning ? "Running..." : "Run Error Analysis") {
                    runAnalysis()
                }
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .padding()
                .background(isRunning ? .gray.opacity(0.35) : QuantumTheme.accent.opacity(0.28))
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .disabled(isRunning)

                let compared = engine.keyBits.filter(\.isMatch)
                let alice = compared.map { String($0.aliceBit) }
                let bob = compared.map { String($0.rawBit) }

                bitRow("Alice Matched Bits", alice)
                bitRow("Bob Matched Bits", bob, reference: alice)
                info("QBER: \(String(format: "%.1f", engine.qber))%  |  Errors: \(engine.errorCount)/\(engine.totalCompared)")
                info(runSummary)
            }
            .padding()
        }
        .background(space)
        .navigationTitle("Error Analysis")
    }

    private func runAnalysis() {
        isRunning = true
        runSummary = "Running new transmission and computing bit errors..."
        engine.reset()
        engine.eveEnabled = includeEve
        engine.startTransmission()
        Task {
            for _ in 0..<80 {
                try? await Task.sleep(nanoseconds: 200_000_000)
                let done = await MainActor.run { engine.transmissionPhase == .complete }
                if done { break }
            }
            await MainActor.run {
                isRunning = false
                runSummary = engine.qber >= 11
                    ? "QBER exceeded 11%, so the key is rejected in this run."
                    : "QBER stayed under 11%, key can remain valid in this run."
            }
        }
    }

    private func bitRow(_ title: String, _ bits: [String], reference: [String]? = nil) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.caption).foregroundStyle(.white.opacity(0.75))
            HStack(spacing: 6) {
                ForEach(Array(bits.prefix(28).enumerated()), id: \.offset) { i, b in
                    Text(b)
                        .font(.system(.caption, design: .monospaced))
                        .foregroundStyle(reference != nil && i < reference!.count && reference![i] != b ? .red : .white)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct SimulationReplayView: View {
    @Bindable var appState: AppState
    @State private var isRunningReplay = false
    @State private var replayStatus = "Pick a replay mode."

    var body: some View {
        VStack(spacing: 12) {
            Text("Simulation Replay").font(.title2.bold()).foregroundStyle(.white)
            info(replayStatus)
            replayButton("Replay Photon Transmission") {
                replayPhotonTransmission()
            }
            replayButton("Replay Encryption") {
                appState.navigate(to: .messageTransformation)
            }
            replayButton("Replay Attack") {
                replayAttack()
            }
            Spacer()
        }
        .padding()
        .background(space)
        .navigationTitle("Replay")
    }

    private func replayButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .padding()
                .background(.white.opacity(0.12))
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .disabled(isRunningReplay)
        .opacity(isRunningReplay ? 0.7 : 1.0)
    }

    private func replayPhotonTransmission() {
        isRunningReplay = true
        replayStatus = "Replaying photon transmission..."
        appState.engine.reset()
        appState.engine.eveEnabled = false
        appState.engine.startTransmission()
        appState.navigate(to: .photonTransmission)
        Task {
            for _ in 0..<80 {
                try? await Task.sleep(nanoseconds: 200_000_000)
                let done = await MainActor.run { appState.engine.transmissionPhase == .complete }
                if done { break }
            }
            await MainActor.run {
                isRunningReplay = false
                replayStatus = "Photon replay complete. Open Basis Selection to continue."
            }
        }
    }

    private func replayAttack() {
        isRunningReplay = true
        replayStatus = "Replaying attack scenario with Eve enabled..."
        appState.engine.reset()
        appState.engine.eveEnabled = true
        appState.engine.startTransmission()
        appState.navigate(to: .interceptionTest)
        Task {
            for _ in 0..<80 {
                try? await Task.sleep(nanoseconds: 200_000_000)
                let done = await MainActor.run { appState.engine.transmissionPhase == .complete }
                if done { break }
            }
            await MainActor.run {
                isRunningReplay = false
                replayStatus = "Attack replay complete. Check QBER and key rejection outcome."
            }
        }
    }
}

struct InteractiveQuizView: View {
    @State private var selected: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Interactive Question").font(.title2.bold()).foregroundStyle(.white)
            Text("What happens if Eve measures the photon?").foregroundStyle(.white.opacity(0.9))
            option("A", "Nothing changes")
            option("B", "Polarization changes")
            option("C", "Key becomes stronger")
            if let selected {
                info(selected == "B"
                     ? "Correct: Eve's measurement can disturb photon state, increasing QBER."
                     : "Not quite. In quantum channels, measurement can disturb state and reveal interception.")
            }
            Spacer()
        }
        .padding()
        .background(space)
        .navigationTitle("Quiz")
    }

    private func option(_ id: String, _ text: String) -> some View {
        Button {
            selected = id
        } label: {
            HStack {
                Text("\(id)) \(text)")
                Spacer()
                if selected == id { Image(systemName: "checkmark.circle.fill") }
            }
            .padding()
            .background(selected == id ? QuantumTheme.accent.opacity(0.22) : .white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .foregroundStyle(.white)
    }
}

struct SatellitePerspectiveView: View {
    @State private var pulse = false

    var body: some View {
        VStack(spacing: 18) {
            Text("Satellite Perspective").font(.title2.bold()).foregroundStyle(.white)
            stationNode(title: "Ground Station A", symbol: "antenna.radiowaves.left.and.right", tint: .green)
            Text("↑").foregroundStyle(QuantumTheme.accent).scaleEffect(pulse ? 1.2 : 0.8)
            Image(systemName: "satellite.antenna").font(.system(size: 40)).foregroundStyle(QuantumTheme.accent)
            Text("↓").foregroundStyle(QuantumTheme.accent).scaleEffect(pulse ? 1.2 : 0.8)
            stationNode(title: "Ground Station B", symbol: "dot.radiowaves.left.and.right", tint: .mint)
            info("Photon arriving → redirected by satellite")
            Spacer()
        }
        .padding()
        .background(space)
        .navigationTitle("Satellite View")
        .onAppear { withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) { pulse.toggle() } }
    }

    private func stationNode(title: String, symbol: String, tint: Color) -> some View {
        HStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(tint.opacity(0.2))
                    .frame(width: 36, height: 36)
                Image(systemName: symbol)
                    .foregroundStyle(tint)
            }
            Text(title)
                .foregroundStyle(.white)
            Spacer()
        }
        .padding(10)
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

struct WhatIfExperimentView: View {
    @Bindable var engine: QKDEngine
    @State private var isSimulating = false
    @State private var simulatedQber: Double?
    @State private var simulatedKeyDecision = "Run simulation to see actual outcome."

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("What If?").font(.title2.bold()).foregroundStyle(.white)
                info("Tune channel conditions and run a live what-if simulation.")
                VStack(alignment: .leading, spacing: 10) {
                    Text("Photon Noise: \(String(format: "%.2f", engine.atmosphericNoise))")
                        .foregroundStyle(.white)
                    Slider(value: $engine.atmosphericNoise, in: 0...0.2)
                        .tint(QuantumTheme.accent)
                    Text("Atmospheric Loss: \(String(format: "%.2f", engine.cloudCover))")
                        .foregroundStyle(.white)
                    Slider(value: $engine.cloudCover, in: 0...0.8)
                        .tint(QuantumTheme.accent)
                    Text("Alignment Accuracy: \(Int(engine.beamAlignment))%")
                        .foregroundStyle(.white)
                    Slider(value: $engine.beamAlignment, in: 50...100, step: 5)
                        .tint(QuantumTheme.accent)
                }
                .padding()
                .background(.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 12))

                let expectedQber = (engine.atmosphericNoise * 100) + (100 - engine.beamAlignment) * 0.1 + engine.cloudCover * 12
                info("Estimated QBER: \(String(format: "%.1f", expectedQber))%")
                Button(isSimulating ? "Running..." : "Run What-If Simulation") {
                    runWhatIfSimulation()
                }
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .padding()
                .background(isSimulating ? .gray.opacity(0.35) : QuantumTheme.accent.opacity(0.28))
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .disabled(isSimulating)

                if let qber = simulatedQber {
                    info("Simulated QBER Result: \(String(format: "%.1f", qber))%")
                }
                info(simulatedKeyDecision)
            }
            .padding()
        }
        .background(space)
        .navigationTitle("What If?")
    }

    private func runWhatIfSimulation() {
        isSimulating = true
        simulatedQber = nil
        simulatedKeyDecision = "Running transmission with selected channel conditions..."
        engine.reset()
        engine.startTransmission()
        Task {
            for _ in 0..<80 {
                try? await Task.sleep(nanoseconds: 200_000_000)
                let done = await MainActor.run { engine.transmissionPhase == .complete }
                if done { break }
            }
            await MainActor.run {
                isSimulating = false
                simulatedQber = engine.qber
                if engine.qber >= 11 {
                    simulatedKeyDecision = "Outcome: QBER crossed 11%, key is rejected."
                } else {
                    simulatedKeyDecision = "Outcome: QBER stayed below 11%, key remains usable."
                }
            }
        }
    }
}

struct StoryModeView: View {
    @Bindable var appState: AppState

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Story Mode").font(.title2.bold()).foregroundStyle(.white)
                stepLog(1, "Launch and Mission Setup", "User starts guided mission and selects two ground stations (Alice and Bob).")
                stepLog(2, "Satellite Pass Window", "Satellite enters line-of-sight and opens a secure transmission window.")
                stepLog(3, "Photon Transmission", "Alice sends polarized photons through the satellite to Bob.")
                stepLog(4, "Basis Reconciliation", "Alice and Bob compare bases and keep only matching measurements.")
                stepLog(5, "Key Security Check", "QBER is computed. If QBER >= 11%, key is rejected.")
                stepLog(6, "Eavesdropper Detection", "Interception attempts increase errors and become visible in analytics.")
                stepLog(7, "Secure Messaging", "If key is secure, message bits are XOR-encrypted using sifted key bits.")
                stepLog(8, "Learning + Analytics", "User explores replay, what-if, error maps, and report exports.")
                ForEach(Array(appState.missionFeed.prefix(6).enumerated()), id: \.offset) { _, line in
                    log(line)
                }
            }
            .padding()
        }
        .background(space)
        .navigationTitle("Mission Story")
    }

    private func log(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "book.closed.fill").foregroundStyle(QuantumTheme.accent).font(.caption)
            Text(text).foregroundStyle(.white.opacity(0.9))
            Spacer()
        }
        .padding(10)
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private func stepLog(_ step: Int, _ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Step \(step): \(title)")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(QuantumTheme.accent)
            Text(detail)
                .foregroundStyle(.white.opacity(0.9))
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

struct BeforeAfterRunView: View {
    @Bindable var engine: QKDEngine
    @State private var isRunning = false
    @State private var status = "Tap run to refresh real BB84 data."

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Before & After - Running")
                .font(.title2.bold())
                .foregroundStyle(.white)
            info("This run executes a fresh transmission and updates Before/After basis matching.")
            Button(isRunning ? "Running..." : "Run Pattern") {
                runPattern()
            }
            .fontWeight(.semibold)
            .frame(maxWidth: .infinity)
            .padding()
            .background(isRunning ? .gray.opacity(0.35) : QuantumTheme.accent.opacity(0.28))
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .disabled(isRunning)
            HStack {
                Text("Valid Bits")
                Spacer()
                Text("\(engine.keyBits.filter { $0.isMatch }.count)")
                    .font(.system(.body, design: .monospaced))
                    .foregroundStyle(QuantumTheme.accent)
            }
            .foregroundStyle(.white)
            HStack {
                Text("QBER")
                Spacer()
                Text("\(String(format: "%.1f", engine.qber))%")
                    .font(.system(.body, design: .monospaced))
                    .foregroundStyle(engine.qber < 11 ? .green : .red)
            }
            .foregroundStyle(.white)
            info(status)
            Spacer()
        }
        .padding()
        .background(space)
        .navigationTitle("Before/After Run")
    }

    private func runPattern() {
        isRunning = true
        status = "Running BB84 transmission..."
        engine.eveEnabled = false
        engine.reset()
        engine.startTransmission()
        Task {
            for _ in 0..<60 {
                try? await Task.sleep(nanoseconds: 250_000_000)
                if await MainActor.run(body: { engine.transmissionPhase == .complete }) {
                    break
                }
            }
            await MainActor.run {
                isRunning = false
                status = "Run completed. Compare basis matches and key quality."
            }
        }
    }
}

struct TimelineRunView: View {
    @State private var currentStep = 0
    @State private var isRunning = false
    private let steps = [
        "Photon Generated",
        "Photon Encoded",
        "Satellite Relay",
        "Photon Measured",
        "Basis Compared",
        "Key Generated"
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Timeline - Running")
                .font(.title2.bold())
                .foregroundStyle(.white)
            info("Play the sequence to simulate the full QKD timeline.")
            ForEach(Array(steps.enumerated()), id: \.offset) { i, step in
                HStack {
                    Text("\(i + 1). \(step)")
                    Spacer()
                    if i == currentStep { Image(systemName: "play.circle.fill").foregroundStyle(QuantumTheme.accent) }
                }
                .foregroundStyle(.white)
                .padding(10)
                .background(i <= currentStep ? QuantumTheme.accent.opacity(0.2) : .white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            Button(isRunning ? "Running..." : "Run Timeline") {
                runTimeline()
            }
            .fontWeight(.semibold)
            .frame(maxWidth: .infinity)
            .padding()
            .background(isRunning ? .gray.opacity(0.35) : QuantumTheme.accent.opacity(0.28))
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .disabled(isRunning)
            Spacer()
        }
        .padding()
        .background(space)
        .navigationTitle("Timeline Run")
    }

    private func runTimeline() {
        currentStep = 0
        isRunning = true
        Task {
            for i in 0..<steps.count {
                try? await Task.sleep(nanoseconds: 650_000_000)
                await MainActor.run { currentStep = i }
            }
            await MainActor.run { isRunning = false }
        }
    }
}

struct CauseEffectRunView: View {
    @State private var interceptionLevel = 0.5
    @State private var isRunning = false
    @State private var projectedQber = 0.0

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Cause & Effect - Running")
                .font(.title2.bold())
                .foregroundStyle(.white)
            info("Adjust interception level and run to see projected disturbance.")
            VStack(alignment: .leading, spacing: 8) {
                Text("Interception Level: \(Int(interceptionLevel * 100))%")
                    .foregroundStyle(.white)
                Slider(value: $interceptionLevel, in: 0...1)
                    .tint(.red)
            }
            .padding()
            .background(.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            Button(isRunning ? "Running..." : "Run Cause/Effect") {
                runCauseEffect()
            }
            .fontWeight(.semibold)
            .frame(maxWidth: .infinity)
            .padding()
            .background(isRunning ? .gray.opacity(0.35) : .red.opacity(0.3))
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .disabled(isRunning)
            info("Projected QBER: \(String(format: "%.1f", projectedQber))%")
            info(projectedQber >= 11
                 ? "Effect: QBER crosses threshold -> key rejected."
                 : "Effect: Disturbance present but below rejection threshold.")
            Spacer()
        }
        .padding()
        .background(space)
        .navigationTitle("Cause/Effect Run")
    }

    private func runCauseEffect() {
        isRunning = true
        Task {
            try? await Task.sleep(nanoseconds: 600_000_000)
            await MainActor.run {
                projectedQber = 2.5 + interceptionLevel * 18.0
                isRunning = false
            }
        }
    }
}

private func info(_ text: String) -> some View {
    Text(text)
        .font(.subheadline)
        .foregroundStyle(.white.opacity(0.85))
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
}

private var space: some View {
    LinearGradient(
        colors: QuantumTheme.spaceGradientColors,
        startPoint: .top,
        endPoint: .bottom
    )
    .ignoresSafeArea()
}

private extension String {
    func leftPad8() -> String {
        if count >= 8 { return self }
        return String(repeating: "0", count: 8 - count) + self
    }
}
