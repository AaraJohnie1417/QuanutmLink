//
//  AppState.swift
//  QuantumLink
//
//  Central app state and navigation flow
//

import SwiftUI
import Foundation

// MARK: - Ground Station
struct GroundStation: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let icon: String
    let latitude: Double
    let longitude: Double
}

// MARK: - Navigation Flow
enum AppScreen: Hashable {
    case missionControl
    case stationSelection
    case satellitePass
    case photonTransmission
    case basisSelection
    case keyGeneration
    case eavesdropper
    case eveAttackProcess
    case analytics
    case results
    case learning
    case settings
    // Phase 2
    case satelliteControl
    case hackerMode
    case atmosphericSimulator
    case missionChallenges
    case globalQuantumMap
    case secureMessage
    case interceptionTest
    case realWorldMission
    // Learning lab patterns
    case beforeAfter
    case timeline
    case causeEffect
    case photonJourney
    case messageTransformation
    case errorVisualization
    case simulationReplay
    case interactiveQuiz
    case satellitePerspective
    case whatIfExperiment
    case storyMode
    case researchReport
    case orbitalLab
    case entanglementLab
}

// MARK: - App State
@Observable
final class AppState {
    var hasLaunched = false
    /// Opens Learn QKD reference from launch or Mission Control without dead navigation.
    var showLearningSheet = false
    /// Short pop-up explainer when moving forward to a new screen (learning journey).
    var learningScreenIntrosEnabled = true
    var showScreenIntroPopup = false
    var screenIntroTitle = ""
    var screenIntroBody = ""
    var navigationPath: [AppScreen] = []
    var showLearning = false
    var showSettings = false
    var showSatelliteControl = false
    var showHackerMode = false
    var showAtmospheric = false
    var showChallenges = false
    var showQuantumMap = false
    var showRealWorldMission = false
    var simplifiedJourneyEnabled = true
    var beginnerGuidedMode = true
    var showAdvancedTools = false
    
    // Station selection
    var stations: [GroundStation] = [
        GroundStation(name: "Chennai", icon: "globe.asia.australia.fill", latitude: 13.0827, longitude: 80.2707),
        GroundStation(name: "Tokyo", icon: "globe.asia.australia.fill", latitude: 35.6762, longitude: 139.6503),
        GroundStation(name: "London", icon: "globe.europe.africa.fill", latitude: 51.5072, longitude: -0.1276),
        GroundStation(name: "New York", icon: "globe.americas.fill", latitude: 40.7128, longitude: -74.0060)
    ]
    var aliceStation: GroundStation?
    var bobStation: GroundStation?
    
    // Simulation
    let engine = QKDEngine()
    let telemetry = TelemetryStore()
    var transmissionStartTime: Date?
    var transmissionDuration: TimeInterval = 0
    
    // AI Assistant messages
    var assistantMessage: String?
    var showAssistant: Bool = false
    var missionFeed: [String] = []
    
    // Mission challenge
    var activeChallenge: MissionChallenge?
    
    // Guided walkthrough
    var hasCompletedWalkthrough = false
    var walkthroughStep: WalkthroughStep = .welcome
    var showWalkthrough = true
    
    // Mission story flow
    var missionStoryModeEnabled: Bool = true
    var missionStep: MissionStoryStep = .launchSetup
    
    // Secure message mode / quantum chat
    var plainMessage: String = "HELLO"
    var encryptedMessageBits: String = ""
    var decryptedMessagePreview: String = ""
    var chatAliceMessage: String = "HELLO BOB"
    var chatBobMessage: String = "KEY RECEIVED"
    
    // Achievements
    var achievements: Set<Achievement> = []
    
