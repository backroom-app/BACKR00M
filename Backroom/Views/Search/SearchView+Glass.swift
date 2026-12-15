import LNPopupController
import SwiftUI
import TipKit

extension SearchView {
    private var fieldPrompt: String {
        switch scope {
        case .appleMusic: "Search online"
        case .library: "Search your library"
        case .lyrics: "Search your lyrics"
        }
    }

    private var searchBar: some View {
        GlassFieldBox(filled: fieldShown) {
            TextField(fieldPrompt, text: $query)
                .focused($searchFocused)
                .submitLabel(.search)
                .onSubmit { rememberSearch(query) }
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .fixedSize(horizontal: !fieldShown, vertical: false)
                .frame(maxWidth: .infinity, alignment: fieldShown ? .leading : .center)
                .opacity(fieldShown ? 1 : 0)
                .pageSwipe(pageCount: SearchScope.allCases.count, onChanged: swipeScope, onEnded: endScopeSwipe)
        }
        .padding(GlassField.inset)
        .frame(height: fieldHeight)
        .toastTopBar()
    }

    var glassInput: SearchGlassInput {
        let suggestions = scope == .appleMusic ? catalog.suggestions.count : 0
        return SearchGlassInput(
            shown: true,
            typing: !typingPaused,
            loading: !isLanding && (catalog.isSearching || moduleSearching),
            keyboardUp: searchFocused,
            suggestionRows: isLanding ? (recentSearches.isEmpty ? 0 : 1) : suggestions,
            resultRows: isLanding ? recentSearches.count : (nothingFound ? 1 : resultRowCount - suggestions),
            barHeight: fieldHeight,
            resultRowHeight: isLanding ? 52 : (nothingFound ? noResultsHeight : 76),
            keyboardOverlap: keyboardOverlap,
            availableHeight: glassRoom
        )
    }

    private var layoutFocused: Bool { edgeHeldGlass?.keyboardUp ?? searchFocused }

    private var glassRoom: Double {
        max(0, layoutFocused ? availableHeight : min(availableHeight, miniBarTop - contentTop - 12))
    }

    var noResultsHeight: Double {
        let bottom = keyboardShown ? switcherBottom - switcherHeight - 10 : glassRoom
        return max(76, bottom - fieldHeight)
    }

    var keyboardShown: Bool { layoutFocused && keyboardTop.isFinite }

    var switcherBottom: Double {
        keyboardShown ? keyboardTop - contentTop - 8 : glassRoom
    }

    private static func visiblePopupBar() -> UIView? {
        let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
        func find(_ view: UIView) -> UIView? {
            if view is LNPopupBar, view.window != nil, !view.isHidden, view.alpha > 0.01 { return view }
            for sub in view.subviews { if let hit = find(sub) { return hit } }
            return nil
        }
        return windows.lazy.compactMap { find($0) }.first
    }

    func readMiniBarTop() {
        let started = CACurrentMediaTime()
        let found = Self.visiblePopupBar()
        let cost = Int((CACurrentMediaTime() - started) * 1000)
        guard let bar = found else {
            miniBarTop = .infinity
            TouchLog.log("search mini bar none (\(cost) ms)")
            return
        }
        miniBarTop = bar.convert(bar.bounds, to: nil).minY
        TouchLog.log("search mini bar top \(Int(miniBarTop)) content top \(Int(contentTop)) (\(cost) ms)")
    }

    var glassPhase: SearchGlassPhase { SearchGlassModel.phase(for: edgeHeldGlass ?? glassInput) }

    func morph(toward target: SearchGlassPhase, using spring: Animation = .spring(duration: 0.5, bounce: 0.18)) {
        guard !morphing, !switchingScope, target != shownPhase else { return }
        morphing = true
        let step = SearchGlassModel.nextStep(from: shownPhase, toward: target, newQuery: queryIsNew)
        if step.isResults { queryIsNew = false }
        if step == .loadingCircle {
            withAnimation(.spring(duration: 0.5, bounce: 0.18)) { fieldShown = false }
        }
        withAnimation(spring) {
            shownPhase = step
        } completion: {
            if step != .loadingCircle {
                withAnimation(.easeOut(duration: 0.2)) { fieldShown = true }
            }
            morphing = false
            TouchLog.log("search morph landed \(step) field \(fieldShown)")
            morph(toward: glassPhase)
        }
    }

    var searchGlass: some View {
        let full = max(fieldHeight, availableWidth - 24)
        let width: CGFloat
        let height: CGFloat
        let radius: CGFloat
        switch shownPhase {
        case .hidden, .bar:
            width = full
            height = fieldHeight
            radius = fieldHeight / 2
        case .loadingCircle:
            width = fieldHeight
            height = fieldHeight
            radius = fieldHeight / 2
        case .results(let list, _):
            width = full
            height = fieldHeight + list
            radius = 34
        }
        return VStack(spacing: 0) {
            searchBar
            if case .results(let list, let scrolls) = glassPhase {
                resultsList(height: list, scrolls: scrolls)
                    .opacity(fieldShown ? 1 : 0)
            }
        }
        .frame(width: width, height: height, alignment: .top)
        .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
        .overlay { if shownPhase == .loadingCircle { ProgressView() } }
        .glassCardSurface(cornerRadius: radius)
        .frame(maxWidth: .infinity)
        .onGeometryChange(for: Double.self) { $0.frame(in: .global).maxY } action: { if pulling != .edge { glassBottom = $0 } }
        .onChange(of: glassPhase, initial: true) { _, phase in
            TouchLog.log("search glass \(phase) room \(Int(glassRoom)) keyboard over \(Int(keyboardOverlap)) shown \(shownPhase) field \(fieldShown) morphing \(morphing) switching \(switchingScope) scope \(scope.rawValue) rows \(catalog.rows.count) suggestions \(catalog.suggestions.count) modules \(moduleSections.count)")
            morph(toward: phase)
        }
    }

    var keyboardOverlap: Double {
        layoutFocused ? max(0, glassBottom - (keyboardTop - switcherHeight - 10)) : 0
    }
}
