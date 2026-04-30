import Foundation

struct UserInteractionRecord: Codable, Identifiable {
    let id: UUID
    let userID: String
    let timestamp: Date
    let screen: String
    let event: String
    let timeSpentSeconds: Double?
}

struct SimulationRunRecord: Codable, Identifiable {
    let id: UUID
    let timestamp: Date
    let photonsSent: Int
    let photonsReceived: Int
    let keyLength: Int
    let qber: Double
    let transmissionSeconds: Double
    let noiseLevel: Double
    let attackDetected: Bool
}

struct MessageSimulationRecord: Codable, Identifiable {
    let id: UUID
    let timestamp: Date
    let messageBits: Int
    let keyBits: Int
    let encryptionTimeMs: Int
    let attackDetected: Bool
}

struct TelemetryDataset: Codable {
    var userID: String
    var interactions: [UserInteractionRecord]
    var simulations: [SimulationRunRecord]
    var messages: [MessageSimulationRecord]
}

struct NoiseQBERPoint: Codable {
    let noiseLevel: Double
    let avgQber: Double
    let runs: Int
}

struct FeatureUsagePoint: Codable {
    let feature: String
    let count: Int
}

@Observable
final class TelemetryStore {
    private(set) var userID: String
    private(set) var interactions: [UserInteractionRecord] = []
    private(set) var simulations: [SimulationRunRecord] = []
    private(set) var messages: [MessageSimulationRecord] = []

    private var activeScreenStarts: [String: Date] = [:]
    private let fileName = "quantumlink-telemetry.json"

    init() {
        let defaults = UserDefaults.standard
        let savedID = defaults.string(forKey: "quantumlink.anon.userid")
        if let savedID {
            userID = savedID
        } else {
            userID = "anon-\(UUID().uuidString.prefix(8))"
            defaults.set(userID, forKey: "quantumlink.anon.userid")
        }
        load()
    }

    func enterScreen(_ screen: String) {
        activeScreenStarts[screen] = Date()
        addInteraction(screen: screen, event: "screen_visited", timeSpentSeconds: nil)
    }

    func leaveScreen(_ screen: String) {
        let spent = activeScreenStarts.removeValue(forKey: screen).map { Date().timeIntervalSince($0) }
        addInteraction(screen: screen, event: "screen_left", timeSpentSeconds: spent)
    }

    func logButtonClick(screen: String, button: String) {
        addInteraction(screen: screen, event: "button_clicked:\(button)", timeSpentSeconds: nil)
    }

    func logTutorial(completed: Bool) {
        addInteraction(
            screen: "Walkthrough",
            event: completed ? "tutorial_completed" : "tutorial_skipped",
            timeSpentSeconds: nil
        )
    }

    func logSimulationRun(engine: QKDEngine, transmissionSeconds: Double) {
        let run = SimulationRunRecord(
            id: UUID(),
            timestamp: Date(),
            photonsSent: engine.photonSent,
            photonsReceived: engine.photonReceived,
            keyLength: engine.siftedKey.count,
            qber: engine.qber,
            transmissionSeconds: transmissionSeconds,
            noiseLevel: engine.atmosphericNoise,
            attackDetected: engine.qber > 11 || engine.eveEnabled
        )
        simulations.insert(run, at: 0)
        persist()
    }

    func logMessageSimulation(messageBits: Int, keyBits: Int, encryptionTimeMs: Int, attackDetected: Bool) {
        let record = MessageSimulationRecord(
            id: UUID(),
            timestamp: Date(),
            messageBits: messageBits,
            keyBits: keyBits,
            encryptionTimeMs: encryptionTimeMs,
            attackDetected: attackDetected
        )
        messages.insert(record, at: 0)
        persist()
    }

    var averageQBER: Double {
        guard !simulations.isEmpty else { return 0 }
        return simulations.map(\.qber).reduce(0, +) / Double(simulations.count)
    }

    var averageKeyLength: Double {
        guard !simulations.isEmpty else { return 0 }
        return simulations.map { Double($0.keyLength) }.reduce(0, +) / Double(simulations.count)
    }

    var attackDetectionRate: Double {
        guard !simulations.isEmpty else { return 0 }
        let detected = simulations.filter(\.attackDetected).count
        return Double(detected) / Double(simulations.count) * 100
    }

    var tutorialCompletedCount: Int {
        interactions.filter { $0.event == "tutorial_completed" }.count
    }

    var tutorialSkippedCount: Int {
        interactions.filter { $0.event == "tutorial_skipped" }.count
    }

    var mostUsedFeatures: [(String, Int)] {
        let clicks = interactions
            .filter { $0.event.hasPrefix("button_clicked:") }
            .reduce(into: [String: Int]()) { acc, item in
                let key = item.event.replacingOccurrences(of: "button_clicked:", with: "")
                acc[key, default: 0] += 1
            }
        return clicks.sorted { $0.value > $1.value }
    }

    func exportJSON() -> URL? {
        let dataset = TelemetryDataset(
            userID: userID,
            interactions: interactions,
            simulations: simulations,
            messages: messages
        )
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(dataset) else { return nil }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("quantumlink-dataset.json")
        try? data.write(to: url, options: .atomic)
        return url
    }