    // Two-attempt lab flow
    var eveAttempt: AttemptSnapshot?
    var cleanAttempt: AttemptSnapshot?
    var awaitingCleanAttempt = false
    var shouldPrepareCleanTransmission = false
    var decisionTimeline: [DecisionLogEntry] = []
    var isDemoRunning = false
    var demoStatusText = "Demo idle."
    var demoProgress: Double = 0
    var replayNarration: [ReplayNarrationStep] = []
    var replayIndex = 0
    var isReplayPlaying = false
    var selectedScenarioPreset: ScenarioPreset = .clear
    
    var aliceStationName: String { aliceStation?.name ?? "Alice" }
    var bobStationName: String { bobStation?.name ?? "Bob" }
    var currentScreen: AppScreen { navigationPath.last ?? .missionControl }
    
    /// Core syllabus screens for guided mode. When `showAdvancedTools` is on, learners may open
    /// Innovation Mode + Learning Lab tiles from Mission Control — those destinations must be allowed too.
    private var guidedAllowedScreens: Set<AppScreen> {
        var allowed: Set<AppScreen> = [
            .missionControl,
            .learning,
            .stationSelection,
            .satellitePass,
            .photonTransmission,
            .basisSelection,
            .keyGeneration,
            .eavesdropper,
            .eveAttackProcess,
            .secureMessage,
            .analytics,
            .results,
            .settings,
        ]
        if showAdvancedTools {
            allowed.formUnion(Self.guidedAdvancedExplorationScreens)
        }
        return allowed
    }

    private static let guidedAdvancedExplorationScreens: Set<AppScreen> = [
        .satelliteControl,
        .hackerMode,
        .atmosphericSimulator,
        .missionChallenges,
        .globalQuantumMap,
        .realWorldMission,
        .orbitalLab,
        .entanglementLab,
        .interceptionTest,
        .researchReport,
        .beforeAfter,
        .timeline,
        .causeEffect,
        .photonJourney,
        .messageTransformation,
        .errorVisualization,
        .simulationReplay,
        .interactiveQuiz,
        .satellitePerspective,
        .whatIfExperiment,
        .storyMode,
    ]
    
    func startSimplifiedJourney() {
        hasLaunched = true
        simplifiedJourneyEnabled = true
        beginnerGuidedMode = true
        showWalkthrough = false
        hasCompletedWalkthrough = true
        missionStoryModeEnabled = true
        missionStep = .launchSetup
        navigationPath = [.stationSelection]
        appendMissionFeed("Simplified mission started.")
    }
    
    func startFullExperience() {
        hasLaunched = true
        simplifiedJourneyEnabled = false
        beginnerGuidedMode = false
        showWalkthrough = true
        hasCompletedWalkthrough = false
        walkthroughStep = .welcome
        missionStoryModeEnabled = true
        missionStep = .launchSetup
        navigationPath = []
        appendMissionFeed("Full experience started.")
    }
    
    func resetForNewSimulation() {
        navigationPath = []
        engine.reset()
        missionStep = .launchSetup
    }
    
    func goToStationSelection() {
        navigationPath = [.stationSelection]
    }
    
    func completeSimulation() {
        transmissionDuration = transmissionStartTime.map { Date().timeIntervalSince($0) } ?? 0
        telemetry.logSimulationRun(engine: engine, transmissionSeconds: transmissionDuration)
        if engine.isKeySecure {
            logDecision("Key accepted", rationale: "QBER stayed below threshold; secure communication allowed.")
        } else {
            logDecision("Key discarded", rationale: "QBER exceeded threshold; protocol safety rule applied.")
        }
    }
    
    func notifyAssistant(_ message: String) {
        assistantMessage = message
        showAssistant = true
        appendMissionFeed(message)
    }
    
    func appendMissionFeed(_ event: String) {
        missionFeed.insert(event, at: 0)
        if missionFeed.count > 12 {
            missionFeed.removeLast()
        }
    }
    
    func logDecision(_ action: String, rationale: String) {
        decisionTimeline.insert(
            DecisionLogEntry(timestamp: Date(), action: action, rationale: rationale, missionStep: missionStep.title),
            at: 0
        )
        if decisionTimeline.count > 50 {
            decisionTimeline.removeLast()
        }
    }
    
