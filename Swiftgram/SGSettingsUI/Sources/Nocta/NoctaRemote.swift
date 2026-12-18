import Foundation

public struct NoctaRemoteSnapshot<Value: Sendable>: Sendable {
    public let value: Value
    public let updated: Int64
    public let raw: Data
}

public enum NoctaRemote {
    public static func fetchBest<Value: Decodable & Sendable>(
        _ type: Value.Type,
        mirrors: [String],
        updated: @escaping @Sendable (Value) -> Int64
    ) async -> NoctaRemoteSnapshot<Value>? {
        await withTaskGroup(of: NoctaRemoteSnapshot<Value>?.self) { group in
            for mirror in mirrors {
                group.addTask {
                    try? await fetchSnapshot(type, from: mirror, updated: updated)
                }
            }
            var best: NoctaRemoteSnapshot<Value>?
            for await snapshot in group {
                guard let snapshot else { continue }
                if best == nil || snapshot.updated > best!.updated {
                    best = snapshot
                }
            }
            return best
        }
    }

    public static func fetchSnapshot<Value: Decodable & Sendable>(
        _ type: Value.Type,
        from mirror: String,
        updated: @escaping @Sendable (Value) -> Int64
    ) async throws -> NoctaRemoteSnapshot<Value> {
        guard let url = withCacheBuster(mirror) else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.timeoutInterval = 9
        request.setValue("no-cache", forHTTPHeaderField: "Cache-Control")
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        let value = try JSONDecoder().decode(Value.self, from: data)
        return NoctaRemoteSnapshot(value: value, updated: updated(value), raw: data)
    }

    public static func withCacheBuster(_ string: String) -> URL? {
        let separator = string.contains("?") ? "&" : "?"
        return URL(string: string + separator + "_=" + String(Int(Date().timeIntervalSince1970 * 1000)))
    }
}

public struct NoctaGitHubFile: Decodable, Sendable {
    public let sha: String
    public let content: String
}

public enum NoctaGitHubError: Error, LocalizedError {
    case missingToken
    case http(Int)
    case badPayload

    public var errorDescription: String? {
        switch self {
        case .missingToken: return "Нет GitHub-токена"
        case .http(let code): return "GitHub HTTP \(code)"
        case .badPayload: return "Некорректный ответ GitHub"
        }
    }
}

public struct NoctaGitHubClient: Sendable {
    public let token: String

    public init(token: String) {
        self.token = token.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    public func getFile(path: String) async throws -> (file: NoctaGitHubFile, data: Data) {
        guard !token.isEmpty else { throw NoctaGitHubError.missingToken }
        guard let url = URL(string: "https://api.github.com/repos/\(NoctaConfig.repo)/contents/\(path)?ref=main&_=\(Int(Date().timeIntervalSince1970 * 1000))") else {
            throw NoctaGitHubError.badPayload
        }
        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("opencode", forHTTPHeaderField: "User-Agent")
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw NoctaGitHubError.badPayload }
        guard (200..<300).contains(http.statusCode) else { throw NoctaGitHubError.http(http.statusCode) }
        let file = try JSONDecoder().decode(NoctaGitHubFile.self, from: data)
        let decoded = Data(base64Encoded: file.content, options: .ignoreUnknownCharacters) ?? Data()
        return (file, decoded)
    }

    public func putFile(path: String, data: Data, message: String, sha: String?) async throws {
        guard !token.isEmpty else { throw NoctaGitHubError.missingToken }
        guard let url = URL(string: "https://api.github.com/repos/\(NoctaConfig.repo)/contents/\(path)") else {
            throw NoctaGitHubError.badPayload
        }
        var body: [String: Any] = [
            "message": message,
            "branch": "main",
            "content": data.base64EncodedString()
        ]
        if let sha, !sha.isEmpty {
            body["sha"] = sha
        }
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("opencode", forHTTPHeaderField: "User-Agent")
        let (_, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw NoctaGitHubError.badPayload }
        guard (200..<300).contains(http.statusCode) else { throw NoctaGitHubError.http(http.statusCode) }
    }

    public func purge(path: String) async {
        guard let url = URL(string: "https://purge.jsdelivr.net/gh/\(NoctaConfig.repo)@main/\(path)") else { return }
        _ = try? await URLSession.shared.data(from: url)
    }
}