    func exportCSV() -> URL? {
        var lines: [String] = [
            "type,timestamp,field1,field2,field3,field4,field5"
        ]
        let iso = ISO8601DateFormatter()
        for s in simulations {
            lines.append("simulation,\(iso.string(from: s.timestamp)),\(s.photonsSent),\(s.photonsReceived),\(String(format: "%.2f", s.qber)),\(s.keyLength),\(String(format: "%.2f", s.transmissionSeconds))")
        }
        for m in messages {
            lines.append("message,\(iso.string(from: m.timestamp)),\(m.messageBits),\(m.keyBits),\(m.encryptionTimeMs),\(m.attackDetected),")
        }
        for i in interactions {
            let spent = i.timeSpentSeconds.map { String(format: "%.2f", $0) } ?? ""
            lines.append("interaction,\(iso.string(from: i.timestamp)),\(i.screen),\(i.event),\(spent),,")
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("quantumlink-dataset.csv")
        try? lines.joined(separator: "\n").write(to: url, atomically: true, encoding: .utf8)
        return url
    }

    func exportResearchReportJSON() -> URL? {
        struct Report: Encodable {
            let userID: String
            let generatedAt: Date
            let totalSimulations: Int
            let totalMessages: Int
            let averageQber: Double
            let averageKeyLength: Double
            let attackDetectionRate: Double
            let tutorialCompleted: Int
            let tutorialSkipped: Int
            let mostUsedFeatures: [FeatureUsagePoint]
            let noiseVsQber: [NoiseQBERPoint]
        }

        let report = Report(
            userID: userID,
            generatedAt: Date(),
            totalSimulations: simulations.count,
            totalMessages: messages.count,
            averageQber: averageQBER,
            averageKeyLength: averageKeyLength,
            attackDetectionRate: attackDetectionRate,
            tutorialCompleted: tutorialCompletedCount,
            tutorialSkipped: tutorialSkippedCount,
            mostUsedFeatures: mostUsedFeatures.map { FeatureUsagePoint(feature: $0.0, count: $0.1) },
            noiseVsQber: noiseVsQberBins()
        )

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(report) else { return nil }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("quantumlink-research-report.json")
        try? data.write(to: url, options: .atomic)
        return url
    }

    func exportResearchReportMarkdown() -> URL? {
        let lines: [String] = [
            "# QuantumLink Research Report",
            "",
            "- Generated: \(ISO8601DateFormatter().string(from: Date()))",
            "- Anonymous User ID: \(userID)",
            "",
            "## Executive Summary",
            "- Total Simulations: \(simulations.count)",
            "- Total Message Simulations: \(messages.count)",
            "- Average QBER: \(String(format: "%.2f", averageQBER))%",
            "- Average Key Length: \(String(format: "%.0f", averageKeyLength)) bits",
            "- Attack Detection Rate: \(String(format: "%.1f", attackDetectionRate))%",
            "",
            "## Learning Analytics",
            "- Tutorial Completed: \(tutorialCompletedCount)",
            "- Tutorial Skipped: \(tutorialSkippedCount)",
            "",
            "## Most Used Features",
        ] + mostUsedFeatures.prefix(8).map { "- \($0.0): \($0.1)" } + [
            "",
            "## Noise vs QBER (Charts-ready)",
            "noise_level,avg_qber,runs"
        ] + noiseVsQberBins().map {
            "\(String(format: "%.2f", $0.noiseLevel)),\(String(format: "%.2f", $0.avgQber)),\($0.runs)"
        }

        let url = FileManager.default.temporaryDirectory.appendingPathComponent("quantumlink-research-report.md")
        try? lines.joined(separator: "\n").write(to: url, atomically: true, encoding: .utf8)
        return url
    }

    func noiseVsQberBins() -> [NoiseQBERPoint] {
        let grouped = Dictionary(grouping: simulations) { sim in
            (sim.noiseLevel * 100).rounded(.toNearestOrAwayFromZero) / 100
        }
        return grouped.map { key, runs in
            NoiseQBERPoint(
                noiseLevel: key,
                avgQber: runs.map(\.qber).reduce(0, +) / Double(runs.count),
                runs: runs.count
            )
        }.sorted { $0.noiseLevel < $1.noiseLevel }
    }

    private func addInteraction(screen: String, event: String, timeSpentSeconds: Double?) {
        let item = UserInteractionRecord(
            id: UUID(),
            userID: userID,
            timestamp: Date(),
            screen: screen,
            event: event,
            timeSpentSeconds: timeSpentSeconds
        )
        interactions.insert(item, at: 0)
        if interactions.count > 500 { interactions.removeLast() }
        persist()
    }

    private func persist() {
        let dataset = TelemetryDataset(
            userID: userID,
            interactions: interactions,
            simulations: simulations,
            messages: messages
        )
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(dataset) else { return }
        if let url = persistenceURL() {
            try? data.write(to: url, options: .atomic)
        }
    }

    private func load() {
        guard let url = persistenceURL(),
              let data = try? Data(contentsOf: url) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let dataset = try? decoder.decode(TelemetryDataset.self, from: data) else { return }
        interactions = dataset.interactions
        simulations = dataset.simulations
        messages = dataset.messages
    }

    private func persistenceURL() -> URL? {
        guard let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            return nil
        }
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        return base.appendingPathComponent(fileName)
    }
}