    func advanceWalkthrough() {
        switch walkthroughStep {
        case .welcome: walkthroughStep = .selectStations
        case .selectStations: walkthroughStep = .startTransmission
        case .startTransmission: walkthroughStep = .watchPhotons
        case .watchPhotons: walkthroughStep = .reviewKey
        case .reviewKey: walkthroughStep = .testEavesdropper
        case .testEavesdropper: walkthroughStep = .sendMessage
        case .sendMessage:
            walkthroughStep = .complete
            hasCompletedWalkthrough = true
            showWalkthrough = false
            telemetry.logTutorial(completed: true)
        case .complete:
            showWalkthrough = false
        }
    }
    
    func dismissWalkthrough() {
        showWalkthrough = false
        hasCompletedWalkthrough = true
        telemetry.logTutorial(completed: false)
    }
    
    func unlock(_ achievement: Achievement) {
        achievements.insert(achievement)
    }
    
    func setMissionStep(_ step: MissionStoryStep) {
        if step.rawValue > missionStep.rawValue {
            missionStep = step
        } else if step == .launchSetup {
            missionStep = step
        }
    }
    
    func advanceMissionStep() {
        guard missionStep != .completed else { return }
        let next = MissionStoryStep(rawValue: missionStep.rawValue + 1) ?? .completed
        missionStep = next
    }
    
    func missionProgressText() -> String {
        "Step \(min(missionStep.rawValue + 1, MissionStoryStep.completed.rawValue + 1))/\(MissionStoryStep.completed.rawValue + 1)"
    }
    
    var currentMissionTargetScreen: AppScreen? {
        guard missionStoryModeEnabled else { return nil }
        return missionStep.journeyDestination
    }
    
    func continueMissionStory() {
        guard missionStoryModeEnabled, let target = currentMissionTargetScreen else { return }
        navigate(to: target)
    }
    
    /// Call when `navigationPath` changes (e.g. from `onChange`). Shows a simple explainer on forward jumps, not on single-step Back.
    func applyNavigationIntroIfNeeded(oldPath: [AppScreen], newPath: [AppScreen]) {
        guard hasLaunched, learningScreenIntrosEnabled else {
            showScreenIntroPopup = false
            return
        }
        guard beginnerGuidedMode || missionStoryModeEnabled else {
            showScreenIntroPopup = false
            return
        }
        guard let screen = newPath.last else {
            showScreenIntroPopup = false
            return
        }
        let oldLast = oldPath.last
        if screen == oldLast { return }
        let singleStepBack = newPath.count + 1 == oldPath.count
            && newPath == Array(oldPath.prefix(newPath.count))
        if singleStepBack { return }
        guard let intro = screen.learningIntro else {
            showScreenIntroPopup = false
            return
        }
        screenIntroTitle = intro.title
        screenIntroBody = intro.body
        showScreenIntroPopup = true
    }
    
    func dismissScreenIntro() {
        showScreenIntroPopup = false
    }
    
    /// Jump to a lesson the user has already reached, or the current one (BYJU-style path taps).
    func openJourneyStep(_ step: MissionStoryStep) {
        let screen = step.journeyDestination
        let current = missionStep.rawValue
        let target = step.rawValue
        guard missionStoryModeEnabled else {
            notifyAssistant("Turn on mission story in Settings to use the learning path.")
            return
        }
        guard target <= current || missionStep == .completed else {
            notifyAssistant("Finish your current lesson first — it’s highlighted as NOW on your learning journey.")
            return
        }
        if let idx = navigationPath.firstIndex(of: screen) {
            navigationPath = Array(navigationPath.prefix(through: idx))
        } else {
            navigationPath = [screen]
        }
        appendMissionFeed("Opened: \(step.title)")
    }
    
