import SwiftUI

struct ContentView: View {
    @State private var appState = AppState()
    
    var body: some View {
        @Bindable var appState = appState
        Group {
            if !appState.hasLaunched {
                LaunchScreenView(appState: appState)
            } else {
                NavigationStack(path: $appState.navigationPath) {
                    MissionControlView(appState: appState)
                        .navigationDestination(for: AppScreen.self) { screen in
                            destinationView(for: screen)
                        }
                }
                .onChange(of: appState.navigationPath) { oldPath, newPath in
                    appState.applyNavigationIntroIfNeeded(oldPath: oldPath, newPath: newPath)
                }
            }
        }
        .preferredColorScheme(.dark)
        // Use overlay (not safeAreaInset) so showing the delta HUD after Encrypt does not
        // resize the navigation safe area in the same run loop — that re-layout has trapped
        // the debugger on some SwiftUI versions when `qberDeltaText` first becomes non-nil.
        .overlay(alignment: .top) {
            if appState.shouldShowLiveDeltaHud, let delta = appState.qberDeltaText {
                VStack {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Defense Impact (Live)")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(QuantumTheme.accent)
                            Text(delta)
                                .font(.caption2.monospaced())
                                .foregroundStyle(.white.opacity(0.9))
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(10)
                    .background(.black.opacity(0.55))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .padding(.horizontal, 12)
                .safeAreaPadding(.top, 6)
                .allowsHitTesting(false)
            }
        }
        .overlay(alignment: .topTrailing) {
            if appState.showAssistant, let msg = appState.assistantMessage {
                AIAssistantView(message: msg) {
                    appState.showAssistant = false
                }
                .padding(.top, 6)
                .padding(.trailing, 12)
                .zIndex(100)
            }
        }
        .overlay {
            if appState.showScreenIntroPopup {
                ZStack(alignment: .bottomTrailing) {
                    Color.black.opacity(0.22)
                        .ignoresSafeArea()
                        .onTapGesture { appState.dismissScreenIntro() }
                    ScreenIntroPopupView(
                        title: appState.screenIntroTitle,
                        bodyText: appState.screenIntroBody
                    ) {
                        appState.dismissScreenIntro()
                    }
                    .padding(.horizontal, 12)
                    .padding(.bottom, 10)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
                .zIndex(250)
            }
        }
        .animation(.spring(response: 0.32, dampingFraction: 0.86), value: appState.showScreenIntroPopup)
        .sheet(isPresented: $appState.showLearningSheet) {
            NavigationStack {
                LearningView()
            }
        }
    }
    
    @ViewBuilder
    private func destinationView(for screen: AppScreen) -> some View {
        switch screen {
        case .stationSelection:
            StationSelectionView(appState: appState)
        case .satellitePass:
            SatellitePassView(appState: appState)
        case .photonTransmission:
            PhotonTransmissionView(appState: appState)
        case .basisSelection:
            BasisSelectionView(appState: appState, engine: appState.engine)
        case .keyGeneration:
            KeyGenerationView(appState: appState, engine: appState.engine)
        case .eavesdropper:
            EavesdropperView(appState: appState)
        case .eveAttackProcess:
            EveAttackProcessView(appState: appState)
        case .analytics:
            NetworkAnalyticsView(appState: appState, engine: appState.engine)
        case .results:
            SimulationResultsView(appState: appState, engine: appState.engine)
        case .secureMessage:
            SecureMessageView(appState: appState)
        case .interceptionTest:
            InterceptionTestView(appState: appState)
        case .beforeAfter:
            BeforeAfterView(engine: appState.engine)
        case .timeline:
            TimelineView()
        case .causeEffect:
            CauseEffectView()
        case .photonJourney:
            PhotonJourneyView(photon: appState.engine.photons.first)
        case .messageTransformation:
            MessageTransformationView()
        case .errorVisualization:
            ErrorVisualizationView(engine: appState.engine)
        case .simulationReplay:
            SimulationReplayView(appState: appState)
        case .interactiveQuiz:
            InteractiveQuizView()
        case .satellitePerspective:
            SatellitePerspectiveView()
        case .whatIfExperiment:
            WhatIfExperimentView(engine: appState.engine)
        case .storyMode:
            StoryModeView(appState: appState)
        case .researchReport:
            ResearchReportView(appState: appState)
        case .orbitalLab:
            OrbitalLabView(appState: appState)
        case .entanglementLab:
            EntanglementLabView(appState: appState)
        case .settings:
            SettingsView(engine: appState.engine)
        case .satelliteControl:
            SatelliteControlView(engine: appState.engine)
        case .hackerMode:
            HackerModeView(appState: appState)
        case .atmosphericSimulator:
            AtmosphericSimulatorView(engine: appState.engine)
        case .missionChallenges:
            MissionChallengesView(appState: appState)
        case .globalQuantumMap:
            GlobalQuantumMapView()
        case .realWorldMission:
            RealWorldMissionView(appState: appState)
        case .learning:
            LearningView()
        case .missionControl:
            MissionControlView(appState: appState)
        }
    }
}

#Preview {
    ContentView()
}
