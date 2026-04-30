//
//  SatellitePassView.swift
//  QuantumLink
//

import SwiftUI
import MapKit

struct SatellitePassView: View {
    @Bindable var appState: AppState
    @State private var prePassCountdown = 10
    @State private var connectionWindowRemaining = 240 // 4 minutes
    @State private var satellitePosition: CGFloat = 0.05
    @State private var beamPulse = false
    @State private var passPhase: PassPhase = .countdown
    @State private var mapPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 20, longitude: 0),
            span: MKCoordinateSpan(latitudeDelta: 120, longitudeDelta: 120)
        )
    )
    
    private enum PassPhase {
        case countdown
        case connected
        case lost
    }
    
    var body: some View {
        VStack(spacing: 32) {
            Text("Real-Time Satellite Pass")
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)
            
            VStack(spacing: 12) {
                Text("Interactive Earth View (Pan/Zoom)")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.8))
                Map(position: $mapPosition, interactionModes: [.pan, .zoom, .rotate, .pitch]) {
                    ForEach(mapStations) { station in
                        Annotation(station.name, coordinate: coordinate(for: station)) {
                            VStack(spacing: 2) {
                                Image(systemName: "mappin.circle.fill")
                                    .font(.title3)
                                    .foregroundStyle(pinColor(for: station))
                                Text(station.name)
                                    .font(.caption2)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(.black.opacity(0.5))
                                    .clipShape(Capsule())
                                    .foregroundStyle(.white)
                            }
                        }
                    }
                }
                .mapStyle(.imagery(elevation: .realistic))
                .mapControls {
                    MapCompass()
                    MapScaleView()
                }
                .frame(height: 250)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                
                GeometryReader { geo in
                    let w = geo.size.width
                    let h = geo.size.height
                    let radius = min(w, h) * 0.42
                    let progress = satellitePosition
                    let angle = Double.pi * (1 - progress)
                    let center = CGPoint(x: w / 2, y: h * 0.60)
                    let x = center.x + radius * cos(angle)
                    let y = center.y - radius * 0.75 * sin(angle)
                    
                    ZStack {
                        Path { p in
                            p.addArc(
                                center: center,
                                radius: radius,
                                startAngle: .degrees(180),
                                endAngle: .degrees(0),
                                clockwise: false
                            )
                        }
                        .stroke(.white.opacity(0.28), style: StrokeStyle(lineWidth: 2.5, dash: [5, 5]))
                        
                        Image(systemName: "satellite.antenna")
                            .font(.system(size: 32))
                            .foregroundStyle(QuantumTheme.accent)
                            .position(x: x, y: y)
                        
                        if passPhase == .connected {
                            Path { p in
                                p.move(to: CGPoint(x: x, y: y))
                                p.addLine(to: center)
                            }
                            .stroke(QuantumTheme.accent.opacity(beamPulse ? 0.95 : 0.4), lineWidth: 3)
                            .animation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true), value: beamPulse)
                        }
                    }
                }
                .frame(height: 120)
            }
            
            if passPhase == .connected {
                VStack(spacing: 16) {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                        Text("Quantum Channel Established")
                            .font(.headline)
                            .foregroundStyle(.green)
                    }
                    Text("Connection window remaining: \(formattedTime(connectionWindowRemaining))")
                        .font(.system(.body, design: .monospaced))
                        .foregroundStyle(.white)
                    
                    Button {
                        appState.telemetry.logButtonClick(screen: "SatellitePass", button: "InitiateTransmission")
                        appState.transmissionStartTime = Date()
                        appState.engine.startTransmission()
                        appState.appendMissionFeed("Photon transmission started.")
                        if appState.missionStoryModeEnabled {
                            appState.setMissionStep(.photonTransmission)
                        }
                        if appState.showWalkthrough && appState.walkthroughStep == .startTransmission {
                            appState.advanceWalkthrough()
                        }
                        appState.navigate(to: .photonTransmission)
                    } label: {
                        Text("Initiate QKD Transmission")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    colors: [.green, QuantumTheme.accent],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }
                .transition(.scale.combined(with: .opacity))
            } else if passPhase == .countdown {
                VStack(spacing: 12) {
                    Text("Satellite Pass Starts in: \(prePassCountdown)s")
                        .font(.title3.weight(.medium))
                        .foregroundStyle(.white)
                    Text("Connection window: 4 minutes")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.75))
                    
                    ProgressView(value: Double(10 - prePassCountdown) / 10)
                        .tint(QuantumTheme.accent)
                        .frame(width: 220)
                }
                .padding()
            } else {
                VStack(spacing: 12) {
                    HStack {
                        Image(systemName: "xmark.octagon.fill")
                            .foregroundStyle(.red)
                        Text("Connection Lost")
                            .font(.headline)
                            .foregroundStyle(.red)
                    }
                    Text("Satellite moved out of range. Wait for next pass.")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.75))
                }
                .padding()
            }
            
            Spacer()
        }
        .padding(24)
        .background(spaceGradient)
        .cyberpunkTheme(intensity: 1.0)
        .navigationTitle("Satellite Pass")
        .onAppear {
            appState.telemetry.enterScreen("SatellitePass")
            appState.appendMissionFeed("Waiting for satellite pass window.")
            configureInitialMapPosition()
            withAnimation(.linear(duration: 12).repeatForever(autoreverses: false)) {
                satellitePosition = 1.05
            }
            beamPulse = true
            runPassTimers()
        }
        .onDisappear {
            appState.telemetry.leaveScreen("SatellitePass")
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Explain This Step") {
                    appState.telemetry.logButtonClick(screen: "SatellitePass", button: "ExplainStep")
                    appState.notifyAssistant("Satellite-based QKD requires line-of-sight. You can only transmit while the pass window is open.")
                }
                .font(.caption)
                .foregroundStyle(QuantumTheme.accent)
            }
        }
        .onChange(of: appState.aliceStation?.name) { _, _ in
            configureInitialMapPosition()
        }
        .onChange(of: appState.bobStation?.name) { _, _ in
            configureInitialMapPosition()
        }
    }
    
    private var spaceGradient: some View {
        QuantumTheme.spaceGradient
            .ignoresSafeArea()
    }
    
    private func runPassTimers() {
        Task {
            // Pre-pass countdown
            while prePassCountdown > 0 {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                await MainActor.run {
                    prePassCountdown -= 1
                }
            }
            
            await MainActor.run {
                passPhase = .connected
                appState.appendMissionFeed("Quantum channel established.")
            }
            
            // Connection window
            while connectionWindowRemaining > 0 {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                await MainActor.run {
                    connectionWindowRemaining -= 1
                }
            }
            
            await MainActor.run {
                passPhase = .lost
                appState.appendMissionFeed("Connection lost: satellite out of range.")
            }
        }
    }
    
    private func formattedTime(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%d:%02d", m, s)
    }
    
    private var mapStations: [GroundStation] {
        var out = appState.stations
        if let alice = appState.aliceStation, !out.contains(where: { $0.name == alice.name }) {
            out.append(alice)
        }
        if let bob = appState.bobStation, !out.contains(where: { $0.name == bob.name }) {
            out.append(bob)
        }
        return out
    }
    
    private func coordinate(for station: GroundStation) -> CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: station.latitude, longitude: station.longitude)
    }
    
    private func pinColor(for station: GroundStation) -> Color {
        if station.name == appState.aliceStation?.name { return .green }
        if station.name == appState.bobStation?.name { return QuantumTheme.accent }
        return .orange
    }
    
    private func configureInitialMapPosition() {
        let targetCenter: CLLocationCoordinate2D
        if let a = appState.aliceStation, let b = appState.bobStation {
            targetCenter = CLLocationCoordinate2D(
                latitude: (a.latitude + b.latitude) / 2,
                longitude: (a.longitude + b.longitude) / 2
            )
        } else if let a = appState.aliceStation {
            targetCenter = CLLocationCoordinate2D(latitude: a.latitude, longitude: a.longitude)
        } else if let b = appState.bobStation {
            targetCenter = CLLocationCoordinate2D(latitude: b.latitude, longitude: b.longitude)
        } else {
            targetCenter = CLLocationCoordinate2D(latitude: 20, longitude: 0)
        }
        mapPosition = .region(
            MKCoordinateRegion(
                center: targetCenter,
                span: MKCoordinateSpan(latitudeDelta: 60, longitudeDelta: 60)
            )
        )
    }
}