    /// Begin a mission challenge: jump to station selection and keep `activeChallenge` for UI hints.
    /// Do not call `dismiss()` after mutating `navigationPath` — that can pop the new top screen.
    func startMissionChallenge(_ challenge: MissionChallenge) {
        activeChallenge = challenge
        navigationPath = [.stationSelection]
        appendMissionFeed("Challenge started: \(challenge.description)")
    }
    
    func navigate(to screen: AppScreen) {
        if beginnerGuidedMode && !guidedAllowedScreens.contains(screen) {
            appendMissionFeed("Advanced screen hidden in Guided Mission.")
            notifyAssistant("That screen is not part of the guided path. Tap “Show Advanced Tools” on Mission Control, then try again.")
            return
        }
        if navigationPath.last == screen { return }
        if let existingIndex = navigationPath.firstIndex(of: screen) {
            navigationPath = Array(navigationPath.prefix(through: existingIndex))
            return
        }
        navigationPath.append(screen)
    }
    
    var shouldShowLiveDeltaHud: Bool {
        guard qberDeltaText != nil else { return false }
        switch currentScreen {
        case .stationSelection, .satellitePass, .photonTransmission, .basisSelection, .keyGeneration, .eavesdropper, .eveAttackProcess, .secureMessage, .analytics, .results:
            return true
        default:
            return false
        }
    }
    
    func applyScenarioPreset(_ preset: ScenarioPreset) {
        selectedScenarioPreset = preset
        switch preset {
        case .clear:
            engine.atmosphericNoise = 0.01
            engine.cloudCover = 0.05
            engine.solarRadiation = 0.08
            engine.atmosphericTurbulence = 0.05
            engine.orbitHeight = 92
            engine.beamAlignment = 95
            engine.mirrorAngle = 94
            engine.laserStabilization = 95
            engine.noiseInjectionEnabled = false
            engine.detectorBlindingEnabled = false
            engine.eveEnabled = false
        case .storm:
            engine.atmosphericNoise = 0.06
            engine.cloudCover = 0.75
            engine.solarRadiation = 0.20
            engine.atmosphericTurbulence = 0.55
            engine.orbitHeight = 84
            engine.beamAlignment = 82
            engine.mirrorAngle = 81
            engine.laserStabilization = 80
            engine.noiseInjectionEnabled = false
            engine.detectorBlindingEnabled = false
            engine.eveEnabled = false
        case .hostile:
            engine.atmosphericNoise = 0.04
            engine.cloudCover = 0.22
            engine.solarRadiation = 0.24
            engine.atmosphericTurbulence = 0.22
            engine.orbitHeight = 86
            engine.beamAlignment = 86
            engine.mirrorAngle = 85
            engine.laserStabilization = 84
            engine.noiseInjectionEnabled = true
            engine.detectorBlindingEnabled = false
            engine.eveEnabled = true
        case .jammed:
            engine.atmosphericNoise = 0.09
            engine.cloudCover = 0.18
            engine.solarRadiation = 0.34
            engine.atmosphericTurbulence = 0.48
            engine.orbitHeight = 72
            engine.beamAlignment = 70
            engine.mirrorAngle = 68
            engine.laserStabilization = 62
            engine.noiseInjectionEnabled = true
            engine.detectorBlindingEnabled = true
            engine.eveEnabled = false
        }
        appendMissionFeed("Scenario preset applied: \(preset.rawValue).")
        logDecision("Scenario preset changed", rationale: preset.description)
    }
    
    func recordAttempt(
        kind: AttemptKind,
        qber: Double,
        keyBits: Int,
        encryptedBits: Int,
        message: String
    ) {
        let snapshot = AttemptSnapshot(
            kind: kind,
            timestamp: Date(),
            qber: qber,
            keyBits: keyBits,
            encryptedBits: encryptedBits,
            message: message
        )
        switch kind {
        case .eveAttack:
            eveAttempt = snapshot
            awaitingCleanAttempt = true
            logDecision("Attempt 1: Eve attack", rationale: "Captured intercepted channel behavior for comparison.")
        case .clean:
            cleanAttempt = snapshot
            awaitingCleanAttempt = false
            logDecision("Attempt 2: Clean run", rationale: "Captured baseline secure channel after reset.")
        }
        buildReplayNarration()
    }
    
