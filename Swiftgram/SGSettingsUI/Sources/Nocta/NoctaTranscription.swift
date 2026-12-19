import AVFoundation
import Combine
import Foundation
import Speech

public enum NoctaTranscriptionError: Error, LocalizedError {
    case notAuthorized
    case unavailable
    case noOnDeviceModel
    case audio(String)

    public var errorDescription: String? {
        switch self {
        case .notAuthorized: return "Нет доступа к микрофону или распознаванию речи"
        case .unavailable: return "Распознавание речи сейчас недоступно"
        case .noOnDeviceModel: return "Локальная модель русского языка не установлена"
        case .audio(let message): return message
        }
    }
}

private final class NoctaSpeechRequestBox: @unchecked Sendable {
    let request: SFSpeechAudioBufferRecognitionRequest

    init(_ request: SFSpeechAudioBufferRecognitionRequest) {
        self.request = request
    }
}

@MainActor
public final class NoctaTranscriptionService: ObservableObject {
    @Published public private(set) var transcript = ""
    @Published public private(set) var isRecording = false
    @Published public private(set) var errorMessage: String?

    private var engine: AVAudioEngine?
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var recognizer: SFSpeechRecognizer?

    public init() {}

    public func start(localeIdentifier: String = "ru-RU") async {
        guard !isRecording else { return }
        transcript = ""
        errorMessage = nil

        let authorized = await requestAuthorization()
        guard authorized else {
            errorMessage = NoctaTranscriptionError.notAuthorized.localizedDescription
            return
        }
        guard let recognizer = SFSpeechRecognizer(locale: Locale(identifier: localeIdentifier)), recognizer.isAvailable else {
            errorMessage = NoctaTranscriptionError.unavailable.localizedDescription
            return
        }
        guard recognizer.supportsOnDeviceRecognition else {
            errorMessage = NoctaTranscriptionError.noOnDeviceModel.localizedDescription
            return
        }
        self.recognizer = recognizer

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        request.requiresOnDeviceRecognition = true
        if #available(iOS 16.0, *) {
            request.addsPunctuation = true
        }
        self.request = request

        do {
            #if os(iOS)
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.record, mode: .measurement, options: .duckOthers)
            try session.setActive(true, options: .notifyOthersOnDeactivation)
            #endif

            let requestBox = NoctaSpeechRequestBox(request)
            let engine = AVAudioEngine()
            let input = engine.inputNode
            let format = input.outputFormat(forBus: 0)
            input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
                requestBox.request.append(buffer)
            }
            engine.prepare()
            try engine.start()
            self.engine = engine
            isRecording = true

            task = recognizer.recognitionTask(with: request) { [weak self] result, error in
                Task { @MainActor in
                    if let result {
                        self?.transcript = result.bestTranscription.formattedString
                    }
                    if let error {
                        self?.errorMessage = error.localizedDescription
                    }
                }
            }
        } catch {
            errorMessage = NoctaTranscriptionError.audio(error.localizedDescription).localizedDescription
            stop()
        }
    }

    public func stop() {
        engine?.stop()
        engine?.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        task?.cancel()
        engine = nil
        request = nil
        task = nil
        isRecording = false
        #if os(iOS)
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        #endif
    }

    private func requestAuthorization() async -> Bool {
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
    }
}
