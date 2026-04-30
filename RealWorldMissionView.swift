import SwiftUI

struct RealWorldMissionView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
                Text("Real-World Mission Mode")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)
                Text("Micius-inspired task: establish a secure key between Beijing and Vienna.")
                    .foregroundStyle(.white.opacity(0.8))

                step("1", "Wait for satellite pass")
                step("2", "Align optical link")
                step("3", "Generate QKD key")
                step("4", "Send encrypted message")

                Button("Load Beijing ↔ Vienna Mission") {
                    appState.aliceStation = GroundStation(name: "Beijing", icon: "globe.asia.australia.fill", latitude: 39.9042, longitude: 116.4074)
                    appState.bobStation = GroundStation(name: "Vienna", icon: "globe.europe.africa.fill", latitude: 48.2082, longitude: 16.3738)
                    appState.navigationPath = [.stationSelection]
                    appState.appendMissionFeed("Real-world mission loaded: Beijing ↔ Vienna.")
                }
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .padding()
                .background(QuantumTheme.accent.opacity(0.35))
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))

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
            .navigationTitle("Micius Mission")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(QuantumTheme.accent)
                }
            }
    }

    private func step(_ n: String, _ text: String) -> some View {
        HStack(spacing: 10) {
            Text(n)
                .font(.caption.bold())
                .frame(width: 24, height: 24)
                .background(QuantumTheme.accent.opacity(0.25))
                .clipShape(Circle())
            Text(text)
                .foregroundStyle(.white.opacity(0.9))
            Spacer()
        }
        .padding(10)
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