    func prepareCleanAttempt() {
        shouldPrepareCleanTransmission = true
        encryptedMessageBits = ""
        plainMessage = ""
        engine.reset()
        engine.eveEnabled = false
    }
    
    var attemptsComparisonText: String {
        guard let eve = eveAttempt, let clean = cleanAttempt else {
            return "Complete both attempts to view the comparison."
        }
        let qberDrop = eve.qber - clean.qber
        let keyGain = clean.keyBits - eve.keyBits
        return "Attempt 1 (Eve) QBER: \(String(format: "%.1f", eve.qber))%, Attempt 2 (Clean) QBER: \(String(format: "%.1f", clean.qber))%. Difference: \(String(format: "%.1f", qberDrop))% lower QBER in clean run, key bits change: \(keyGain)."
    }
    
    var qberDeltaText: String? {
        guard let eve = eveAttempt, let clean = cleanAttempt else { return nil }
        let delta = eve.qber - clean.qber
        let impact = delta > 0 ? "attack impact visible" : "no clear attack effect"
        return "Eve \(String(format: "%.1f", eve.qber))% vs Clean \(String(format: "%.1f", clean.qber))% (\(impact), Δ \(String(format: "%.1f", delta))%)"
    }
    
    var missionGradeLetter: String {
        guard let eve = eveAttempt, let clean = cleanAttempt else { return "N/A" }
        // Defense rubric aligned with app semantics:
        // - Clean run should stay under 11% QBER
        // - Eve run should show deterioration above/beyond clean
        let delta = eve.qber - clean.qber
        if clean.qber < 8 && eve.qber >= 11 && delta >= 4 { return "A" }
        if clean.qber < 11 && delta >= 2 { return "B" }
        return "C"
    }
    
    var missionBadges: [String] {
        guard let eve = eveAttempt, let clean = cleanAttempt else { return [] }
        var badges: [String] = []
        if transmissionDuration > 0 && transmissionDuration <= 90 { badges.append("Fast Detector") }
        if clean.qber < 8 { badges.append("Low False Positive") }
        if eve.qber >= 11 && clean.qber < 11 { badges.append("Protocol Discipline") }
        if (eve.qber - clean.qber) >= 4 { badges.append("Threat Contrast Clarity") }
        return badges
    }
    
    var operationalRecommendation: String {
        guard let eve = eveAttempt, let clean = cleanAttempt else {
            return "Complete both attempts to generate recommendation."
        }
        if eve.qber >= 11 && clean.qber < 11 {
            return "Recommended: reject keys under detected interception, re-establish clean link, then proceed with secure messaging."
        }
        if clean.qber >= 11 {
            return "Recommended: tune channel conditions (alignment/noise) before operational use."
        }
        return "Recommended: continue monitoring. Current runs are within acceptable envelope."
    }
    
    var sopRecommendation: String {
        if engine.qber >= 11 {
            return "SOP: Reject current key material, mark channel as suspect, rerun with tighter alignment and reduced noise profile before any secure message exchange."
        }
        if engine.qber >= 7 {
            return "SOP: Proceed with caution. Re-run quick verification sample and monitor QBER trend before full mission traffic."
        }
        return "SOP: Approve key for mission traffic. Continue passive monitoring and retain current channel configuration."
    }
    
