import SwiftUI

struct InterceptionTestView: View {
    @Bindable var appState: AppState
    @State private var isInterceptionRunning = false
    @State private var interceptionStatus = ""
    @State private var latestQber: Double?
    @State private var baselineQber: Double = 0
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Interception Test")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("What this screen does")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text("Runs a full transmission with Eve enabled. If QBER rises above 11%, interception is detected and the key is rejected.")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.85))
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.red.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                Button("Run Interception Test") {
                    runInterceptionTest()
                }
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .padding()
                .background(isInterceptionRunning ? Color.gray.opacity(0.45) : Color.red.opacity(0.35))
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .disabled(isInterceptionRunning)
                
                if isInterceptionRunning {
                    HStack(spacing: 10) {
                        ProgressView().tint(.red)
                        Text("Running secure channel attack simulation...")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.85))
                    }
                }
                
                if !interceptionStatus.isEmpty {
                    Text(interceptionStatus)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.9))
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.white.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                
                if let qber = latestQber {
                    let rise = max(0, qber - baselineQber)
                    VStack(spacing: 10) {
                        statRow("Baseline QBER", "\(String(format: "%.1f", baselineQber))%")
                        statRow("Final QBER", "\(String(format: "%.1f", qber))%")
                        statRow("QBER Increase", "+\(String(format: "%.1f", rise))%")
                        statRow("Threshold", "11.0%")
                        statRow("Result", qber > 11 ? "Interception detected" : "No critical disturbance")
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    if qber > 11 {
                        Text("QBER raised from \(String(format: "%.1f", baselineQber))% to \(String(format: "%.1f", qber))%, crossed 11%, so the key is REJECTED.")
                            .font(.caption)
                            .foregroundStyle(.red)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(.red.opacity(0.2))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
                
                Button("Go to Eavesdropper Details") {
                    appState.navigate(to: .eavesdropper)
                }
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.white.opacity(0.14))
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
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
        .cyberpunkTheme(intensity: 1.2)
        .navigationTitle("Interception Test")
        .onAppear {
            appState.telemetry.enterScreen("InterceptionTest")
        }
        .onDisappear {
            appState.telemetry.leaveScreen("InterceptionTest")
        }
    }
    
    private func runInterceptionTest() {
        appState.telemetry.logButtonClick(screen: "InterceptionTest", button: "RunInterceptionTest")
        isInterceptionRunning = true
        interceptionStatus = "Running interception test..."
        baselineQber = appState.engine.qber
        latestQber = nil
        
        appState.engine.eveEnabled = true
        appState.engine.reset()
        appState.engine.eveEnabled = true
        appState.engine.startTransmission()
        appState.appendMissionFeed("Dedicated interception test started.")
        
        Task {
            var finished = false
            for _ in 0..<50 {
                try? await Task.sleep(nanoseconds: 250_000_000)
                await MainActor.run {
                    if appState.engine.transmissionPhase == .complete {
                        finished = true
                        isInterceptionRunning = false
                        latestQber = appState.engine.qber
                        if appState.engine.qber > 11 {
                            appState.unlock(.detectedEavesdropper)
                            interceptionStatus = "QBER raised to \(String(format: "%.1f", appState.engine.qber))% (>11%). Key rejected."
                            appState.notifyAssistant("Security alert: QBER increased to \(String(format: "%.1f", appState.engine.qber))%. Interception detected.")
                        } else {
                            interceptionStatus = "Simulation finished. QBER: \(String(format: "%.1f", appState.engine.qber))%"
                        }
                    }
                }
                if finished { break }
            }
            if !finished {
                await MainActor.run {
                    isInterceptionRunning = false
                    interceptionStatus = "Simulation timeout. Please try again."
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
