import Foundation

// Who is logged in. The login token is saved so you stay logged in after closing the app.
@MainActor
class Session: ObservableObject {
    @Published var user: User? = nil
    @Published var isStarting = true

    private let tokenKey = "aux.token"

    // Runs when the app opens
    func restore() async {
        if let saved = UserDefaults.standard.string(forKey: tokenKey) {
            APIClient.shared.token = saved
            do {
                user = try await APIClient.shared.me()
            } catch {
                // 401 = the token expired, so log in again. Other errors (no internet) also
                // land on the login screen, but the saved token is kept for next time.
                if let apiError = error as? APIError, apiError.status == 401 {
                    logOut()
                }
            }
        }
        isStarting = false
    }

    func logIn(identifier: String, password: String) async throws {
        let response = try await APIClient.shared.login(identifier: identifier, password: password)
        finish(response)
    }

    func signUp(email: String, username: String, password: String) async throws {
        let response = try await APIClient.shared.signup(email: email, username: username, password: password)
        finish(response)
    }

    func logOut() {
        APIClient.shared.token = nil
        UserDefaults.standard.removeObject(forKey: tokenKey)
        user = nil
    }

    private func finish(_ response: AuthResponse) {
        APIClient.shared.token = response.token
        UserDefaults.standard.set(response.token, forKey: tokenKey)
        user = response.user
    }
}
