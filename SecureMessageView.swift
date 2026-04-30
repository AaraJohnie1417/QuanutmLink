import SwiftUI

struct SecureMessageView: View {
    @Bindable var appState: AppState
    @State private var typedMessage: String = "HELLO"
    @State private var generatedKeyBits = 0
    @State private var isGeneratingKey = false
    @State private var preparingCleanTransmission = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Send a Message Securely ✉️")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(appState.beginnerGuidedMode ? "What you do" : "Encryption with \(appState.engine.selectedProtocol.rawValue)")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text(appState.beginnerGuidedMode
                         ? "Type a short message, generate key bits, then encrypt. This is Attempt 2 (clean channel)."
                         : "This screen uses the sifted quantum key generated from the protocol flow. In BB84, only matched-basis bits are used for encryption.")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.85))
                    if appState.awaitingCleanAttempt {
                        Text("Attempt 2: Clean recovery mode (Eve disabled, fresh key expected).")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.green)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                
                if !appState.beginnerGuidedMode {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("What this screen teaches")
                            .font(.headline)
                            .foregroundStyle(.white)
                        Text("QKD shares a secret key first, then your message is encrypted with XOR.\nFollow this flow: Type message -> Generate Quantum Key -> Encrypt With QKD Key.")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.85))
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(QuantumTheme.accent.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                TextField("Type a message", text: $typedMessage)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .padding()
                    .background(.white.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .frame(maxWidth: .infinity, alignment: .leading)

                let msgBits = binaryString(for: typedMessage)
                let keyBits = repeatedKeyBits(source: appState.engine.siftedKey, targetCount: msgBits.count)
                let encrypted = xorBits(lhs: msgBits, rhs: keyBits)
                let quantumChannelReady = !preparingCleanTransmission
                    && !appState.engine.isTransmitting
                    && !appState.engine.siftedKey.isEmpty
                let generateButtonEnabled = quantumChannelReady && !isGeneratingKey
                let canEncrypt = !isGeneratingKey
                    && generatedKeyBits >= 64
                    && !appState.engine.siftedKey.isEmpty

                if appState.beginnerGuidedMode {
                    bitCard(title: "Encrypted Preview", value: groupedBits(encrypted), color: .green)
                } else {
                    bitCard(title: "Binary Message", value: groupedBits(msgBits))
                    bitCard(title: "QKD Key Bits", value: groupedBits(keyBits))
                    bitCard(title: "Encrypted Result", value: groupedBits(encrypted), color: .green)
                }
                
                if !appState.beginnerGuidedMode {
                    Text("How to read this: Binary Message XOR QKD Key Bits = Encrypted Result")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.8))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                
                Text(keyProgressStatusTitle())
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.9))
                Text(keyProgressStatusSubtitle())
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.65))
                ProgressView(value: min(1, Double(generatedKeyBits) / 128.0))
                    .tint(QuantumTheme.accent)
                Text(channelProgressCaption())
                    .font(.system(.caption, design: .monospaced))
                    .foregroundStyle(QuantumTheme.accent)

                Button(isGeneratingKey ? "Generating..." : "Generate Quantum Key") {
                    guard !isGeneratingKey, quantumChannelReady else { return }
                    isGeneratingKey = true
                    generatedKeyBits = 0
                    Task {
                        for _ in 0..<32 {
                            try? await Task.sleep(nanoseconds: 80_000_000)
                            await MainActor.run { generatedKeyBits = min(128, generatedKeyBits + 4) }
                        }
                        await MainActor.run {
                            isGeneratingKey = false
                            appState.appendMissionFeed("Quantum key generated for secure message.")
                        }
                    }
                }
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.white.opacity(0.16))
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .disabled(!generateButtonEnabled)
                .opacity(isGeneratingKey || quantumChannelReady ? 1.0 : 0.45)

                Button("Encrypt With QKD Key") {
                    let started = Date()
                    appState.plainMessage = typedMessage
                    appState.encryptedMessageBits = encrypted
                    appState.unlock(.firstMessageSent)
                    if appState.missionStoryModeEnabled {
                        appState.setMissionStep(.learningAnalytics)
                    }
                    appState.appendMissionFeed("Message encrypted with QKD key.")
                    appState.notifyAssistant("Message converted to binary and XOR-encrypted with the sifted QKD key.")
                    let elapsedMs = Int(Date().timeIntervalSince(started) * 1000)
                    appState.telemetry.logButtonClick(screen: "SecureMessage", button: "EncryptWithQKD")
                    appState.logDecision(
                        "Encrypted message with QKD key",
                        rationale: appState.awaitingCleanAttempt
                            ? "Attempt 2 validates communication after clean reset."
                            : "Learner verified secure messaging path."
                    )
                    appState.telemetry.logMessageSimulation(
                        messageBits: msgBits.count,
                        keyBits: keyBits.count,
                        encryptionTimeMs: elapsedMs,
                        attackDetected: appState.engine.qber > 11
                    )
                    if appState.awaitingCleanAttempt {
                        let qber = appState.engine.qber
                        let siftedCount = appState.engine.siftedKey.count
                        let encryptedBitCount = encrypted.count
                        let messageCopy = typedMessage
                        DispatchQueue.main.async {
                            appState.recordAttempt(
                                kind: .clean,
                                qber: qber,
                                keyBits: siftedCount,
                                encryptedBits: encryptedBitCount,
                                message: messageCopy
                            )
                        }
                    }
                }
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .padding()
                .background(QuantumTheme.accent.opacity(0.3))
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .disabled(!canEncrypt)
                .opacity(canEncrypt ? 1.0 : 0.5)
                
                if !canEncrypt {
                    Text(encryptionBlockedReason())
                        .font(.caption)
                        .foregroundStyle(.orange)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                if !appState.encryptedMessageBits.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Message encrypted")
                            .font(.headline)
                            .foregroundStyle(.white)
                        Text(
                            appState.beginnerGuidedMode
                                ? "Next: open Analytics to see how your clean channel compares on the dashboard."
                                : "Continue to Analytics for key rate, QBER, and channel summaries."
                        )
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.85))
                        Button {
                            appState.telemetry.logButtonClick(screen: "SecureMessage", button: "ContinueToAnalytics")
                            appState.navigate(to: .analytics)
                        } label: {
                            Text(
                                appState.missionStoryModeEnabled
                                    ? "Continue Mission Story: Analytics"
                                    : "Continue to Analytics"
                            )
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(QuantumTheme.accent.opacity(0.38))
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                
                if preparingCleanTransmission {
                    HStack(spacing: 8) {
                        ProgressView().tint(.green)
                        Text("Preparing clean transmission and auto-resetting QBER...")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.85))
                    }
                }
                
                if appState.eveAttempt != nil && appState.cleanAttempt != nil {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Difference Between Attempts")
                            .font(.headline)
                            .foregroundStyle(.white)
                        Text(appState.attemptsComparisonText)
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.85))
                        Text(appState.operationalRecommendation)
                            .font(.caption2)
                            .foregroundStyle(.green.opacity(0.9))
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.green.opacity(0.14))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    
                    Button("View Final Results + Export") {
                        appState.navigate(to: .results)
                    }
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.green.opacity(0.28))
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                
                if !appState.beginnerGuidedMode {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("What screen is next?")
                            .font(.headline)
                            .foregroundStyle(.white)
                        Text(nextScreenGuidanceText())
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.85))
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                
                if !(appState.simplifiedJourneyEnabled && !appState.beginnerGuidedMode) {
                    Divider().background(.white.opacity(0.2))
                    
                    Text("Try Breaking the System")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text("Open a dedicated screen to run and analyze interception behavior.")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.8))
                    Button("Open Interception Test Screen") {
                        appState.telemetry.logButtonClick(screen: "SecureMessage", button: "OpenInterceptionScreen")
                        appState.navigate(to: .interceptionTest)
                    }
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red.opacity(0.35))
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    Text("Quantum Chat")
                        .font(.headline)
                        .foregroundStyle(.white)
                    chatBubble(from: "Alice", text: appState.chatAliceMessage)
                    chatBubble(from: "Bob", text: appState.chatBobMessage)
                }

                if !appState.beginnerGuidedMode {
                    Button("Explain This Step") {
                        appState.telemetry.logButtonClick(screen: "SecureMessage", button: "ExplainStep")
                        appState.notifyAssistant("QKD does not transmit the message directly. It shares a key. The message is then encrypted classically using that key.")
                    }
                    .font(.caption)
                    .foregroundStyle(QuantumTheme.accent)
                }

                if !appState.simplifiedJourneyEnabled {
                    achievementsPanel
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
        .cyberpunkTheme(intensity: 1.0)
        .navigationTitle("Secure Message")
        .overlay(alignment: .bottom) {
            if appState.showWalkthrough && appState.walkthroughStep == .sendMessage {
                GuidedWalkthroughOverlay(
                    step: appState.walkthroughStep,
                    onNext: { appState.advanceWalkthrough() },
                    onDismiss: { appState.dismissWalkthrough() }
                )
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }
        }
        .onAppear {
            appState.telemetry.enterScreen("SecureMessage")
            if appState.awaitingCleanAttempt {
                appState.showAssistant = false
            }
            prepareCleanAttemptIfNeeded()
        }
        .onChange(of: appState.engine.siftedKey) { _, newValue in
            if newValue.isEmpty {
                generatedKeyBits = 0
                isGeneratingKey = false
            }
        }
        .onDisappear {
            appState.telemetry.leaveScreen("SecureMessage")
        }
    }

    private func keyProgressStatusTitle() -> String {
        if preparingCleanTransmission || appState.engine.isTransmitting {
            return "Quantum channel running"
        }
        if appState.engine.siftedKey.isEmpty {
            return "Waiting for sifted key"
        }
        if isGeneratingKey {
            return "Binding to your sifted key"
        }
        return "Ready for messaging step"
    }

    private func keyProgressStatusSubtitle() -> String {
        if preparingCleanTransmission {
            return "Preparing Attempt 2: Eve is off and a fresh key is being generated. This takes a few seconds."
        }
        if appState.engine.isTransmitting {
            return "Photons are in flight; the sifted key appears when transmission completes."
        }
        if appState.engine.siftedKey.isEmpty {
            return "The progress bar below only reflects the messaging step. It cannot finish until the link produces a real sifted key."
        }
        if isGeneratingKey {
            return "Short animation — then you can encrypt with the XOR step."
        }
        return "Tap Generate Quantum Key, then Encrypt. Sifted key on link: \(appState.engine.siftedKey.count) bits."
    }

    private func channelProgressCaption() -> String {
        if preparingCleanTransmission || appState.engine.isTransmitting {
            return "Link: \(appState.engine.siftedKey.count) sifted bits · phase: \(phaseLabel(appState.engine.transmissionPhase))"
        }
        if appState.engine.siftedKey.isEmpty {
            return "Messaging step progress: \(generatedKeyBits) / 128 (needs live sifted key)"
        }
        return "Key step progress: \(generatedKeyBits) / 128 · sifted: \(appState.engine.siftedKey.count) bits"
    }

    private func phaseLabel(_ phase: QKDEngine.TransmissionPhase) -> String {
        switch phase {
        case .idle: return "idle"
        case .satelliteOrbit: return "satellite"
        case .photonStream: return "photons"
        case .basisReveal: return "bases"
        case .keySifting: return "sifting"
        case .complete: return "complete"
        }
    }

    private func bitCard(title: String, value: String, color: Color = QuantumTheme.accent) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))
            Text(value)
                .font(.system(size: 12, design: .monospaced))
                .foregroundStyle(color)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private func chatBubble(from: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(from)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.6))
            Text(text)
                .foregroundStyle(.white)
                .padding(10)
                .background(.white.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }

    private var achievementsPanel: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Mission Achievements 🎯")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
            ForEach(Achievement.allCases, id: \.self) { a in
                HStack {
                    Image(systemName: appState.achievements.contains(a) ? "checkmark.seal.fill" : "seal")
                        .foregroundStyle(appState.achievements.contains(a) ? .green : .white.opacity(0.4))
                    Text(a.rawValue)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.85))
                }
            }
        }
        .padding()
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private func binaryString(for message: String) -> String {
        message.utf8.map { String($0, radix: 2).leftPad(to: 8) }.joined()
    }

    private func repeatedKeyBits(source: String, targetCount: Int) -> String {
        guard !source.isEmpty else { return String(repeating: "0", count: targetCount) }
        var out = ""
        while out.count < targetCount { out += source }
        return String(out.prefix(targetCount))
    }

    private func xorBits(lhs: String, rhs: String) -> String {
        zip(lhs, rhs).map { $0 == $1 ? "0" : "1" }.joined()
    }

    private func groupedBits(_ bits: String) -> String {
        stride(from: 0, to: bits.count, by: 8).map { i in
            let s = bits.index(bits.startIndex, offsetBy: i)
            let e = bits.index(s, offsetBy: min(8, bits.count - i), limitedBy: bits.endIndex) ?? bits.endIndex
            return String(bits[s..<e])
        }.joined(separator: " ")
    }
    
    private func encryptionBlockedReason() -> String {
        if isGeneratingKey { return "Wait: the messaging key step is still running." }
        if preparingCleanTransmission || appState.engine.isTransmitting {
            return "Wait until the quantum channel finishes; then tap Generate Quantum Key."
        }
        if appState.engine.siftedKey.isEmpty {
            return "No sifted key on the link yet. Finish the in-flight transmission or run key generation from the mission flow."
        }
        if generatedKeyBits < 64 { return "Tap Generate Quantum Key to finish the step (needs 64+ on the progress bar)." }
        return "Encryption is currently unavailable."
    }
    
    private func nextScreenGuidanceText() -> String {
        if appState.awaitingCleanAttempt {
            return "Run clean attempt now: generate key and encrypt your own message to compare with Eve attack results."
        }
        if appState.missionStoryModeEnabled {
            if appState.missionStep.rawValue >= MissionStoryStep.learningAnalytics.rawValue || !appState.encryptedMessageBits.isEmpty {
                return "Next required screen: Analytics. Tap \"Continue Mission Story: Analytics\"."
            }
            return "Next required action: Encrypt a message first. After encryption, continue to Analytics."
        }
        if appState.simplifiedJourneyEnabled {
            return "Next required screen: Analytics. Encrypt a message, then continue."
        }
        return "Recommended next screens: Interception Test (security check) or Analytics (performance summary)."
    }
    
    private func prepareCleanAttemptIfNeeded() {
        guard appState.shouldPrepareCleanTransmission else { return }
        appState.shouldPrepareCleanTransmission = false
        preparingCleanTransmission = true
        appState.engine.eveEnabled = false
        if !appState.engine.isTransmitting && appState.engine.transmissionPhase != .complete {
            appState.engine.startTransmission()
        }
        Task {
            for _ in 0..<60 {
                try? await Task.sleep(nanoseconds: 250_000_000)
                if appState.engine.transmissionPhase == .complete {
                    await MainActor.run {
                        preparingCleanTransmission = false
                        appState.appendMissionFeed("Clean attempt channel prepared. QBER reset and key regenerated.")
                    }
                    return
                }
            }
            await MainActor.run {
                preparingCleanTransmission = false
            }
        }
    }
}

private extension String {
    func leftPad(to count: Int) -> String {
        if self.count >= count { return self }
        return String(repeating: "0", count: count - self.count) + self
    }
}
