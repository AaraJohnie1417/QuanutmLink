import SwiftUI

struct EveAttackProcessView: View {
    @Bindable var appState: AppState
    @State private var isRunning = false
    @State private var baselineQber = 0.0
    @State private var finalQber: Double?
    @State private var statusText = "Tap run to execute Eve interception process."
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(appState.beginnerGuidedMode ? "Attempt 1: Eve Attack" : "Eve Attack Process")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)
                
                EveAttackHeroAnimationView(isActive: isRunning)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(appState.beginnerGuidedMode ? "What you do" : "Assistant")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text(appState.beginnerGuidedMode
                         ? "Run this attack once. Eve interferes with photons, which usually increases QBER."
                         : "This process simulates interception. Eve measures photons in transit, which can disturb states and raise QBER. Higher QBER means lower key trust.")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.85))
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(QuantumTheme.accent.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(appState.beginnerGuidedMode ? "What to look for" : "Process Steps")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text(appState.beginnerGuidedMode
                         ? "If QBER jumps near or above 11%, the key is likely unsafe. Then move to Attempt 2 (clean channel)."
                         : "1) Use current mission channel settings\n2) Enable Eve interception and run Attempt 1\n3) Measure QBER against 11% security threshold\n4) Save attack evidence\n5) Move to clean recovery attempt")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.85))
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                Button(isRunning ? "Running..." : "Run Attempt 1 (Eve Attack)") {
                    runSimulation()
                }
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .padding()
                .background(isRunning ? Color.gray.opacity(0.45) : Color.red.opacity(0.35))
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .disabled(isRunning)
                
                if isRunning {
                    ProgressView()
                        .tint(.red)
                }
                
                Text(statusText)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.9))
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                
                if let q = finalQber {
                    VStack(spacing: 10) {
                        statRow("Baseline QBER", "\(String(format: "%.1f", baselineQber))%")
                        statRow("Final QBER", "\(String(format: "%.1f", q))%")
                        statRow("QBER Increase", "+\(String(format: "%.1f", max(0, q - baselineQber)))%")
                        statRow("Threshold", "11.0%")
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    if q >= 11 {
                        Text("Result: QBER crossed 11%. Interception is likely and key trust is compromised.")
                            .font(.caption)
                            .foregroundStyle(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    } else {
                        Text("Result: QBER stayed under 11% in this run.")
                            .font(.caption)
                            .foregroundStyle(.green)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    
                    Button("Start Attempt 2 (Clean Channel)") {
                        appState.prepareCleanAttempt()
                        appState.navigate(to: .secureMessage)
                    }
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.green.opacity(0.28))
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                
                if !appState.beginnerGuidedMode {
                    Button("Back to Eavesdropper Overview") {
                        appState.navigate(to: .eavesdropper)
                    }
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.white.opacity(0.14))
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                
                if finalQber != nil && !appState.beginnerGuidedMode {
                    Button("Continue to Secure Message") {
                        if appState.missionStoryModeEnabled {
                            appState.setMissionStep(.secureMessaging)
                        }
                        appState.navigate(to: .secureMessage)
                    }
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(QuantumTheme.accent.opacity(0.3))
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding(20)
        }
        .background(
            LinearGradient(
                colors: QuantumTheme.spaceGradientColors,
                startPoint: .top,
                endPoint: .bottom
            ).ignoresSafeArea()
        )
        .cyberpunkTheme(intensity: 1.25)
        .navigationTitle("Eve Attack")
        .onAppear {
            appState.telemetry.enterScreen("EveAttackProcess")
            baselineQber = appState.engine.qber
        }
        .onDisappear {
            appState.telemetry.leaveScreen("EveAttackProcess")
        }
    }
    
    private func runSimulation() {
        appState.telemetry.logButtonClick(screen: "EveAttackProcess", button: "RunSimulation")
        appState.logDecision("Eve interception toggled on", rationale: "Attempt 1 intentionally introduces attack to observe QBER spike.")
        isRunning = true
        baselineQber = appState.engine.qber
        finalQber = nil
        statusText = "Running transmission with Eve interception enabled..."
        
        appState.engine.eveEnabled = true
        appState.engine.reset()
        appState.engine.eveEnabled = true
        appState.engine.startTransmission()
        
        Task {
            var finished = false
            for _ in 0..<50 {
                try? await Task.sleep(nanoseconds: 250_000_000)
                await MainActor.run {
                    if appState.engine.transmissionPhase == .complete {
                        finished = true
                        isRunning = false
                        finalQber = appState.engine.qber
                        if appState.engine.qber > 11 {
                            appState.unlock(.detectedEavesdropper)
                            statusText = "Completed. QBER rose above 11%."
                            appState.notifyAssistant("Eve attack simulation complete. QBER rose to \(String(format: "%.1f", appState.engine.qber))%.")
                        } else {
                            statusText = "Completed. QBER remained below 11% in this run."
                        }
                        appState.recordAttempt(
                            kind: .eveAttack,
                            qber: appState.engine.qber,
                            keyBits: appState.engine.siftedKey.count,
                            encryptedBits: appState.encryptedMessageBits.count,
                            message: appState.plainMessage
                        )
                    }
                }
                if finished { break }
            }
            if !finished {
                await MainActor.run {
                    isRunning = false
                    statusText = "Simulation timeout. Please try again."
                }
            }
        }
    }
    
    private func statRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(.white.opacity(0.85))
            Spacer()
            Text(value)
                .font(.system(.body, design: .monospaced))
                .foregroundStyle(QuantumTheme.accent)
        }
    }
}

