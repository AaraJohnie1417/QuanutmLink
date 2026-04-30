//
//  QKDEngine.swift
//  QuantumLink
//
//  Simulates BB84 Quantum Key Distribution protocol
//  Based on satellite-based QKD (e.g., China's Micius experiment)
//

import SwiftUI

enum QKDProtocol: String, CaseIterable {
    case bb84 = "BB84"
    case e91 = "E91"
    case decoy = "Decoy State"
}

enum CommunicationMode: String, CaseIterable {
    case radio = "Radio"
    case laser = "Laser"
    case quantumPhoton = "Quantum Photon"
    case xray = "X-Ray"
}

// MARK: - Basis (Measurement basis)
enum QKDBasis: String, CaseIterable {
    case rectilinear = "+"  // | and —
    case diagonal = "×"     // / and \
    
    var symbol: String { rawValue }
}

// MARK: - Polarization state
enum Polarization: String, CaseIterable {
    case vertical = "|"     // 0 in rectilinear
    case horizontal = "—"   // 1 in rectilinear
    case diagonal45 = "/"   // 0 in diagonal
    case diagonal135 = "\\" // 1 in diagonal
    
    var bitValue: Int {
        switch self {
        case .vertical, .diagonal45: return 0
        case .horizontal, .diagonal135: return 1
        }
    }
    
    static func random(for basis: QKDBasis) -> Polarization {
        switch basis {
        case .rectilinear: return Bool.random() ? .vertical : .horizontal
        case .diagonal: return Bool.random() ? .diagonal45 : .diagonal135
        }
    }
}

// MARK: - Photon in transit
struct PhotonPacket: Identifiable {
    let id = UUID()
    let polarization: Polarization
    let aliceBasis: QKDBasis
    var position: CGFloat
    let isIntercepted: Bool
    let isLost: Bool  // Lost due to misalignment/atmosphere
}

// MARK: - Key bit with basis info
struct KeyBit: Identifiable {
    let id = UUID()
    let aliceBasis: QKDBasis
    let bobBasis: QKDBasis
    let aliceBit: Int      // What Alice sent
    let rawBit: Int        // What Bob received
    let isMatch: Bool
    var finalBit: Int? { isMatch ? rawBit : nil }
    var isError: Bool { isMatch && aliceBit != rawBit }
}

// MARK: - Simulation State
@Observable
final class QKDEngine {
    // Stations
    var alicePosition: CGFloat = 0.1
    var bobPosition: CGFloat = 0.9
    var satellitePosition: CGFloat = 0.5
    
    // Transmission
    var photons: [PhotonPacket] = []
    var aliceBases: [QKDBasis] = []
    var bobBases: [QKDBasis] = []
    var keyBits: [KeyBit] = []
    
    // Key results
    var rawKey: String = ""
    var siftedKey: String = ""
    var isKeySecure: Bool = true
    var mentorAutoDestroyEnabled: Bool = false
    var mentorDestroyedKey: Bool = false
    var mentorStatusMessage: String = ""
    
    // QBER (Quantum Bit Error Rate) - secure if < ~11%
    var qber: Double = 0
    var errorCount: Int = 0
    var totalCompared: Int = 0
    
    // Eavesdropper
    var eveEnabled: Bool = false
    var noiseInjectionEnabled: Bool = false
    var detectorBlindingEnabled: Bool = false
    
    // State
    var isTransmitting: Bool = false
    var transmissionPhase: TransmissionPhase = .idle
    
    enum TransmissionPhase {
        case idle
        case satelliteOrbit
        case photonStream
        case basisReveal
        case keySifting
        case complete
    }
    
    // Simulation parameters (configurable)
    var selectedProtocol: QKDProtocol = .bb84
    var communicationMode: CommunicationMode = .quantumPhoton
    /// More photons → more sifted bits → QBER % is less “jumpy” near the 11% cutoff.
    var photonCount: Int = 48
    var orbitDuration: Double = 2.5
    var photonSpeed: Double = 0.8
    var atmosphericNoise: Double = 0.02  // 0-1, adds random errors
    
    // Satellite control (0-100, higher = better) — affects photon loss
    var orbitHeight: Double = 80
    var beamAlignment: Double = 85
    var mirrorAngle: Double = 90
    var laserStabilization: Double = 88
    
