import SwiftUI

enum BarAccessoryRoom {
    case none
    case scrollContent
    case content
}

extension View {
    func barAccessory<Accessory: View>(room: BarAccessoryRoom = .none, holds: Bool = false,
                                       @ViewBuilder _ accessory: () -> Accessory) -> some View {
        modifier(BarAccessory(room: room, holds: holds, accessory: accessory()))
    }
}

private struct BarAccessory<Accessory: View>: ViewModifier {
    let room: BarAccessoryRoom
    let holds: Bool
    let accessory: Accessory
    @ObservedObject private var bar = MiniBarFrame.shared
    @State private var page: CGRect = .null
    @State private var height: CGFloat = 0
    @State private var held: BottomStack.Lane?
    @State private var steady = SteadyBarRoom()

    func body(content: Content) -> some View {
        let lane = BottomStack.lane(live: bar.lane, held: held, holds: holds)
        let insets = page.isNull ? nil : lane.flatMap { BottomStack.insets(lane: $0, page: page) }
        let placed = insets ?? BottomStack.unplaced
        let aboveHome: CGFloat? = insets == nil ? nil : .zero
        let covered = BarCover.shared.covered
        let reserved = steady.room.room(wanted: BottomStack.room(insets: insets, accessoryHeight: height),
                                        pageHeight: page.isNull ? 0 : page.height)
        return reserving(content, reserved)
            .overlay {
                Color.clear
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { page = $0 }
                    .ignoresSafeArea(.all, edges: .bottom)
                    .allowsHitTesting(false)
            }
            .overlay {
                GeometryReader { proxy in
                    let overlap = BottomStack.keyboardOverlap(page: page, shown: proxy.frame(in: .global))
                    VStack(spacing: 0) {
                        Spacer(minLength: 0)
                        accessory
                            .opacity(covered ? 0 : 1)
                            .allowsHitTesting(!covered)
                            .animation(.default, value: covered)
                            .frame(maxWidth: .infinity)
                            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
                            .padding(.leading, placed.leading)
                            .padding(.trailing, placed.trailing)
                            .padding(.bottom, BottomStack.aboveKeyboard(placed: placed.bottom, overlap: overlap))
                            .safeAreaPadding(.bottom, overlap > 0 ? .zero : aboveHome)
                    }
                }
                .ignoresSafeArea(.container, edges: .bottom)
            }
            .onChange(of: bar.lane, initial: true) { _, lane in
                held = holds ? held : lane
            }
    }

    @ViewBuilder
    private func reserving(_ content: Content, _ reserved: CGFloat) -> some View {
        switch room {
        case .none:
            content
        case .scrollContent:
            content.contentMargins(.bottom, reserved, for: .scrollContent)
        case .content:
            content
                .padding(.bottom, reserved)
                .ignoresSafeArea(.container, edges: .bottom)
        }
    }
}

private final class SteadyBarRoom {
    var room = BottomStack.ScrollRoom()
}
