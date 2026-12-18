import SwiftUI
import UIKit

struct NoctaTranscriptionView: View {
    @StateObject private var transcriber = NoctaTranscriptionService()
    @StateObject private var model = NoctaSpeechModelManager()
    @AppStorage("nocta.ios.speech.promptSeen") private var promptSeen = false
    @State private var showDownloadPrompt = false
    @State private var copied = false

    var body: some View {
        ZStack {
            NoctaBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    if !model.isDownloaded {
                        downloadCard
                    } else {
                        recorderCard
                    }
                    if let error = transcriber.errorMessage {
                        NoctaCard {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Ошибка")
                                    .font(.headline)
                                    .foregroundStyle(NoctaTheme.red)
                                Text(error)
                                    .font(.subheadline)
                                    .foregroundStyle(NoctaTheme.muted)
                            }
                        }
                    }
                    infoCard
                }
                .padding(16)
            }
        }
        .onAppear {
            if !model.isDownloaded && !model.isDownloading && !promptSeen {
                promptSeen = true
                showDownloadPrompt = true
            }
        }
        .onDisappear {
            if transcriber.isRecording {
                transcriber.stop()
            }
            model.cancelDownload()
        }
        .alert("Скачать локальную модель?", isPresented: $showDownloadPrompt) {
            Button("Позже", role: .cancel) {}
            Button("Скачать (~46 МБ)") {
                model.download()
            }
        } message: {
            Text("Для расшифровки голоса на устройстве нужна локальная модель русского языка размером около 46 МБ. Она скачивается один раз и работает офлайн.")
        }
    }

    private var header: some View {
        NoctaCard {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 10) {
                    Image(systemName: "waveform")
                        .font(.title2)
                        .foregroundStyle(NoctaTheme.accent)
                    Text("Локальная транскрипция")
                        .font(.title2.bold())
                }
                Text("Голос в текст бесплатно для всех. Русский язык по умолчанию, всё работает на устройстве.")
                    .font(.subheadline)
                    .foregroundStyle(NoctaTheme.muted)
            }
        }
    }

    private var downloadCard: some View {
        NoctaCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(NoctaTheme.accent.opacity(0.18))
                            .frame(width: 48, height: 48)
                        Image(systemName: "arrow.down.circle.fill")
                            .font(.title2)
                            .foregroundStyle(NoctaTheme.accent)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Модель русского языка")
                            .font(.headline)
                        Text("≈ 46 МБ • один раз на устройство")
                            .font(.caption)
                            .foregroundStyle(NoctaTheme.muted)
                    }
                }
                if model.isDownloading {
                    ProgressView(value: model.progress)
                        .accentColor(NoctaTheme.accent)
                    HStack {
                        Text("Загрузка модели… \(Int(model.progress * 100))%")
                            .font(.caption)
                            .foregroundStyle(NoctaTheme.muted)
                        Spacer()
                        Button("Отмена") {
                            model.cancelDownload()
                        }
                        .font(.caption.weight(.semibold))
                    }
                } else {
                    Text("Скачай модель один раз, чтобы расшифровывать голосовые сообщения без интернета и без отправки на сервер.")
                        .font(.subheadline)
                        .foregroundStyle(NoctaTheme.muted)
                    Button {
                        showDownloadPrompt = true
                    } label: {
                        Label("Скачать модель (~46 МБ)", systemImage: "arrow.down.circle.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(NoctaTheme.accent))
                            .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var recorderCard: some View {
        NoctaCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Расшифровка")
                        .font(.headline)
                    Spacer()
                    Label("Модель готова", systemImage: "checkmark.circle.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.green)
                }
                Text(transcriber.transcript.isEmpty ? "Нажми «Начать» и говори. Текст появится здесь." : transcriber.transcript)
                    .font(.body)
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.black.opacity(0.22)))
                if !transcriber.transcript.isEmpty {
                    Button {
                        UIPasteboard.general.string = transcriber.transcript
                        copied = true
                    } label: {
                        Label(copied ? "Скопировано" : "Скопировать текст", systemImage: copied ? "checkmark" : "doc.on.doc")
                            .font(.subheadline.weight(.semibold))
                    }
                    .buttonStyle(.bordered)
                }
                Button {
                    if transcriber.isRecording {
                        transcriber.stop()
                    } else {
                        copied = false
                        Task { await transcriber.start(localeIdentifier: "ru-RU") }
                    }
                } label: {
                    Label(
                        transcriber.isRecording ? "Остановить" : "Начать",
                        systemImage: transcriber.isRecording ? "stop.circle.fill" : "mic.circle.fill"
                    )
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(transcriber.isRecording ? NoctaTheme.red : NoctaTheme.accent)
                    )
                    .foregroundStyle(.white)
                }
                .buttonStyle(.plain)
                if transcriber.isRecording {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(NoctaTheme.red)
                            .frame(width: 8, height: 8)
                        Text("Идёт запись с микрофона…")
                            .font(.caption)
                            .foregroundStyle(NoctaTheme.muted)
                    }
                }
                Button("Удалить модель с устройства") {
                    model.removeModel()
                }
                .font(.caption)
                .foregroundStyle(NoctaTheme.muted)
            }
        }
    }

    private var infoCard: some View {
        NoctaCard {
            VStack(alignment: .leading, spacing: 6) {
                Text("Как это работает")
                    .font(.headline)
                Text("Бесплатно для всех пользователей. Русский язык по умолчанию. Расшифровка идёт локально на устройстве, без AI-постобработки и без отправки на сервер.")
                    .font(.caption)
                    .foregroundStyle(NoctaTheme.muted)
            }
        }
    }
}