    // Atmospheric disturbance (0-1)
    var cloudCover: Double = 0.2
    var solarRadiation: Double = 0.15
    var atmosphericTurbulence: Double = 0.1
    
    // Live QBER during transmission
    var liveArrivedCount: Int = 0
    var liveQber: Double { liveQberValue }
    private var liveQberValue: Double = 0
    private var liveMatchCount: Int = 0
    private var liveErrorCount: Int = 0
    var liveQberHistory: [Double] = []
    var liveLossHistory: [Double] = []
    var liveKeyRateHistory: [Double] = []
    
    // Entanglement distribution counters
    var entangledPairsGenerated: Int = 0
    var matchingBasesCount: Int = 0
    var secureKeyBitsGenerated: Int = 0
    
    // Stats for analytics
    var photonSent: Int { keyBits.count }
    var photonReceived: Int { keyBits.filter { $0.isMatch }.count }
    
    /// Combined alignment score (0-100) — lower = more photon loss
    var alignmentPenalty: Double {
        let avg = (orbitHeight + beamAlignment + mirrorAngle + laserStabilization) / 4
        return max(0, 100 - avg) / 100  // 0 = perfect, 1 = worst
    }
    
    /// Combined atmospheric penalty
    var atmosphericPenalty: Double {
        (cloudCover + solarRadiation + atmosphericTurbulence) / 3
    }
    
    var protocolDescription: String {
        switch selectedProtocol {
        case .bb84: return "Basis reconciliation with random polarization states."
        case .e91: return "Entanglement-inspired correlation checks with stronger attack sensitivity."
        case .decoy: return "Decoy pulses mixed in to improve attack detection."
        }
    }
    
    var signalConfidence: Double {
        let base = 100 - qber - atmosphericNoise * 100
        return min(100, max(0, base))
    }
    
    var noiseDetectedPercent: Double {
        min(100, atmosphericNoise * 100 + atmosphericPenalty * 20)
    }
    
    var channelStabilityText: String {
        if signalConfidence > 90 { return "Good" }
        if signalConfidence > 75 { return "Moderate" }
        return "Unstable"
    }
    
    var beamPrecisionText: String {
        switch communicationMode {
        case .radio: return "Medium"
        case .laser: return "High"
        case .quantumPhoton: return "Very High"
        case .xray: return "Ultra High"
        }
    }
    
    var interceptionRiskText: String {
        switch communicationMode {
        case .radio: return "High"
        case .laser: return "Moderate"
        case .quantumPhoton: return "Very Low"
        case .xray: return "Very Low"
        }
    }
    
    var powerUsageText: String {
        switch communicationMode {
        case .radio: return "Low"
        case .laser: return "Medium"
        case .quantumPhoton: return "Medium"
        case .xray: return "High"
        }
    }
    
    var communicationSpeedFactor: Double {
        switch communicationMode {
        case .radio: return 0.9
        case .laser: return 1.1
        case .quantumPhoton: return 1.0
        case .xray: return 1.35
        }
    }
    
    // MARK: - Run Full Simulation
    
    func startTransmission() {
        guard !isTransmitting else { return }
        isTransmitting = true
        transmissionPhase = .idle
        
        // Reset
        photons = []
        aliceBases = []
        bobBases = []
        keyBits = []
        rawKey = ""
        siftedKey = ""
        qber = 0
        errorCount = 0
        totalCompared = 0
        isKeySecure = true
        mentorDestroyedKey = false
        mentorStatusMessage = ""
        liveArrivedCount = 0
        liveQberValue = 0
        liveMatchCount = 0
        liveErrorCount = 0
        liveQberHistory = []
        liveLossHistory = []
        liveKeyRateHistory = []
        entangledPairsGenerated = 0
        matchingBasesCount = 0
        secureKeyBitsGenerated = 0
        
        runSimulation()
    }
    
    private func runSimulation() {
        // Phase 1: Satellite orbits (animate along path)
        transmissionPhase = .satelliteOrbit
        satellitePosition = 0.15
        withAnimation(.easeInOut(duration: orbitDuration)) {
            satellitePosition = 0.85
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + orbitDuration) { [weak self] in
            guard let self else { return }
            self.generateAndSendPhotons()
        }
    }
    
