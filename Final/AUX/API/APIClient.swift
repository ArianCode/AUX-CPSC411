import Foundation

// Talks to the AUX server (NestJS on Render).
// The server holds the Apple Music key and calls api.music.apple.com for us,
// so no secret ever ships inside the app.

struct APIError: LocalizedError {
    let message: String
    let status: Int?

    var errorDescription: String? {
        return message
    }
}

class APIClient {
    static let shared = APIClient()

    // The shared AUX server. A free Render server sleeps when idle,
    // so the first request after a while can take up to a minute.
    static let baseURL = "https://aux-server-cqre.onrender.com"

    // Set after logging in. Every request sends it as "Authorization: Bearer <token>".
    var token: String? = nil

    func get<T: Decodable>(_ path: String) async throws -> T {
        return try await send(path, method: "GET", body: nil)
    }

    func send<T: Decodable>(_ path: String, method: String, body: [String: Any]?) async throws -> T {
        guard let url = URL(string: APIClient.baseURL + path) else {
            throw APIError(message: "Bad address: \(path)", status: nil)
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.timeoutInterval = 60
        if let body = body {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        if let token = token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        var data = Data()
        var response: URLResponse? = nil
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw APIError(message: "Can't reach the AUX server. Check your internet connection and try again.", status: nil)
        }

        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        if status < 200 || status >= 300 {
            throw APIError(message: serverMessage(from: data) ?? "Server error \(status)", status: status)
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw APIError(message: "The server sent an answer the app couldn't read.", status: status)
        }
    }

    // The server explains errors as { "message": "..." } or { "message": ["...", "..."] }
    private func serverMessage(from data: Data) -> String? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        if let text = json["message"] as? String {
            return text
        }
        if let list = json["message"] as? [String] {
            return list.joined(separator: ", ")
        }
        return nil
    }
}

// Makes text safe to put in a URL (spaces, &, ? and so on)
func urlEncode(_ text: String) -> String {
    var allowed = CharacterSet.urlQueryAllowed
    allowed.remove(charactersIn: "&+=?#")
    return text.addingPercentEncoding(withAllowedCharacters: allowed) ?? ""
}
