import SwiftUI

struct ZoomLabRow<Label: View>: View {
    @ViewBuilder var label: () -> Label
    @State private var showLab = false

    var body: some View {
        Button { showLab = true } label: {
            HStack {
                label()
                RowChevron()
            }
        }
        .fullScreenCover(isPresented: $showLab) {
            ZoomLabView()
        }
    }
}

private enum ZoomLabKind: String, CaseIterable {
    case swiftUI = "SwiftUI"
    case uiKit = "UIKit"
    case mixed = "Mixed"
    case mixed2 = "Mixed 2"
}

struct ZoomLabView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var kind = ZoomLabKind.swiftUI

    fileprivate static let colors: [Color] = [.red, .orange, .yellow, .green, .mint, .blue, .indigo, .purple]

    var body: some View {
        VStack(spacing: 0) {
            Picker("Lab", selection: $kind) {
                ForEach(ZoomLabKind.allCases, id: \.self) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 20.0)
            .padding(.vertical, 8.0)
            switch kind {
            case .swiftUI:
                ZoomLabSwiftUIGrid(close: { dismiss() })
            case .uiKit:
                ZoomLabUIKit(colors: Self.colors, close: { dismiss() })
                    .ignoresSafeArea(edges: .bottom)
            case .mixed:
                ZoomLabMixedGrid(colors: Self.colors, close: { dismiss() })
            case .mixed2:
                ZoomLabMixed2Grid(colors: Self.colors, close: { dismiss() })
            }
        }
        .background(Color.black)
    }
}

private struct ZoomLabSwiftUIGrid: View {
    let close: () -> Void
    @Namespace private var zoomNS

    private static let colors = ZoomLabView.colors

    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: MediaGrid.gap, alignment: .leading),
        count: 2
    )

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: MediaGrid.gap) {
                    ForEach(Self.colors.indices, id: \.self) { index in
                        NavigationLink {
                            ZoomLabPage(number: index + 1, color: Self.colors[index])
                                .navigationTransition(.zoom(sourceID: index, in: zoomNS))
                        } label: {
                            ZoomLabSquare(number: index + 1, color: Self.colors[index])
                                .matchedTransitionSource(id: index, in: zoomNS)
                        }
                        .buttonStyle(.plain)
                        .simultaneousGesture(TapGesture().onEnded {
                            TouchLog.log("lab tile tapped \(index + 1)")
                        })
                    }
                }
                .padding(.top, 13.0)
                .padding(.horizontal, 20.0)
            }
            .background(Color.black)
            .navigationTitle("Zoom Lab")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { close() } label: { Image(systemName: "xmark") }
                }
            }
        }
        .tint(nil)
    }
}

struct ZoomLabSquare: View {
    let number: Int
    let color: Color

    var body: some View {
        color
            .aspectRatio(1, contentMode: .fit)
            .overlay {
                Text("\(number)")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)
            }
    }
}

private struct ZoomLabPage: View {
    let number: Int
    let color: Color

    var body: some View {
        color
            .ignoresSafeArea()
            .overlay {
                Text("\(number)")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)
            }
            .onAppear { TouchLog.log("lab page APPEAR \(number)") }
            .onDisappear { TouchLog.log("lab page DISAPPEAR \(number)") }
    }
}