    private func generateAndSendPhotons() {
        transmissionPhase = .photonStream
        
        for _ in 0..<photonCount {
            let aliceBasis: QKDBasis = Bool.random() ? .rectilinear : .diagonal
            let entangledBit = Int.random(in: 0...1)
            let polarization: Polarization
            if selectedProtocol == .e91 {
                // E91-inspired entanglement: correlated photon pairs distributed to Alice/Bob
                polarization = polarizationFor(bit: entangledBit, basis: aliceBasis)
                entangledPairsGenerated += 1
            } else {
                polarization = Polarization.random(for: aliceBasis)
            }
            
            // Eve intercepts and measures (disturbs) if enabled
            let interceptionChance: Double = selectedProtocol == .decoy ? 0.35 : 0.5
            let intercepted = eveEnabled && Double.random(in: 0...1) < interceptionChance
            
            // Photon loss from misalignment + atmosphere
            let protocolLossFactor: Double = selectedProtocol == .e91 ? 1.15 : 1.0
            let lossChance = (alignmentPenalty * 0.15 + atmosphericPenalty * 0.2) * protocolLossFactor
            let isLost = Double.random(in: 0...1) < lossChance
            
            let photon = PhotonPacket(
                polarization: polarization,
                aliceBasis: aliceBasis,
                position: alicePosition,
                isIntercepted: intercepted,
                isLost: isLost
            )
            
            aliceBases.append(aliceBasis)
            
            // Bob's random basis choice
            let bobBasis: QKDBasis = Bool.random() ? .rectilinear : .diagonal
            bobBases.append(bobBasis)
            
            // When bases match, Bob gets correct bit; when mismatch, 50% random
            var rawBit: Int
            if aliceBasis == bobBasis {
                if selectedProtocol == .e91 {
                    rawBit = entangledBit
                } else if intercepted {
                    rawBit = Bool.random() ? polarization.bitValue : (1 - polarization.bitValue)
                } else {
                    rawBit = polarization.bitValue
                }
                // Atmospheric noise + environmental factors
                let protocolNoiseBoost: Double = selectedProtocol == .e91 ? 0.04 : (selectedProtocol == .decoy ? -0.01 : 0)
                let commNoiseBoost: Double = communicationMode == .xray ? -0.01 : (communicationMode == .radio ? 0.02 : 0)
                let attackNoiseBoost: Double = noiseInjectionEnabled ? 0.12 : 0
                // Weighted channel noise; kept below ~8% typical so a clean run isn’t already at the 11% cliff.
                let envNoise = atmosphericNoise + atmosphericPenalty * 0.22 + alignmentPenalty * 0.14 + protocolNoiseBoost + commNoiseBoost + attackNoiseBoost
                if Double.random(in: 0...1) < min(envNoise, 0.5) {
                    rawBit = 1 - rawBit
                }
                if detectorBlindingEnabled && Double.random(in: 0...1) < 0.18 {
                    rawBit = Int.random(in: 0...1)
                }
            } else {
                rawBit = Int.random(in: 0...1)
            }
            
            let isMatch = aliceBasis == bobBasis
            if !isLost {
                keyBits.append(KeyBit(
                    aliceBasis: aliceBasis,
                    bobBasis: bobBasis,
                    aliceBit: polarization.bitValue,
                    rawBit: rawBit,
                    isMatch: isMatch
                ))
                photons.append(photon)  // Only animate non-lost photons
                if isMatch { matchingBasesCount += 1 }
            }
        }
        secureKeyBitsGenerated = keyBits.filter { $0.isMatch }.count
        
        // Animate photons
        animatePhotons()
    }
    