private struct EveAttackHeroAnimationView: View {
    let isActive: Bool
    @State private var phase: CGFloat = 0
    @State private var pulse = false
    @State private var sweep = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("EVE ATTACK VISUALIZER")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.red.opacity(0.9))
            
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                let leftX: CGFloat = 26
                let centerX: CGFloat = w / 2
                let rightX: CGFloat = w - 26
                let lineY: CGFloat = h * 0.62
                let packetX = leftX + (rightX - leftX) * phase
                let evePacketProgress = max(0, (phase - 0.36) / 0.64)
                let evePacketX = centerX + (rightX - centerX) * evePacketProgress
                
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(
                            LinearGradient(
                                colors: [Color.black.opacity(0.45), Color.red.opacity(0.10), Color.black.opacity(0.45)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    // Channel line
                    Capsule()
                        .fill(.white.opacity(0.16))
                        .frame(height: 3)
                        .position(x: w / 2, y: lineY)
                    
                    // Moving scan line for a premium HUD look
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [.clear, .red.opacity(0.28), .clear],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 38, height: h - 10)
                        .position(x: sweep ? w - 16 : 16, y: h / 2)
                        .blur(radius: 0.8)
                    
                    // Eve pulse rings
                    Circle()
                        .stroke(.red.opacity(0.55), lineWidth: 2)
                        .frame(width: pulse ? 56 : 32, height: pulse ? 56 : 32)
                        .position(x: centerX, y: lineY)
                    Circle()
                        .stroke(.red.opacity(0.32), lineWidth: 1)
                        .frame(width: pulse ? 86 : 42, height: pulse ? 86 : 42)
                        .position(x: centerX, y: lineY)
                    
                    // Photon packet before attack
                    Circle()
                        .fill(QuantumTheme.accent)
                        .frame(width: 8, height: 8)
                        .position(x: packetX, y: lineY)
                        .shadow(color: QuantumTheme.accent.opacity(0.7), radius: 6)
                    
                    // Intercepted/red packet after Eve measurement
                    Circle()
                        .fill(.red)
                        .frame(width: 9, height: 9)
                        .position(x: evePacketX, y: lineY)
                        .opacity(evePacketProgress > 0 ? 1 : 0)
                        .shadow(color: .red.opacity(0.8), radius: 7)
                    
                    HStack {
                        endpoint(icon: "lock.shield.fill", title: "Alice", tint: .green)
                        Spacer()
                        endpoint(icon: "eye.fill", title: "Eve", tint: .red)
                        Spacer()
                        endpoint(icon: "key.fill", title: "Bob", tint: QuantumTheme.accent)
                    }
                    .padding(.horizontal, 12)
                    .padding(.top, 8)
                    .frame(maxHeight: .infinity, alignment: .top)
                }
            }
            .frame(height: 148)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            
            Text(isActive ? "Attack simulation running: interception pulse active." : "Preview: Eve intercepts photons and can increase QBER.")
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.8))
        }
        .padding()
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .onAppear {
            withAnimation(.linear(duration: 2.2).repeatForever(autoreverses: false)) {
                phase = 1
            }
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                pulse.toggle()
            }
            withAnimation(.linear(duration: 1.6).repeatForever(autoreverses: true)) {
                sweep.toggle()
            }
        }
    }
    
    private func endpoint(icon: String, title: String, tint: Color) -> some View {
        VStack(spacing: 2) {
            Image(systemName: icon)
                .font(.caption.weight(.bold))
                .foregroundStyle(tint)
            Text(title)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.85))
        }
    }
}