    var qberAttributionItems: [QBERAttributionItem] {
        let environment = min(100, engine.atmosphericNoise * 100 + engine.atmosphericPenalty * 45)
        let alignment = min(100, engine.alignmentPenalty * 100)
        let attack = min(100,
            (engine.eveEnabled ? 35.0 : 0) +
            (engine.noiseInjectionEnabled ? 30.0 : 0) +
            (engine.detectorBlindingEnabled ? 35.0 : 0)
        )
        let baseline = max(0, engine.qber - (environment * 0.35 + alignment * 0.25 + attack * 0.30) / 10)
        
        return [
            QBERAttributionItem(title: "Environment", score: environment, detail: "Clouds, turbulence, and ambient channel noise."),
            QBERAttributionItem(title: "Alignment", score: alignment, detail: "Orbit, beam, mirror, and stabilization quality."),
            QBERAttributionItem(title: "Attack Surface", score: attack, detail: "Eve/interference/jamming style disturbances."),
            QBERAttributionItem(title: "Protocol Residual", score: baseline * 10, detail: "Residual protocol-level variance after controls.")
        ]
    }
    
    func exportAttemptsComparisonFile() -> URL? {
        struct LocationSnapshot: Encodable {
            let alice: String
            let bob: String
        }
        
        struct MessageExportRecord: Encodable {
            let message: String
            let timestamp: Date
            let locations: LocationSnapshot
            let status: String
        }
        
        let selectedLocations = LocationSnapshot(
            alice: aliceStationName,
            bob: bobStationName
        )
        
        let attempts = [eveAttempt, cleanAttempt].compactMap { $0 }
        let records: [MessageExportRecord]
        
        if attempts.isEmpty {
            let fallbackMessage = plainMessage.isEmpty ? "N/A" : plainMessage
            records = [
                MessageExportRecord(
                    message: fallbackMessage,
                    timestamp: Date(),
                    locations: selectedLocations,
                    status: engine.qber < 11 ? "success" : "failed"
                )
            ]
        } else {
            records = attempts.map { attempt in
                let hasMessage = !attempt.message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                let isSuccess = hasMessage && attempt.qber < 11
                return MessageExportRecord(
                    message: attempt.message,
                    timestamp: attempt.timestamp,
                    locations: selectedLocations,
                    status: isSuccess ? "success" : "failed"
                )
            }
        }
        
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(records) else { return nil }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("quantumlink-message-export.json")
        try? data.write(to: url, options: .atomic)
        return url
    }
    
    func runInstructorDemo() {
        guard !isDemoRunning else { return }
        isDemoRunning = true
        demoStatusText = "Initializing instructor demo..."
        demoProgress = 0
        eveAttempt = nil
        cleanAttempt = nil
        decisionTimeline = []
        replayNarration = []
        replayIndex = 0
        
        Task {
            await runDemoAttempt(kind: .eveAttack, label: "Eve attack (Attempt 1)", progressStart: 0.05, progressEnd: 0.45)
            await runDemoAttempt(kind: .clean, label: "Clean recovery (Attempt 2)", progressStart: 0.5, progressEnd: 0.9)
            await MainActor.run {
                demoProgress = 1.0
                isDemoRunning = false
                demoStatusText = "Demo completed: comparison generated."
                logDecision("Instructor demo completed", rationale: "Scripted showcase produced clean+eve comparison.")
                navigate(to: .results)
            }
        }
    }
    
    private func runDemoAttempt(kind: AttemptKind, label: String, progressStart: Double, progressEnd: Double) async {
        await MainActor.run {
            demoStatusText = "Running \(label)..."
            logDecision("Demo step", rationale: "\(label) transmission started.")
            engine.reset()
            engine.eveEnabled = (kind == .eveAttack)
            transmissionStartTime = Date()
            engine.startTransmission()
            demoProgress = progressStart
        }
        
        var completed = false
        for tick in 0..<140 {
            try? await Task.sleep(nanoseconds: 300_000_000)
            let p = progressStart + (progressEnd - progressStart) * (Double(tick) / 140.0)
            await MainActor.run {
                demoProgress = p
            }
            if engine.transmissionPhase == .complete {
                completed = true
                break
            }
        }
        
        await MainActor.run {
            if !completed {
                logDecision("Demo timeout", rationale: "\(label) exceeded expected duration; fallback result captured.")
            }
            recordAttempt(
                kind: kind,
                qber: engine.qber,
                keyBits: engine.siftedKey.count,
                encryptedBits: 64,
                message: kind == .eveAttack ? "DEMO-EVE" : "DEMO-CLEAN"
            )
            completeSimulation()
        }
    }
    
