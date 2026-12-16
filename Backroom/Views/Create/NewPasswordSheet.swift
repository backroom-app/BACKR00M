import SwiftUI

/// After a reset code or link signs the user in, the new password is set here.
struct NewPasswordSheet: View {
    @ObservedObject private var service = CreateService.shared
    @State private var password = ""
    @State private var showPassword = false
    @State private var busy = false
    @FocusState private var focused: Bool

    var body: some View {
        let ready = PasswordRule.isReady(password)
        VStack(spacing: Design.Space.xl) {
            Text("New Password").font(.largeTitle.bold())
                .accessibilityAddTraits(.isHeader)
            HStack {
                Group {
                    if showPassword {
                        TextField("New Password", text: $password)
                            .textContentType(.newPassword)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    } else {
                        SecureField("New Password", text: $password)
                            .textContentType(.newPassword)
                    }
                }
                .submitLabel(.done)
                .focused($focused)
                .onSubmit(save)
                .accessibilityLabel("New Password")
                Button {
                    showPassword.toggle()
                    focused = true
                } label: {
                    Image(icon: showPassword ? "eye.slash" : "eye")
                        .foregroundStyle(.secondary)
                        .frame(width: Design.Create.pillHeight - Design.Space.xl, height: Design.Create.pillHeight - Design.Space.xl)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                .accessibilityLabel(showPassword ? "Hide Password" : "Show Password")
            }
            .padding(.leading, Design.Create.pillLeading)
            .padding(.trailing, Design.Create.pillTrailing)
            .frame(height: Design.Create.pillHeight)
            .glassEffect(.regular, in: .capsule)
            HStack(spacing: Design.Space.xs) {
                Image(icon: ready ? "checkmark.circle.fill" : "circle.dashed")
                Text(PasswordRule.hint(password))
            }
            .font(.footnote)
            .foregroundStyle(ready ? .primary : .secondary)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Password needs at least \(PasswordRule.minLength) characters")
            .accessibilityValue(PasswordRule.hint(password))
            Button(action: save) {
                Text(busy ? "Saving…" : "Save Password").frame(maxWidth: .infinity)
            }
            .buttonStyle(.glassPill)
            .disabled(busy || !ready)
        }
        .padding(Design.Space.xxxl)
        .onAppear { focused = true }
    }

    private func save() {
        guard !busy, PasswordRule.isReady(password) else { return }
        busy = true
        Task {
            defer { busy = false }
            do {
                try await service.setPassword(password)
                Toast.show("Password changed.", icon: "checkmark.circle.fill")
            } catch {
                if let message = CreateService.friendlyMessage(for: error, action: .newPassword) { Toast.show(message) }
            }
        }
    }
}
