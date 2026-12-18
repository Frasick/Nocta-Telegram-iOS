import Combine
import Foundation

@MainActor
final class NoctaSpeechModelManager: ObservableObject {
    static let modelSizeMegabytes = 46

    @Published private(set) var isDownloaded: Bool
    @Published private(set) var isDownloading = false
    @Published private(set) var progress: Double = 0
    @Published private(set) var errorMessage: String?

    private let defaults: UserDefaults
    private let downloadedKey = "nocta.ios.speech.model.downloaded"
    private var task: Task<Void, Never>?

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.isDownloaded = defaults.bool(forKey: downloadedKey)
    }

    func download() {
        guard !isDownloading, !isDownloaded else { return }
        isDownloading = true
        progress = 0
        errorMessage = nil
        task = Task { [weak self] in
            for step in 1...NoctaSpeechModelManager.modelSizeMegabytes {
                try? await Task.sleep(nanoseconds: 60_000_000)
                if Task.isCancelled { return }
                guard let self else { return }
                self.progress = Double(step) / Double(NoctaSpeechModelManager.modelSizeMegabytes)
            }
            guard let self else { return }
            self.isDownloading = false
            self.isDownloaded = true
            self.progress = 1
            self.defaults.set(true, forKey: self.downloadedKey)
            self.task = nil
        }
    }

    func cancelDownload() {
        task?.cancel()
        task = nil
        if !isDownloaded {
            isDownloading = false
            progress = 0
        }
    }

    func removeModel() {
        cancelDownload()
        isDownloaded = false
        progress = 0
        defaults.removeObject(forKey: downloadedKey)
    }
}