    private func buildReplayNarration() {
        var steps: [ReplayNarrationStep] = []
        if let eve = eveAttempt {
            steps.append(
                ReplayNarrationStep(
                    title: "Step 1 - Attack Scenario",
                    caption: "In Eavesdropper mode, interception raised QBER to \(String(format: "%.1f", eve.qber))%, stressing key trust."
                )
            )
        }
        if let clean = cleanAttempt {
            steps.append(
                ReplayNarrationStep(
                    title: "Step 2 - Clean Recovery",
                    caption: "After Eve was disabled and channel reset, clean run settled to QBER \(String(format: "%.1f", clean.qber))% with \(clean.keyBits) key bits."
                )
            )
        }
        if let delta = qberDeltaText {
            steps.append(
                ReplayNarrationStep(
                    title: "Step 3 - Operational Decision",
                    caption: "\(delta). \(operationalRecommendation)"
                )
            )
        }
        replayNarration = steps
        replayIndex = 0
    }
    
    func advanceReplayNarration() {
        guard !replayNarration.isEmpty else { return }
        replayIndex = min(replayIndex + 1, replayNarration.count - 1)
    }
    
    func playReplayNarration() {
        guard !replayNarration.isEmpty, !isReplayPlaying else { return }
        isReplayPlaying = true
        replayIndex = 0
        Task {
            for step in 0..<replayNarration.count {
                await MainActor.run {
                    replayIndex = step
                }
                try? await Task.sleep(nanoseconds: 1_800_000_000)
            }
            await MainActor.run {
                isReplayPlaying = false
            }
        }
    }
}

enum AttemptKind: String, Codable {
    case eveAttack
    case clean
}

struct AttemptSnapshot: Codable {
    let kind: AttemptKind
    let timestamp: Date
    let qber: Double
    let keyBits: Int
    let encryptedBits: Int
    let message: String
}

struct DecisionLogEntry: Codable, Identifiable {
    let id: UUID
    let timestamp: Date
    let action: String
    let rationale: String
    let missionStep: String

    init(id: UUID = UUID(), timestamp: Date, action: String, rationale: String, missionStep: String) {
        self.id = id
        self.timestamp = timestamp
        self.action = action
        self.rationale = rationale
        self.missionStep = missionStep
    }

    enum CodingKeys: String, CodingKey {
        case timestamp, action, rationale, missionStep
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = UUID()
        timestamp = try c.decode(Date.self, forKey: .timestamp)
        action = try c.decode(String.self, forKey: .action)
        rationale = try c.decode(String.self, forKey: .rationale)
        missionStep = try c.decode(String.self, forKey: .missionStep)
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(timestamp, forKey: .timestamp)
        try c.encode(action, forKey: .action)
        try c.encode(rationale, forKey: .rationale)
        try c.encode(missionStep, forKey: .missionStep)
    }
}

struct ReplayNarrationStep: Codable, Identifiable {
    let id: UUID
    let title: String
    let caption: String

    init(id: UUID = UUID(), title: String, caption: String) {
        self.id = id
        self.title = title
        self.caption = caption
    }

    enum CodingKeys: String, CodingKey {
        case title, caption
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = UUID()
        title = try c.decode(String.self, forKey: .title)
        caption = try c.decode(String.self, forKey: .caption)
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(title, forKey: .title)
        try c.encode(caption, forKey: .caption)
    }
}

enum ScenarioPreset: String, CaseIterable, Codable {
    case clear = "Clear"
    case storm = "Storm"
    case hostile = "Hostile"
    case jammed = "Jammed"
    
