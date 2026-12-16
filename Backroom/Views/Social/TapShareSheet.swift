#if DEBUG
import SwiftUI

struct TapShareSheet: View {
    @StateObject private var tap = TapShareService()
    @ObservedObject private var account = CreateService.shared
    @State private var pulse = false

    var body: some View {
        VStack(spacing: Design.Space.xl) {
            if account.socialUserID == nil {
                ContentUnavailableView("Sign in to tap phones", icon: "hand.tap",
                                       description: Text("Sign in on the Create tab first."))
            } else {
                content
            }
        }
        .padding(.top, Design.Space.xxxl)
        .padding(.bottom, Design.Space.l)
        .padding(.horizontal, TileGrid.inset)
        .frame(maxWidth: .infinity)
        .fixedSize(horizontal: false, vertical: true)
        .onAppear { if account.socialUserID != nil { tap.start() } }
        .onDisappear { tap.stop() }
        .tint(nil)
        .fittedSheetHeights()
        .preferredColorScheme(.dark)
    }

    @ViewBuilder private var content: some View {
        switch tap.session.phase {
        case .looking:
            Image(icon: "hand.tap")
                .font(.largeTitle)
                .foregroundStyle(.white)
                .scaleEffect(pulse ? Design.Social.tapPulse : 1)
                .animation(.easeInOut(duration: 0.9).repeatForever(), value: pulse)
                .onAppear { pulse = true }
            Text(tap.connected ? "Now hold the tops of your phones together." : "Open Tap Phones on the other phone too.")
                .font(.headline).foregroundStyle(.white).multilineTextAlignment(.center)
            Text("Nothing is shared until you both tap Share.")
                .font(.footnote).foregroundStyle(Palette.secondaryText).multilineTextAlignment(.center)
        case .asking, .waiting:
            Text(tap.session.mine ? "Waiting for the other phone…" : "Share profiles with the phone next to you?")
                .font(.headline).foregroundStyle(.white).multilineTextAlignment(.center)
                .transition(.scale.combined(with: .opacity))
            HStack(spacing: Design.Space.m) {
                Button { tap.decline() } label: { Text("Not Now") }
                    .buttonStyle(.glassPill)
                Button { tap.accept() } label: { Text("Share") }
                    .buttonStyle(.glassPill)
                    .disabled(tap.session.mine)
            }
        case .shared:
            if let friend = tap.friend {
                let person = SocialPerson(name: friend.name, color: ProfileColor.of(friend.id).color, live: friend,
                                          avatarPath: friend.avatarPath)
                SocialAvatar(person: person, side: Design.Social.profileAvatar)
                    .transition(.scale.combined(with: .opacity))
                TileLabel(text: person.name, font: .title2.weight(.bold), color: .white, alignment: .center)
                SocialLiveFriendButton(id: friend.id, person: person)
            } else {
                Text("Profiles shared.").font(.headline).foregroundStyle(.white)
            }
        case .declined:
            Text("Not shared.").font(.headline).foregroundStyle(.white)
        }
    }
}

struct TapPhonesPill: View {
    @State private var shown = false

    var body: some View {
        Button { shown = true } label: { Label("Tap Phones", icon: "hand.tap") }
            .buttonStyle(.glassPill)
            .sheet(isPresented: $shown) { TapShareSheet() }
    }
}

struct TapPhonesButton: View {
    @State private var shown = false

    var body: some View {
        TopBarButton(systemName: "hand.tap", label: "Tap Phones") { shown = true }
            .sheet(isPresented: $shown) { TapShareSheet() }
    }
}
#endif
