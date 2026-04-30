import SwiftUI

struct OrbitalLabView: View {
    @Bindable var appState: AppState
    @State private var earthYaw: Double = 0
    @State private var beamPulse = false
    @State private var selectedStation = "Beijing"
    @State private var dragOffset: CGSize = .zero

    private let stations = ["Beijing", "Vienna", "Singapore", "USA", "India"]

    var body: some View {
        VStack(spacing: 18) {
            Text("Earth-Satellite Live Orbital Visualization")
                .font(.title3.bold())
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)

            Picker("Ground Station", selection: $selectedStation) {
                ForEach(stations, id: \.self) { s in
                    Text(s).tag(s)
                }
            }
            .pickerStyle(.segmented)
            
            Picker("Communication Mode", selection: Binding(
                get: { appState.engine.communicationMode },
                set: { appState.engine.communicationMode = $0 }
            )) {
                ForEach(CommunicationMode.allCases, id: \.self) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)

            ZStack {
                // Earth
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [QuantumTheme.accentDeep.opacity(0.92), QuantumTheme.accent.opacity(0.5), Color(red: 0.12, green: 0.08, blue: 0.28)],
                            center: .center,
                            startRadius: 10,
                            endRadius: 130
                        )
                    )
                    .overlay(
                        Image(systemName: "globe.asia.australia.fill")
                            .font(.system(size: 120))
                            .foregroundStyle(.white.opacity(0.35))
                    )
                    .frame(width: 220, height: 220)
                    .rotation3DEffect(.degrees(earthYaw + Double(dragOffset.width / 2)), axis: (x: 0, y: 1, z: 0))
                    .gesture(
                        DragGesture()
                            .onChanged { dragOffset = $0.translation }
                            .onEnded { value in
                                earthYaw += Double(value.translation.width / 2)
                                dragOffset = .zero
                            }
                    )

                // Satellite
                Image(systemName: "satellite.antenna")
                    .font(.system(size: 34))
                    .foregroundStyle(QuantumTheme.accent)
                    .offset(x: 95, y: -110)

                // Photon beam
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [QuantumTheme.accent.opacity(0.05), QuantumTheme.accent.opacity(beamPulse ? 0.8 : 0.25)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: appState.engine.communicationMode == .xray ? 2 : 6, height: 135)
                    .offset(x: 95, y: -35)
                    .scaleEffect(y: beamPulse ? 1.0 : 0.88)

                // Photon particles
                ForEach(0..<7, id: \.self) { i in
                    Circle()
                        .fill(QuantumTheme.accent.opacity(0.9))
                        .frame(width: 4, height: 4)
                        .offset(x: 95, y: -95 + CGFloat(i * 18))
                        .opacity(beamPulse ? 0.95 : 0.2)
                }

                Text(selectedStation)
                    .font(.caption.bold())
                    .foregroundStyle(.green)
                    .offset(x: 95, y: 55)
            }
            .padding(.top, 6)

            Text("Satellite passes only allow limited communication windows.")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.8))
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Beam Precision: \(appState.engine.beamPrecisionText)")
                Text("Interception Risk: \(appState.engine.interceptionRiskText)")
                Text("Power Usage: \(appState.engine.powerUsageText)")
            }
            .font(.caption)
            .foregroundStyle(.white.opacity(0.9))
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            MentorBubble(
                title: "Dr. Photon",
                text: "Mode \(appState.engine.communicationMode.rawValue): tune precision, interception risk, and power usage like a mission engineer."
            )

            Spacer()
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: QuantumTheme.spaceGradientColors,
                startPoint: .top,
                endPoint: .bottom
            ).ignoresSafeArea()
        )
        .navigationTitle("Orbital Lab")
        .onAppear {
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                beamPulse = true
            }
            appState.telemetry.enterScreen("OrbitalLab")
        }
        .onDisappear {
            appState.telemetry.leaveScreen("OrbitalLab")
        }
    }
}