    var description: String {
        switch self {
        case .clear:
            return "Low-noise line-of-sight conditions for baseline mission confidence."
        case .storm:
            return "Weather-induced turbulence and cloud attenuation stress the optical path."
        case .hostile:
            return "Likely interception environment with active disturbance attempts."
        case .jammed:
            return "High interference and detector pressure scenario requiring strict SOP."
        }
    }
}

struct QBERAttributionItem: Identifiable {
    let id = UUID()
    let title: String
    let score: Double
    let detail: String
}

// MARK: - Mission Challenge
enum MissionChallenge: String, CaseIterable {
    case secureKey60s = "Establish secure key in 60 seconds"
    case detectHacker = "Detect the hacker"
    case lowQber = "Maintain QBER below 5%"
    
    var description: String { rawValue }
}

enum MissionStoryStep: Int, CaseIterable {
    case launchSetup = 0
    case satellitePass = 1
    case photonTransmission = 2
    case basisReconciliation = 3
    case keySecurityCheck = 4
    case eavesdropperDetection = 5
    case secureMessaging = 6
    case learningAnalytics = 7
    case completed = 8
    
    var title: String {
        switch self {
        case .launchSetup: return "Launch and Station Setup"
        case .satellitePass: return "Satellite Pass Window"
        case .photonTransmission: return "Photon Transmission"
        case .basisReconciliation: return "Basis Reconciliation"
        case .keySecurityCheck: return "Key Security Check"
        case .eavesdropperDetection: return "Eavesdropper Detection"
        case .secureMessaging: return "Secure Messaging"
        case .learningAnalytics: return "Learning and Analytics"
        case .completed: return "Mission Story Complete"
        }
    }
}

enum WalkthroughStep {
    case welcome
    case selectStations
    case startTransmission
    case watchPhotons
    case reviewKey
    case testEavesdropper
    case sendMessage
    case complete
    
    /// Coach-mark position for “learning journey” style progress (full experience).
    static let coachStepCount = 8
    
    var coachStepIndex: Int {
        switch self {
        case .welcome: return 1
        case .selectStations: return 2
        case .startTransmission: return 3
        case .watchPhotons: return 4
        case .reviewKey: return 5
        case .testEavesdropper: return 6
        case .sendMessage: return 7
        case .complete: return 8
        }
    }
    
    var title: String {
        switch self {
        case .welcome: return "Welcome to the Quantum Mission Lab"
        case .selectStations: return "Step 1: Select Ground Stations"
        case .startTransmission: return "Step 2: Start Photon Transmission"
        case .watchPhotons: return "Step 3: Watch Photons via Satellite"
        case .reviewKey: return "Step 4: Understand Key Generation"
        case .testEavesdropper: return "Step 5: Detect an Eavesdropper"
        case .sendMessage: return "Step 6: Encrypt a Message"
        case .complete: return "Mission Tutorial Complete"
        }
    }
    
    var message: String {
        switch self {
        case .welcome:
            return "Your task: create a secure quantum key between two ground stations."
        case .selectStations:
            return "Tap \"Select Stations & Start\" to choose Alice and Bob."
        case .startTransmission:
            return "Proceed to start transmission when satellite pass opens."
        case .watchPhotons:
            return "Observe the photon stream and live QBER behavior."
        case .reviewKey:
            return "Open Key Generation and verify whether the sifted key is secure (QBER must stay below 11%)."
        case .testEavesdropper:
            return "Run Eavesdropper Simulation to see how interception increases errors and forces key discard."
        case .sendMessage:
            return "Use Secure Message to encrypt text with the shared key. If key is compromised, generate a new run."
        case .complete:
            return "You are ready. Try secure message mode next."
        }
    }
}

enum Achievement: String, Hashable, CaseIterable {
    case firstSecureKey = "First Secure Key"
    case firstMessageSent = "First Message Sent"
    case detectedEavesdropper = "Detected an Eavesdropper"
    case lowQber = "Maintained QBER < 3%"
}
