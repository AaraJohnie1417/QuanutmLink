import SwiftUI

struct ResearchReportView: View {
    @Bindable var appState: AppState
    @State private var reportJSONURL: URL?
    @State private var reportMDURL: URL?
    @State private var datasetCSVURL: URL?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Research Export Report")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)

                summaryCard
                userBehaviorCard
                simulationCard
                messageCard
                attackCard
                noiseVsQberCard

                VStack(alignment: .leading, spacing: 10) {
                    Text("Export")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                    exportButton("Export Report (JSON)") {
                        reportJSONURL = appState.telemetry.exportResearchReportJSON()
                        appState.telemetry.logButtonClick(screen: "ResearchReport", button: "ExportReportJSON")
                    }
                    exportButton("Export Report (Markdown)") {
                        reportMDURL = appState.telemetry.exportResearchReportMarkdown()
                        appState.telemetry.logButtonClick(screen: "ResearchReport", button: "ExportReportMD")
                    }
                    exportButton("Export Charts Data (CSV)") {
                        datasetCSVURL = appState.telemetry.exportCSV()
                        appState.telemetry.logButtonClick(screen: "ResearchReport", button: "ExportChartsCSV")
                    }

                    if let reportJSONURL {
                        ShareLink("Share Report JSON", item: reportJSONURL).foregroundStyle(QuantumTheme.accent)
                    }
                    if let reportMDURL {
                        ShareLink("Share Report Markdown", item: reportMDURL).foregroundStyle(QuantumTheme.accent)
                    }
                    if let datasetCSVURL {
                        ShareLink("Share Dataset CSV", item: datasetCSVURL).foregroundStyle(QuantumTheme.accent)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(20)
        }
        .background(
            LinearGradient(
                colors: QuantumTheme.spaceGradientColors,
                startPoint: .top, endPoint: .bottom
            ).ignoresSafeArea()
        )
        .navigationTitle("Research Report")
        .onAppear { appState.telemetry.enterScreen("ResearchReport") }
        .onDisappear { appState.telemetry.leaveScreen("ResearchReport") }
    }

    private var summaryCard: some View {
        card("Executive Summary") {
            bullet("Anonymous User ID", appState.telemetry.userID)
            bullet("Total Simulations", "\(appState.telemetry.simulations.count)")
            bullet("Average QBER", String(format: "%.2f%%", appState.telemetry.averageQBER))
            bullet("Average Key Length", String(format: "%.0f bits", appState.telemetry.averageKeyLength))
            bullet("Attack Detection Rate", String(format: "%.1f%%", appState.telemetry.attackDetectionRate))
        }
    }

    private var userBehaviorCard: some View {
        card("User Behavior Analysis") {
            bullet("Tutorial Completed", "\(appState.telemetry.tutorialCompletedCount)")
            bullet("Tutorial Skipped", "\(appState.telemetry.tutorialSkippedCount)")
            if appState.telemetry.mostUsedFeatures.isEmpty {
                Text("No feature usage yet.").font(.caption).foregroundStyle(.white.opacity(0.7))
            } else {
                ForEach(Array(appState.telemetry.mostUsedFeatures.prefix(5).enumerated()), id: \.offset) { _, item in
                    Text("• \(item.0): \(item.1)")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.85))
                }
            }
        }
    }

    private var simulationCard: some View {
        card("Simulation Performance") {
            let runs = appState.telemetry.simulations
            let avgPhotonLoss = runs.isEmpty ? 0 : runs.map { Double(max(0, $0.photonsSent - $0.photonsReceived)) }.reduce(0, +) / Double(runs.count)
            let success = runs.isEmpty ? 0 : Double(runs.filter { $0.qber < 11 }.count) / Double(runs.count) * 100
            bullet("Average Photon Loss", String(format: "%.1f", avgPhotonLoss))
            bullet("Key Success Rate", String(format: "%.1f%%", success))
            bullet("Average Duration", String(format: "%.1fs", runs.isEmpty ? 0 : runs.map(\.transmissionSeconds).reduce(0, +) / Double(runs.count)))
        }
    }

    private var messageCard: some View {
        card("Message Simulation") {
            let msg = appState.telemetry.messages
            let avgBits = msg.isEmpty ? 0 : Double(msg.map(\.messageBits).reduce(0, +)) / Double(msg.count)
            let avgEncMs = msg.isEmpty ? 0 : Double(msg.map(\.encryptionTimeMs).reduce(0, +)) / Double(msg.count)
            bullet("Message Runs", "\(msg.count)")
            bullet("Average Message Bits", String(format: "%.0f", avgBits))
            bullet("Average Encryption Time", String(format: "%.0f ms", avgEncMs))
        }
    }

    private var attackCard: some View {
        card("Attack Detection Analysis") {
            let runs = appState.telemetry.simulations
            let attacks = runs.filter(\.attackDetected).count
            let benign = max(0, runs.count - attacks)
            bullet("Detected Attacks", "\(attacks)")
            bullet("Benign Runs", "\(benign)")
            bullet("Detection Rate", String(format: "%.1f%%", appState.telemetry.attackDetectionRate))
        }
    }

    private var noiseVsQberCard: some View {
        card("Noise Level vs QBER (Charts-ready table)") {
            let rows = appState.telemetry.noiseVsQberBins()
            if rows.isEmpty {
                Text("Run simulations with different noise settings to populate this table.")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.75))
            } else {
                Text("noise_level,avg_qber,runs")
                    .font(.system(.caption2, design: .monospaced))
                    .foregroundStyle(QuantumTheme.accent)
                ForEach(Array(rows.prefix(10).enumerated()), id: \.offset) { _, row in
                    Text("\(String(format: "%.2f", row.noiseLevel)),\(String(format: "%.2f", row.avgQber)),\(row.runs)")
                        .font(.system(.caption2, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.85))
                }
            }
        }
    }

    private func card<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(.white)
            content()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func bullet(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).font(.caption).foregroundStyle(.white.opacity(0.75))
            Spacer()
            Text(value).font(.caption.weight(.semibold)).foregroundStyle(.white)
        }
    }

    private func exportButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .frame(maxWidth: .infinity)
                .padding()
                .background(.white.opacity(0.12))
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }
}
