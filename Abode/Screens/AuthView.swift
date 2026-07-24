import SwiftUI

enum AuthRoute: Hashable {
    case signUp, signIn
}

/// Sign up / sign in.
///
/// Not drawn in the design — its onboarding offers "Create an account" and
/// "I already have one" and stops there. Both are built from the system's own
/// parts: gold kicker, display heading, `.input` fields, a block primary.
///
/// There is no backend, so credentials are validated for shape and then
/// accepted. Nothing is stored beyond the name and email used to greet you.
struct AuthView: View {
    @Environment(AppState.self) private var state
    @Environment(\.dismiss) private var dismiss

    var mode: AuthRoute

    @State private var fullName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var showsPassword = false
    @State private var errors: [Field: String] = [:]
    @FocusState private var focused: Field?

    enum Field: Hashable { case name, email, password }

    private var isSignUp: Bool { mode == .signUp }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Kicker(isSignUp ? "Create an account" : "Welcome back")

                    Text(isSignUp ? "A register of\nyour own." : "Good to see\nyou again.")
                        .font(.serifDisplay(36))
                        .lineSpacing(36 * 0.04)
                        .foregroundStyle(DS.Colors.text)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 8)

                    Text(isSignUp
                         ? "Save what you love, set up alerts, and tour on your terms."
                         : "Your saved homes and searches are where you left them.")
                        .font(.prose(14))
                        .lineSpacing(14 * 0.5)
                        .foregroundStyle(DS.Colors.ink(0.68))
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 10)
                        .padding(.bottom, 26)

                    if isSignUp {
                        field(
                            label: "Full name",
                            key: .name,
                            placeholder: "Iris Calloway",
                            text: $fullName,
                            contentType: .name,
                            keyboard: .default,
                            submit: .next
                        )
                        .padding(.bottom, 14)
                    }

                    field(
                        label: "Email",
                        key: .email,
                        placeholder: "you@post.com",
                        text: $email,
                        contentType: .emailAddress,
                        keyboard: .emailAddress,
                        submit: .next
                    )
                    .padding(.bottom, 14)

                    passwordField.padding(.bottom, 6)

                    if isSignUp {
                        Text("At least 8 characters.")
                            .font(.prose(11))
                            .foregroundStyle(DS.Colors.ink(0.5))
                    } else {
                        Button("Forgotten your password?") {
                            state.showToast("A reset link would be sent here")
                        }
                        .font(.prose(12))
                        .foregroundStyle(DS.Colors.accent)
                    }

                    AbodeButton(
                        title: isSignUp ? "Create account" : "Sign in",
                        style: .primary,
                        block: true,
                        action: submit
                    )
                    .padding(.top, 24)

                    HStack(spacing: 4) {
                        Text(isSignUp ? "Already have one?" : "New to Abode?")
                            .font(.prose(13))
                            .foregroundStyle(DS.Colors.ink(0.6))
                        NavigationLink(value: isSignUp ? AuthRoute.signIn : AuthRoute.signUp) {
                            Text(isSignUp ? "Sign in" : "Create an account")
                                .font(.prose(13))
                                .foregroundStyle(DS.Colors.accent)
                        }
                        .buttonStyle(.plain)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 16)

                    if isSignUp {
                        Text("By creating an account you agree to Abode's terms and privacy notice.")
                            .font(.prose(11))
                            .lineSpacing(11 * 0.5)
                            .foregroundStyle(DS.Colors.ink(0.45))
                            .multilineTextAlignment(.center)
                            .padding(.top, 20)
                            .padding(.horizontal, 10)
                    }
                }
                .padding(.horizontal, 30)
                .padding(.top, 10)
                .padding(.bottom, 30)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .background(DS.Colors.bg)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(DS.Colors.text)
                }
            }
        }
        .onAppear {
            if !isSignUp, email.isEmpty { email = state.accountEmail }
        }
    }

    // MARK: Fields

    private func field(
        label: String,
        key: Field,
        placeholder: String,
        text: Binding<String>,
        contentType: UITextContentType,
        keyboard: UIKeyboardType,
        submit: SubmitLabel
    ) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label)
                .font(.prose(12))
                .foregroundStyle(DS.Colors.ink(0.7))

            TextField(placeholder, text: text)
                .font(.prose(14))
                .foregroundStyle(DS.Colors.text)
                .tint(DS.Colors.accent)
                .textContentType(contentType)
                .keyboardType(keyboard)
                .textInputAutocapitalization(keyboard == .emailAddress ? .never : .words)
                .autocorrectionDisabled()
                .submitLabel(submit)
                .focused($focused, equals: key)
                .onSubmit(advance)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .frame(minHeight: 36)
                .overlay { border(for: key) }

            errorLabel(for: key)
        }
    }

    private var passwordField: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("Password")
                .font(.prose(12))
                .foregroundStyle(DS.Colors.ink(0.7))

            HStack(spacing: 8) {
                Group {
                    if showsPassword {
                        TextField("••••••••", text: $password)
                    } else {
                        SecureField("••••••••", text: $password)
                    }
                }
                .font(.prose(14))
                .foregroundStyle(DS.Colors.text)
                .tint(DS.Colors.accent)
                .textContentType(isSignUp ? .newPassword : .password)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.go)
                .focused($focused, equals: .password)
                .onSubmit(submit)

                Button {
                    showsPassword.toggle()
                } label: {
                    Image(systemName: showsPassword ? "eye.slash" : "eye")
                        .font(.system(size: 13, weight: .light))
                        .foregroundStyle(DS.Colors.ink(0.45))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .frame(minHeight: 36)
            .overlay { border(for: .password) }

            errorLabel(for: .password)
        }
    }

    private func border(for key: Field) -> some View {
        RoundedRectangle(cornerRadius: DS.Radius.md)
            .stroke(
                errors[key] != nil
                    ? DS.Colors.accent600
                    : (focused == key ? DS.Colors.accent : DS.Colors.divider),
                lineWidth: 1
            )
    }

    @ViewBuilder
    private func errorLabel(for key: Field) -> some View {
        if let message = errors[key] {
            Text(message)
                .font(.prose(11))
                .foregroundStyle(DS.Colors.accent700)
        }
    }

    // MARK: Behaviour

    private func advance() {
        switch focused {
        case .name: focused = .email
        case .email: focused = .password
        default: submit()
        }
    }

    private func submit() {
        errors = validate()
        guard errors.isEmpty else {
            focused = [Field.name, .email, .password].first { errors[$0] != nil }
            return
        }

        focused = nil
        state.signIn(
            name: isSignUp ? fullName.trimmingCharacters(in: .whitespaces) : nil,
            email: email.trimmingCharacters(in: .whitespaces).lowercased()
        )
    }

    private func validate() -> [Field: String] {
        var found: [Field: String] = [:]

        if isSignUp, fullName.trimmingCharacters(in: .whitespaces).isEmpty {
            found[.name] = "Please enter your name."
        }

        let trimmedEmail = email.trimmingCharacters(in: .whitespaces)
        if trimmedEmail.isEmpty {
            found[.email] = "Please enter your email."
        } else if !isPlausibleEmail(trimmedEmail) {
            found[.email] = "That doesn't look like an email address."
        }

        if password.isEmpty {
            found[.password] = "Please enter your password."
        } else if isSignUp, password.count < 8 {
            found[.password] = "Use at least 8 characters."
        }

        return found
    }

    /// Shape only — there is nothing to check it against.
    private func isPlausibleEmail(_ candidate: String) -> Bool {
        let parts = candidate.split(separator: "@", omittingEmptySubsequences: false)
        guard parts.count == 2, !parts[0].isEmpty else { return false }
        let host = parts[1]
        return host.contains(".") && !host.hasPrefix(".") && !host.hasSuffix(".")
    }
}

#Preview("Sign up") {
    NavigationStack { AuthView(mode: .signUp) }.environment(AppState())
}

#Preview("Sign in") {
    NavigationStack { AuthView(mode: .signIn) }.environment(AppState())
}
