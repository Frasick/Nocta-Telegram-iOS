import Foundation

public enum NoctaSyncEvent: Sendable {
    case gifts
    case badges
    case banners
    case all
}

public final class NoctaSyncService: @unchecked Sendable {
    private var task: Task<Void, Never>?
    private let onEvent: @Sendable (NoctaSyncEvent) -> Void

    public init(onEvent: @escaping @Sendable (NoctaSyncEvent) -> Void) {
        self.onEvent = onEvent
    }

    deinit {
        task?.cancel()
    }

    public func start() {
        guard task == nil else { return }
        task = Task { [weak self] in
            guard let self else { return }
            await self.run()
        }
    }

    public func stop() {
        task?.cancel()
        task = nil
    }

    private func run() async {
        while !Task.isCancelled {
            do {
                try await listenOnce()
            } catch {
                if Task.isCancelled { return }
                try? await Task.sleep(nanoseconds: 4_000_000_000)
            }
        }
    }

    private func listenOnce() async throws {
        guard let url = URL(string: "https://ntfy.sh/\(NoctaConfig.updateTopic)/json") else { return }
        var request = URLRequest(url: url)
        request.timeoutInterval = 3600
        request.setValue("application/x-ndjson", forHTTPHeaderField: "Accept")
        request.setValue("Nocta-iOS", forHTTPHeaderField: "User-Agent")
        let (bytes, response) = try await URLSession.shared.bytes(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        for try await line in bytes.lines {
            guard line.contains("message") else { continue }
            let hasGifts = line.contains("gifts")
            let hasBadges = line.contains("badges")
            let hasBanners = line.contains("banners")
            let hasAll = line.contains("all")
            if hasAll {
                onEvent(.all)
            } else if hasGifts {
                onEvent(.gifts)
            } else if hasBadges {
                onEvent(.badges)
            } else if hasBanners {
                onEvent(.banners)
            }
        }
    }
}
