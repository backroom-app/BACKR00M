import SwiftUI
import UIKit

struct ConnectAgentSection: View {
    var body: some View {
        Section {
            VStack(spacing: Design.Space.l) {
                AgentWheelView()
                VStack(spacing: Design.Space.xs) {
                    Text(AgentWheel.title)
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text(AgentWheel.line)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity)
            .listRowBackground(Color.clear)
        }
    }
}

struct AgentWheelView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var start = Date()
    @State private var settled = 0.0
    @State private var dragged = 0.0

    private let radius = Double(Design.Settings.agentWheelRadius)
    private let tile = Double(Design.Settings.agentTile)

    var body: some View {
        let center = AgentWheel.center(radius: radius, tile: tile)
        TimelineView(.animation(paused: reduceMotion)) { context in
            let rotation = AgentWheel.spun(from: settled, seconds: context.date.timeIntervalSince(start), still: reduceMotion) + dragged
            ZStack(alignment: .topLeading) {
                ForEach(AgentWheel.slots(rotation: rotation, radius: radius, tile: tile).filter(\.shown), id: \.index) { slot in
                    AgentTile(agent: slot.agent)
                        .position(x: CGFloat(center.x + slot.x), y: CGFloat(center.y + slot.y))
                }
            }
        }
        .frame(width: CGFloat(AgentWheel.width(radius: radius, tile: tile)),
               height: CGFloat(AgentWheel.height(radius: radius, tile: tile)), alignment: .topLeading)
        .overlay(alignment: .bottom) {
            LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom)
                .frame(height: Design.Settings.agentWheelFade)
                .allowsHitTesting(false)
        }
        .clipped()
        .contentShape(Rectangle())
        .onTapGesture { ShareKit.present([AgentWheel.page]) }
        .gesture(
            DragGesture(minimumDistance: Design.Space.xs)
                .onChanged { dragged = turn($0, center: center) }
                .onEnded { value in
                    settled += turn(value, center: center)
                    dragged = 0
                }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(AgentWheel.title)
        .accessibilityHint("Shares the Agents page")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { ShareKit.present([AgentWheel.page]) }
    }

    private func turn(_ drag: DragGesture.Value, center: (x: Double, y: Double)) -> Double {
        AgentWheel.turned(from: (Double(drag.startLocation.x), Double(drag.startLocation.y)),
                          to: (Double(drag.location.x), Double(drag.location.y)), center: center)
    }
}

private struct AgentTile: View {
    let agent: AgentWheel.Agent

    var body: some View {
        Group {
            if let image = AgentIcons.found[agent] {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    Palette.controlBackground
                    Image(icon: agent.fallbackIcon)
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(.white)
                }
            }
        }
        .picture(Design.Settings.agentTile, .person)
    }
}

@MainActor
private enum AgentIcons {
    static let found: [AgentWheel.Agent: UIImage] = Dictionary(uniqueKeysWithValues: AgentWheel.Agent.allCases.compactMap { agent in
        UIImage(named: agent.asset).map { (agent, $0) }
    })
}
