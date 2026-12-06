import SwiftUI

// Log in or create an account (POST /auth/login, POST /auth/signup)
struct AuthView: View {
    @EnvironmentObject var session: Session

    @State private var isSignUp = false
    @State private var email = ""
    @State private var username = ""
    @State private var identifier = ""
    @State private var password = ""
    @State private var isWorking = false
    @State private var errorMessage = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("AUX")
                    .font(.system(size: 56, weight: .black))
                    .foregroundColor(.auxAccent)
                    .padding(.top, 40)
                Text("Rank music the way you actually feel about it.")
                    .font(.title3)
                    .foregroundColor(.auxMuted)

                Picker("Mode", selection: $isSignUp) {
                    Text("Log in").tag(false)
                    Text("Sign up").tag(true)
                }
                .pickerStyle(.segmented)

                if isSignUp {
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .textFieldStyle(.roundedBorder)
                    TextField("Username (3-20 letters, numbers, _ or .)", text: $username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .textFieldStyle(.roundedBorder)
                } else {
                    TextField("Email or username", text: $identifier)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .textFieldStyle(.roundedBorder)
                }

                SecureField("Password (8 characters or more)", text: $password)
                    .textFieldStyle(.roundedBorder)

                if !errorMessage.isEmpty {
                    Text(errorMessage)
                        .foregroundColor(.auxAccent)
                        .font(.subheadline)
                }

                PrimaryButton(title: isSignUp ? "Create account" : "Log in", isWorking: isWorking) {
                    Task {
                        await submit()
                    }
                }

                Text("The first sign-in can take up to a minute while the AUX server wakes up.")
                    .font(.caption)
                    .foregroundColor(.auxMuted)
            }
            .padding(24)
        }
        .background(Color.auxPaper)
    }

    func submit() async {
        errorMessage = ""
        isWorking = true
        do {
            if isSignUp {
                try await session.signUp(email: email.trimmingCharacters(in: .whitespaces),
                                         username: username.lowercased(),
                                         password: password)
            } else {
                try await session.logIn(identifier: identifier.trimmingCharacters(in: .whitespaces),
                                        password: password)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isWorking = false
    }
}
