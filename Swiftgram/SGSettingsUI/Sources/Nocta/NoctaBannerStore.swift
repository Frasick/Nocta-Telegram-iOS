import Combine
import Foundation

@MainActor
public final class NoctaBannerStore: ObservableObject {
    @Published public private(set) var lastError: String?
    private let relay: NoctaRelay

    public init(relay: NoctaRelay = NoctaRelay()) {
        self.relay = relay
    }

    public func upload(jpeg: Data, userID: Int64) async -> String? {
        do {
            try await relay.uploadBanner(userID: userID, jpeg: jpeg)
            lastError = nil
            return nil
        } catch {
            lastError = error.localizedDescription
            return error.localizedDescription
        }
    }

    public func url(for userID: Int64) -> URL? {
        guard userID > 0 else { return nil }
        return URL(string: NoctaConfig.rawBase + NoctaConfig.bannersDirectory + "/\(userID).jpg")
    }
}
