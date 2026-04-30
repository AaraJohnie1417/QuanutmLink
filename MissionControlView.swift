//
//  MissionControlView.swift
//  QuantumLink
//

import SwiftUI

struct MissionControlView: View {
    @Bindable var appState: AppState
    @Environment(\.openURL) private var openURL
    @State private var satelliteProgress: CGFloat = 0.15
    @State private var showDifferentiatorSheet = false

    /// Stable HTTPS references (NIST, ETSI, NASA, ESA, Wikipedia) for each tile’s About link.
    private enum Ref {
        static let qkdStandards = URL(string: "https://www.etsi.org/technologies/quantum-key-distribution")!
        static let nistQuantum = URL(string: "https://www.nist.gov/itl/quantum")!
        static let nasaSpaceComm = URL(string: "https://www.nasa.gov/space-communications-navigation-program/")!
        static let postQuantumCrypto = URL(string: "https://csrc.nist.gov/projects/post-quantum-cryptography")!
        static let freeSpaceOptics = URL(string: "https://en.wikipedia.org/wiki/Free-space_optical_communication")!
        static let quantumNetwork = URL(string: "https://en.wikipedia.org/wiki/Quantum_network")!
        static let bb84 = URL(string: "https://en.wikipedia.org/wiki/BB84")!
        static let esaSpaceScience = URL(string: "https://www.esa.int/Science_Exploration/Space_Science")!
        static let entanglement = URL(string: "https://en.wikipedia.org/wiki/Quantum_entanglement")!
        static let nngBeforeAfter = URL(string: "https://www.nngroup.com/articles/before-after/")!
        static let timeline = URL(string: "https://en.wikipedia.org/wiki/Timeline")!
        static let causality = URL(string: "https://en.wikipedia.org/wiki/Causality")!
        static let photon = URL(string: "https://en.wikipedia.org/wiki/Photon")!
        static let xorCipher = URL(string: "https://en.wikipedia.org/wiki/XOR_cipher")!
        static let quantumErrorCorrection = URL(string: "https://en.wikipedia.org/wiki/Quantum_error_correction")!
        static let simulation = URL(string: "https://en.wikipedia.org/wiki/Simulation")!
        static let formativeAssessment = URL(string: "https://en.wikipedia.org/wiki/Formative_assessment")!
        static let earthObs = URL(string: "https://science.nasa.gov/earth/")!
        static let whatIfAnalysis = URL(string: "https://en.wikipedia.org/wiki/What-if_analysis")!
        static let narrative = URL(string: "https://en.wikipedia.org/wiki/Narrative")!
    }