    private func animatePhotons() {
        let duration = 1.5 / (photonSpeed * communicationSpeedFactor)
        
        for (index, _) in photons.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.08) { [weak self] in
                guard let self else { return }
                self.animatePhoton(at: index, duration: duration)
            }
        }
        
        let totalPhotonTime = Double(photonCount) * 0.08 + duration
        DispatchQueue.main.asyncAfter(deadline: .now() + totalPhotonTime) { [weak self] in
            self?.processKey()
        }
    }
    
    private func animatePhoton(at index: Int, duration: Double) {
        guard index < photons.count else { return }
        
        withAnimation(.easeInOut(duration: duration)) {
            var p = photons[index]
            p.position = bobPosition
            photons[index] = p
        }
        
        // Update live QBER when photon arrives
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) { [weak self] in
            guard let self, index < self.keyBits.count else { return }
            let bit = self.keyBits[index]
            if bit.isMatch {
                self.liveMatchCount += 1
                if bit.aliceBit != bit.rawBit { self.liveErrorCount += 1 }
                self.liveQberValue = self.liveMatchCount > 0
                    ? Double(self.liveErrorCount) / Double(self.liveMatchCount) * 100
                    : 0
            }
            self.liveArrivedCount = index + 1
            self.liveQberHistory.append(self.liveQberValue)
            if self.liveQberHistory.count > 32 { self.liveQberHistory.removeFirst() }
            let liveLoss = self.photonCount > 0 ? Double(max(0, self.photonCount - self.liveArrivedCount)) / Double(self.photonCount) * 100 : 0
            self.liveLossHistory.append(liveLoss)
            if self.liveLossHistory.count > 32 { self.liveLossHistory.removeFirst() }
            let keyRate = self.liveArrivedCount > 0 ? Double(self.liveMatchCount) / Double(self.liveArrivedCount) * 100 : 0
            self.liveKeyRateHistory.append(keyRate)
            if self.liveKeyRateHistory.count > 32 { self.liveKeyRateHistory.removeFirst() }
        }
    }
    
    private func processKey() {
        transmissionPhase = .basisReveal
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.siftKey()
        }
    }
    
    private func siftKey() {
        transmissionPhase = .keySifting
        
        let matchingBits = keyBits.filter { $0.isMatch }
        
        rawKey = keyBits.map { String($0.rawBit) }.joined()
        
        // Sifted key: only where bases matched
        siftedKey = matchingBits.map { String($0.rawBit) }.joined()
        secureKeyBitsGenerated = matchingBits.count
        
        // Calculate QBER from matching bits (Alice vs Bob comparison)
        let errors = matchingBits.filter { $0.aliceBit != $0.rawBit }
        errorCount = errors.count
        totalCompared = matchingBits.count
        qber = totalCompared > 0 ? Double(errorCount) / Double(totalCompared) * 100 : 0
        isKeySecure = qber < 11
        
        transmissionPhase = .complete
        isTransmitting = false
    }
    
    func toggleEve() {
        eveEnabled.toggle()
    }
    
    func reset() {
        photons = []
        aliceBases = []
        bobBases = []
        keyBits = []
        rawKey = ""
        siftedKey = ""
        qber = 0
        errorCount = 0
        totalCompared = 0
        isKeySecure = true
        mentorDestroyedKey = false
        mentorStatusMessage = ""
        isTransmitting = false
        transmissionPhase = .idle
        satellitePosition = 0.5
        liveArrivedCount = 0
        liveQberValue = 0
        liveMatchCount = 0
        liveErrorCount = 0
        liveQberHistory = []
        liveLossHistory = []
        liveKeyRateHistory = []
        entangledPairsGenerated = 0
        matchingBasesCount = 0
        secureKeyBitsGenerated = 0
        noiseInjectionEnabled = false
        detectorBlindingEnabled = false
        eveEnabled = false
    }
    
    func applyAIOptimization() {
        // AI-inspired tuning to stabilize channel
        photonCount = max(16, Int(Double(photonCount) * 0.65))
        atmosphericNoise = max(0, atmosphericNoise - 0.05)
        cloudCover = max(0, cloudCover - 0.2)
        atmosphericTurbulence = max(0, atmosphericTurbulence - 0.2)
        beamAlignment = min(100, beamAlignment + 8)
        laserStabilization = min(100, laserStabilization + 8)
    }
    
    private func polarizationFor(bit: Int, basis: QKDBasis) -> Polarization {
        switch (bit, basis) {
        case (0, .rectilinear): return .vertical
        case (1, .rectilinear): return .horizontal
        case (0, .diagonal): return .diagonal45
        case (1, .diagonal): return .diagonal135
        default: return .vertical
        }
    }
}
