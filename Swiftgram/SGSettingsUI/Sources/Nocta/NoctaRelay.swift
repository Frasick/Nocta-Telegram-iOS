import Foundation

public enum NoctaRelayError: Error, LocalizedError {
    case badResponse(Int)
    case network(String)

    public var errorDescription: String? {
        switch self {
        case .badResponse(let code): return "ntfy HTTP \(code)"
        case .network(let message): return message
        }
    }
}

public struct NoctaRelay: Sendable {
    public init() {}

    public func sendGift(from: Int64, to: Int64, gift: NoctaGiftRecord) async throws {
        struct Action: Encodable {
            let v: Int
            let action: String
            let from: Int64
            let to: Int64
            let gift: NoctaGiftRecord
        }
        let action = Action(v: 1, action: "send_gift", from: from, to: to, gift: gift)
        let data = try JSONEncoder().encode(action)
        try await post(topic: NoctaConfig.actionTopic, body: data)
    }

    public func pingUpdated(scope: String) async throws {
        struct Ping: Encodable {
            let event: String
            let scope: String
            let ts: Int64
        }
        let ping = Ping(event: "updated", scope: scope, ts: Int64(Date().timeIntervalSince1970 * 1000))
        let data = try JSONEncoder().encode(ping)
        try await post(topic: NoctaConfig.updateTopic, body: data)
    }

    public func uploadBanner(userID: Int64, jpeg: Data) async throws {
        guard userID > 0, jpeg.count >= 64 else {
            throw NoctaRelayError.network("Некорректный баннер")
        }
        let body = try JSONSerialization.data(withJSONObject: [
            "v": 1,
            "action": "banner",
            "user": userID,
            "ts": Int64(Date().timeIntervalSince1970 * 1000)
        ])
        try await post(
            topic: NoctaConfig.actionTopic,
            body: body,
            contentType: "image/jpeg",
            extraHeaders: [
                "Filename": "\(userID).jpg",
                "Message": String(data: body, encoding: .utf8) ?? ""
            ]
        )
    }

    private func post(
        topic: String,
        body: Data,
        contentType: String = "application/json",
        extraHeaders: [String: String] = [:]
    ) async throws {
        guard let url = URL(string: "https://ntfy.sh/\(topic)") else {
            throw NoctaRelayError.network("Некорректный адрес ntfy")
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.httpBody = body
        request.timeoutInterval = 20
        request.setValue(contentType, forHTTPHeaderField: "Content-Type")
        request.setValue("no", forHTTPHeaderField: "Firebase")
        request.setValue("Nocta-iOS", forHTTPHeaderField: "User-Agent")
        for (key, value) in extraHeaders {
            request.setValue(value, forHTTPHeaderField: key)
        }
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse else {
                throw NoctaRelayError.network("Нет ответа ntfy")
            }
            guard (200..<300).contains(http.statusCode) else {
                throw NoctaRelayError.badResponse(http.statusCode)
            }
        } catch let error as NoctaRelayError {
            throw error
        } catch {
            throw NoctaRelayError.network(error.localizedDescription)
        }
    }
}
