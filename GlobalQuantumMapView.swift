//
//  GlobalQuantumMapView.swift
//  QuantumLink
//
//  Future quantum network visualization — ESA, NASA inspired
//     

import SwiftUI

struct GlobalQuantumMapView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var startNode: String = "Beijing"
    @State private var endNode: String = "Vienna"
    @State private var showBeam = false
    
    struct NetworkRoute: Identifiable {
        let id = UUID()
        let name: String
        let stations: [String]
        let color: Color
    }
    
    let networks: [NetworkRoute] = [
        NetworkRoute(name: "Asia Quantum Network", stations: ["Chennai", "Singapore", "Tokyo", "Beijing"], color: QuantumTheme.accent),
        NetworkRoute(name: "Europe Quantum Network", stations: ["London", "Paris", "Vienna", "Zurich"], color: .blue),
        NetworkRoute(name: "Americas Link", stations: ["New York", "Los Angeles", "São Paulo"], color: .green),
        NetworkRoute(name: "Global Quantum Internet", stations: ["Tokyo", "London", "New York"], color: .purple)
    ]
    
    var body: some View {
        ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Future quantum communication networks")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.8))

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Global Quantum Network Builder")
                            .font(.headline)
                            .foregroundStyle(.white)
                        HStack {
                            Picker("From", selection: $startNode) {
                                ForEach(["Beijing", "Vienna", "Singapore", "USA", "India"], id: \.self) { n in
                                    Text(n).tag(n)
                                }
                            }
                            Picker("To", selection: $endNode) {
                                ForEach(["Beijing", "Vienna", "Singapore", "USA", "India"], id: \.self) { n in
                                    Text(n).tag(n)
                                }
                            }
                        }
                        .pickerStyle(.menu)

                        GeometryReader { geo in
                            let p = positions(in: geo.size)
                            ZStack {
                                ForEach(Array(p.keys), id: \.self) { key in
                                    if let point = p[key] {
                                        Circle()
                                            .fill((key == startNode || key == endNode) ? QuantumTheme.accent : .white.opacity(0.75))
                                            .frame(width: (key == startNode || key == endNode) ? 10 : 7, height: (key == startNode || key == endNode) ? 10 : 7)
                                            .position(point)
                                        Text(key)
                                            .font(.caption2)
                                            .foregroundStyle(.white)
                                            .position(x: point.x, y: point.y + 14)
                                    }
                                }
                                if let a = p[startNode], let b = p[endNode], startNode != endNode {
                                    Path { path in
                                        path.move(to: a)
                                        path.addLine(to: b)
                                    }
                                    .stroke(QuantumTheme.accent.opacity(showBeam ? 0.95 : 0.35), style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: [6, 4]))
                                    .animation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true), value: showBeam)
                                }
                            }
                        }
                        .frame(height: 130)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    ForEach(networks) { network in
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Circle()
                                    .fill(network.color)
                                    .frame(width: 12, height: 12)
                                Text(network.name)
                                    .font(.headline)
                                    .foregroundStyle(.white)
                            }
                            HStack(spacing: 8) {
                                ForEach(Array(network.stations.enumerated()), id: \.offset) { i, station in
                                    if i > 0 {
                                        Image(systemName: "arrow.right")
                                            .font(.caption2)
                                            .foregroundStyle(.white.opacity(0.5))
                                    }
                                    Text(station)
                                        .font(.caption)
                                        .foregroundStyle(network.color)
                                }
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.white.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Inspired by")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.6))
                        Text("European Space Agency • NASA • Micius")
                            .font(.subheadline)
                            .foregroundStyle(QuantumTheme.accent)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(QuantumTheme.accent.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    Spacer(minLength: 40)
                }
                .padding(24)
            }
            .background(spaceGradient)
            .navigationTitle("Global Quantum Map")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(QuantumTheme.accent)
                }
            }
            .onAppear { showBeam = true }
    }

    private func positions(in size: CGSize) -> [String: CGPoint] {
        [
            "Beijing": CGPoint(x: size.width * 0.75, y: size.height * 0.30),
            "Vienna": CGPoint(x: size.width * 0.52, y: size.height * 0.28),
            "Singapore": CGPoint(x: size.width * 0.70, y: size.height * 0.53),
            "India": CGPoint(x: size.width * 0.62, y: size.height * 0.48),
            "USA": CGPoint(x: size.width * 0.20, y: size.height * 0.40)
        ]
    }
    
    private var spaceGradient: some View {
        QuantumTheme.spaceGradient
            .ignoresSafeArea()
    }
}