    private var officialFeaturesURL: URL? { Ref.qkdStandards }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                // Header
                Text("🛰 Satellite Orbit")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)
                
                // Orbit visualization
                orbitView
                
                // Stations
                HStack {
                    stationCard(name: appState.aliceStationName, isAlice: true)
                    Spacer()
                    stationCard(name: appState.bobStationName, isAlice: false)
                }
                .padding(.horizontal)
                
                if appState.missionStoryModeEnabled {
                    LearningJourneyPathView(appState: appState)
                        .padding(.horizontal, 16)
                }
                
                // Status Panel
                statusPanel
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(appState.beginnerGuidedMode ? "Mission Brief" : "Recommended path for first-time users")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                    Text(appState.beginnerGuidedMode
                         ? "The journey above is your syllabus: same order, one concept per screen. Use “Go to current lesson” whenever you’re unsure what’s next."
                         : "Station Selection → Satellite Pass → Photons → Bases → Key & QBER → Eve → Secure Message → Analytics → Results.")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.85))
                    Text(appState.beginnerGuidedMode
                         ? "Watch QBER: it should spike when Eve attacks and improve after a clean run."
                         : "Tip: Follow the coach marks at the bottom — Step X of 8.")
                        .font(.caption2)
                        .foregroundStyle(QuantumTheme.accent)
                    Button {
                        appState.showLearningSheet = true
                    } label: {
                        Label("Open concept primer (QKD basics)", systemImage: "book.pages")
                            .font(.caption.weight(.semibold))
                    }
                    .foregroundStyle(QuantumTheme.accent)
                }
                .padding()
                .background(QuantumTheme.accent.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal, 24)
                
                differentiatorCard
                
                if !appState.beginnerGuidedMode || appState.showAdvancedTools {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Scenario Presets")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                        Text(appState.selectedScenarioPreset.description)
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.8))
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                            ForEach(ScenarioPreset.allCases, id: \.self) { preset in
                                Button {
                                    appState.applyScenarioPreset(preset)
                                } label: {
                                    Text(preset.rawValue)
                                        .font(.caption.weight(.semibold))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 8)
                                        .background(appState.selectedScenarioPreset == preset ? QuantumTheme.accent.opacity(0.35) : .white.opacity(0.12))
                                        .foregroundStyle(.white)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                }
                            }
                        }
                    }
                    .padding()
                    .background(.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal, 24)
                }
                
                HStack {
                    Text(appState.beginnerGuidedMode ? "Guided Mission Mode" : "Advanced Mode")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(appState.beginnerGuidedMode ? .green : .yellow)
                    Spacer()
                    Button(appState.showAdvancedTools ? "Hide Advanced Tools" : "Show Advanced Tools") {
                        appState.showAdvancedTools.toggle()
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(QuantumTheme.accent)
                }
                .padding()
                .background(.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal, 24)
                
                if !appState.beginnerGuidedMode || appState.showAdvancedTools {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Instructor Demo Mode")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.white)
                            Spacer()
                            Text(appState.isDemoRunning ? "Running" : "Ready")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(appState.isDemoRunning ? .yellow : .green)
                        }
                        Text(appState.demoStatusText)
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.85))
                        Text("Scripted flow: Eve attack -> clean recovery -> comparison using current protocol and 11% QBER security envelope.")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.72))
                        ProgressView(value: appState.demoProgress)
                            .tint(QuantumTheme.accent)
                        Button(appState.isDemoRunning ? "Demo Running..." : "Run 90s Scripted Showcase") {
                            appState.runInstructorDemo()
                        }
                        .disabled(appState.isDemoRunning)
                        .font(.caption.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(appState.isDemoRunning ? .white.opacity(0.12) : QuantumTheme.accent.opacity(0.25))
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .padding()
                    .background(.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal, 24)
                }
                
                if !appState.beginnerGuidedMode || appState.showAdvancedTools {
                    HStack {
                        Label(
                            appState.simplifiedJourneyEnabled ? "Simplified Journey Enabled" : "Full Experience Enabled",
                            systemImage: appState.simplifiedJourneyEnabled ? "checkmark.circle.fill" : "slider.horizontal.3"
                        )
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(appState.simplifiedJourneyEnabled ? .green : QuantumTheme.accent)
                        Spacer()
                        Button(appState.simplifiedJourneyEnabled ? "Show Full" : "Simplify") {
                            appState.simplifiedJourneyEnabled.toggle()
                        }
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(QuantumTheme.accent)
                    }
                    .padding()
                    .background(.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal, 24)
                }
                
                Button {
                    if appState.beginnerGuidedMode {
                        appState.telemetry.logButtonClick(screen: "MissionControl", button: "StartGuidedMission")
                        appState.navigate(to: .stationSelection)
                        appState.appendMissionFeed("Guided mission started.")
                    } else if appState.missionStoryModeEnabled {
                        appState.telemetry.logButtonClick(screen: "MissionControl", button: "ContinueMissionStory")
                        appState.continueMissionStory()
                        appState.appendMissionFeed("Mission story continued: \(appState.missionStep.title).")
                    } else {
                        appState.telemetry.logButtonClick(screen: "MissionControl", button: "SelectStationsStart")
                        appState.navigate(to: .stationSelection)
                        appState.appendMissionFeed("Ground station selection opened.")
                        if appState.showWalkthrough && appState.walkthroughStep == .selectStations {
                            appState.advanceWalkthrough()
                        }
                    }
                } label: {
                    Label(appState.beginnerGuidedMode ? "Start Guided Mission" : (appState.missionStoryModeEnabled ? "Continue Mission Story" : "Select Stations & Start"), systemImage: "antenna.radiowaves.left.and.right")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            QuantumTheme.accentButtonGradient
                        )
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal, 24)
                
                if !appState.beginnerGuidedMode || appState.showAdvancedTools {
                    // Phase 2 features
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Innovation Mode")
                            .font(.headline)
                            .foregroundStyle(.white.opacity(0.8))
                        Text(
                            appState.beginnerGuidedMode
                                ? "Visible because Advanced Tools is on. Tap a card to open that module; use About for background reading in Safari."
                                : "Open any module below. About links open trusted references in Safari."
                        )
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.65))
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            phase2Button(icon: "slider.horizontal.3", title: "Satellite Control", infoURL: Ref.nasaSpaceComm) {
                                appState.navigate(to: .satelliteControl)
                            }
                            phase2Button(icon: "eye.fill", title: "Hacker Mode", infoURL: Ref.postQuantumCrypto) {
                                appState.navigate(to: .hackerMode)
                            }
                            phase2Button(icon: "cloud.sun.fill", title: "Atmosphere", infoURL: Ref.freeSpaceOptics) {
                                appState.navigate(to: .atmosphericSimulator)
                            }
                            phase2Button(icon: "star.fill", title: "Challenges", infoURL: Ref.nistQuantum) {
                                appState.navigate(to: .missionChallenges)
                            }
                            phase2Button(icon: "map.fill", title: "Quantum Map", infoURL: Ref.quantumNetwork) {
                                appState.navigate(to: .globalQuantumMap)
                            }
                            phase2Button(icon: "lock.doc", title: "Secure Message", infoURL: Ref.bb84) {
                                appState.navigate(to: .secureMessage)
                            }
                            phase2Button(icon: "network", title: "Real-World Mission", infoURL: Ref.qkdStandards) {
                                appState.navigate(to: .realWorldMission)
                            }
                            phase2Button(icon: "globe.europe.africa", title: "Orbital Lab", infoURL: Ref.esaSpaceScience) {
                                appState.navigate(to: .orbitalLab)
                            }
                            phase2Button(icon: "link.circle", title: "Entanglement Lab", infoURL: Ref.entanglement) {
                                appState.navigate(to: .entanglementLab)
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Learning Lab Patterns")
                            .font(.headline)
                            .foregroundStyle(.white.opacity(0.8))
                        Text("UI and learning-science patterns used in this app — each screen demonstrates one idea.")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.65))
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            phase2Button(icon: "rectangle.split.2x1", title: "Before / After", infoURL: Ref.nngBeforeAfter) { appState.navigate(to: .beforeAfter) }
                            phase2Button(icon: "timeline.selection", title: "Timeline", infoURL: Ref.timeline) { appState.navigate(to: .timeline) }
                            phase2Button(icon: "arrow.triangle.branch", title: "Cause → Effect", infoURL: Ref.causality) { appState.navigate(to: .causeEffect) }
                            phase2Button(icon: "sparkles", title: "Photon Journey", infoURL: Ref.photon) { appState.navigate(to: .photonJourney) }
                            phase2Button(icon: "textformat.abc", title: "Transformation", infoURL: Ref.xorCipher) { appState.navigate(to: .messageTransformation) }
                            phase2Button(icon: "waveform.badge.exclamationmark", title: "Error Map", infoURL: Ref.quantumErrorCorrection) { appState.navigate(to: .errorVisualization) }
                            phase2Button(icon: "gobackward", title: "Replay", infoURL: Ref.simulation) { appState.navigate(to: .simulationReplay) }
                            phase2Button(icon: "questionmark.circle", title: "Quiz", infoURL: Ref.formativeAssessment) { appState.navigate(to: .interactiveQuiz) }
                            phase2Button(icon: "satellite.fill", title: "Satellite View", infoURL: Ref.earthObs) { appState.navigate(to: .satellitePerspective) }
                            phase2Button(icon: "slider.horizontal.below.square.filled.and.square", title: "What If?", infoURL: Ref.whatIfAnalysis) { appState.navigate(to: .whatIfExperiment) }
                            phase2Button(icon: "book.closed", title: "Story Mode", infoURL: Ref.narrative) { appState.navigate(to: .storyMode) }
                        }
                    }
                    
                    missionFeedPanel
                }
            }
            .padding(.vertical, 24)
        }
        .background(spaceGradient)
        .cyberpunkTheme(intensity: 0.9)
        .navigationTitle("Mission Control")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                HStack(spacing: 16) {
                    Button {
                        appState.notifyAssistant("Welcome! This is the Mission Control. Select stations to begin a QKD simulation. Try Satellite Control to adjust alignment — poor alignment increases photon loss.")
                    } label: {
                        Image(systemName: "brain.head.profile")
                    }
                    Button {
                        if let officialFeaturesURL {
                            openURL(officialFeaturesURL)
                        } else {
                            appState.notifyAssistant("Official features link is not configured yet.")
                        }
                    } label: {
                        Image(systemName: "info.circle")
                    }
                    Button {
                        appState.navigate(to: .settings)
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
            }
        }
        .overlay(alignment: .bottom) {
            if appState.showWalkthrough && !appState.hasCompletedWalkthrough {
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
            appState.telemetry.enterScreen("MissionControl")
        }
        .onDisappear {
            appState.telemetry.leaveScreen("MissionControl")
        }
        .sheet(isPresented: $showDifferentiatorSheet) {
            differentiatorSheet
        }
    }
    
    private var orbitView: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h: CGFloat = 100
            let radius = w * 0.4
            let progress = (satelliteProgress - 0.15) / 0.7
            let angle = Double.pi * (1 - progress)
            let satX = w / 2 + radius * cos(angle)
            let satY = h * 0.5 - radius * 0.5 * sin(angle)
            
            ZStack {
                Path { p in
                    p.addArc(
                        center: CGPoint(x: w/2, y: h*0.5),
                        radius: radius,
                        startAngle: .degrees(180),
                        endAngle: .degrees(0),
                        clockwise: false
                    )
                }
                .stroke(QuantumTheme.accent.opacity(0.4), lineWidth: 2)
                
                Image(systemName: "satellite.antenna")
                    .font(.system(size: 32))
                    .foregroundStyle(QuantumTheme.accent)
                    .position(x: satX, y: satY)
            }
        }
        .frame(height: 110)
        .onAppear {
            withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) {
                satelliteProgress = 0.85
            }
        }
    }
    
    private func stationCard(name: String, isAlice: Bool) -> some View {
        VStack(spacing: 8) {
            Image(systemName: "antenna.radiowaves.left.and.right")
                .font(.title)
                .foregroundStyle(.green)
            Text(name)
                .font(.caption.weight(.medium))
                .foregroundStyle(.white.opacity(0.9))
            Text(isAlice ? "Alice" : "Bob")
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.6))
        }
        .frame(width: 100)
        .padding()
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private func phase2Button(icon: String, title: String, infoURL: URL? = nil, action: @escaping () -> Void) -> some View {
        VStack(spacing: 8) {
            Button(action: action) {
                VStack(spacing: 8) {
                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundStyle(QuantumTheme.accent)
                    Text(title)
                        .font(.caption)
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
            }
            if let infoURL {
                Link(destination: infoURL) {
                    Label("About", systemImage: "info.circle")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(QuantumTheme.accent)
                }
            }
        }
        .padding()
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private var statusPanel: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                Text("Satellite: Connected")
                    .foregroundStyle(.white)
                Spacer()
            }
            HStack {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                Text("Photon Link: Ready")
                    .foregroundStyle(.white)
                Spacer()
            }
        }
        .padding()
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 24)
    }
    
    private var missionFeedPanel: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Live Mission Feedback")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                Spacer()
                Button("Explain This Step") {
                    appState.notifyAssistant("Mission Control manages satellite readiness, station pairing, and simulation launch. This mirrors operations before real QKD transmission.")
                }
                .font(.caption)
                .foregroundStyle(QuantumTheme.accent)
            }
            if appState.missionFeed.isEmpty {
                Text("Satellite aligned with ground stations.")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.75))
            } else {
                ForEach(Array(appState.missionFeed.prefix(4).enumerated()), id: \.offset) { _, item in
                    Text("• \(item)")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.8))
                        .lineLimit(2)
                }
            }
        }
        .padding()
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 24)
    }
    
    private var differentiatorCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("How this app is different")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
            Text("Not just a theory slideshow. You run a real mission: attack first, recover second, then compare the outcome.")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.88))
            Button("See Full Difference") {
                showDifferentiatorSheet = true
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(QuantumTheme.accent)
        }
        .padding()
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 24)
    }
    
    private var differentiatorSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Why QuantumLink stands out")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.white)
                    
                    differenceBlock(
                        title: "1) Two-attempt story (Attack vs Clean)",
                        details: "Most demos show one run. This app makes you run both an Eve attack and a clean recovery so the security difference becomes obvious."
                    )
                    
                    differenceBlock(
                        title: "2) Live defense signal",
                        details: "You see QBER behavior during the mission, not only at the end. That helps users understand when communication becomes risky."
                    )
                    
                    differenceBlock(
                        title: "3) Actionable outcome",
                        details: "Results are simplified into one insight, one grade, and one recommended SOP action, so even first-time users know what to do next."
                    )
                    
                    differenceBlock(
                        title: "4) Demo-ready and educational",
                        details: "Built for viva/presentation use: guided mission path, plain language, and exportable report for quick explanation."
                    )
                    
                    Text("In short: this app teaches decision-making, not just definitions.")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(QuantumTheme.accent)
                }
                .padding(20)
            }
            .background(spaceGradient)
            .navigationTitle("App Difference")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        showDifferentiatorSheet = false
                    }
                    .foregroundStyle(QuantumTheme.accent)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
    
    private func differenceBlock(title: String, details: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
            Text(details)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.86))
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
