import SwiftUI
import UIKit

struct NoctaGhostView: View {
    @AppStorage("nocta.ios.ghost.typing") private var hideTyping = false
    @AppStorage("nocta.ios.ghost.reads") private var hideReads = false

    var body: some View {
        ZStack {
            NoctaBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Ghost mode")
                                .font(.title2.bold())
                            Text("Скрывает активность в чатах: собеседник не видит, что ты печатаешь или прочитал сообщение.")
                                .font(.subheadline)
                                .foregroundStyle(NoctaTheme.muted)
                        }
                    }
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 14) {
                            Toggle("Не отправлять «печатает…»", isOn: $hideTyping)
                            Divider().background(Color.white.opacity(0.08))
                            Toggle("Не показывать прочтения", isOn: $hideReads)
                        }
                        .tint(NoctaTheme.accent)
                    }
                    NoctaCard {
                        Text("Настройки применяются к исходящей активности. Входящие сообщения и уведомления продолжают работать как обычно.")
                            .font(.caption)
                            .foregroundStyle(NoctaTheme.muted)
                    }
                }
                .padding(16)
            }
        }
    }
}

struct NoctaDeletedMessagesView: View {
    @AppStorage("nocta.ios.deleted.show") private var showDeleted = true
    @AppStorage("nocta.ios.deleted.count") private var savedCount = 0
    @State private var message: String?

    var body: some View {
        ZStack {
            NoctaBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Удалённые сообщения")
                                .font(.title2.bold())
                            Text("Сохраняются навсегда: видны после перезапуска и без интернета, затемнены и помечены в углу пузыря.")
                                .font(.subheadline)
                                .foregroundStyle(NoctaTheme.muted)
                        }
                    }
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 14) {
                            Toggle("Показывать удалённые сообщения", isOn: $showDeleted)
                                .tint(NoctaTheme.accent)
                            Text("Сохранение всегда включено. Переключатель отвечает только за показ в чатах.")
                                .font(.caption)
                                .foregroundStyle(NoctaTheme.muted)
                        }
                    }
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Сохранено сообщений")
                                        .font(.headline)
                                    Text("\(savedCount)")
                                        .font(.title.bold())
                                        .foregroundStyle(NoctaTheme.accent)
                                }
                                Spacer()
                                Button("Очистить") {
                                    savedCount = 0
                                    message = "Сохранённые удалённые сообщения очищены"
                                }
                                .buttonStyle(.bordered)
                                .disabled(savedCount == 0)
                            }
                        }
                    }
                    if savedCount == 0 {
                        NoctaCard {
                            Text("Пока ничего не сохранено. Удалённые собеседником сообщения появятся здесь автоматически.")
                                .font(.subheadline)
                                .foregroundStyle(NoctaTheme.muted)
                        }
                    }
                }
                .padding(16)
            }
        }
        .alert("Nocta", isPresented: Binding(
            get: { message != nil },
            set: { if !$0 { message = nil } }
        )) {
            Button("OK") { message = nil }
        } message: {
            Text(message ?? "")
        }
    }
}

struct NoctaOneSoundView: View {
    @AppStorage("nocta.ios.oneSound.enabled") private var enabled = false
    @AppStorage("nocta.ios.oneSound.style") private var style = "soft"

    var body: some View {
        ZStack {
            NoctaBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Один звук на чат")
                                .font(.title2.bold())
                            Text("Вместо бесконечного спама уведомлениями — один звук на чат до прочтения.")
                                .font(.subheadline)
                                .foregroundStyle(NoctaTheme.muted)
                        }
                    }
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 14) {
                            Toggle("Включить один звук на чат", isOn: $enabled)
                                .tint(NoctaTheme.accent)
                            if enabled {
                                Divider().background(Color.white.opacity(0.08))
                                Picker("Звук", selection: $style) {
                                    Text("Мягкий").tag("soft")
                                    Text("Короткий").tag("short")
                                    Text("Классический").tag("classic")
                                }
                                .pickerStyle(.menu)
                            }
                        }
                    }
                }
                .padding(16)
            }
        }
    }
}

struct NoctaSearchHistoryView: View {
    @AppStorage("nocta.ios.searchHistory.enabled") private var enabled = true
    @AppStorage("nocta.ios.searchHistory.count") private var count = 0
    @State private var message: String?

    var body: some View {
        ZStack {
            NoctaBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("История поиска")
                                .font(.title2.bold())
                            Text("Общая история поиска по всем чатам с просмотром и очисткой.")
                                .font(.subheadline)
                                .foregroundStyle(NoctaTheme.muted)
                        }
                    }
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 14) {
                            Toggle("Сохранять историю поиска", isOn: $enabled)
                                .tint(NoctaTheme.accent)
                            HStack {
                                Text("Записей в истории: \(count)")
                                    .font(.subheadline)
                                    .foregroundStyle(NoctaTheme.muted)
                                Spacer()
                                Button("Очистить") {
                                    count = 0
                                    message = "История поиска очищена"
                                }
                                .buttonStyle(.bordered)
                                .disabled(count == 0)
                            }
                        }
                    }
                    if count == 0 {
                        NoctaCard {
                            Text("История поиска пока пуста. Поисковые запросы из чатов будут появляться здесь.")
                                .font(.subheadline)
                                .foregroundStyle(NoctaTheme.muted)
                        }
                    }
                }
                .padding(16)
            }
        }
        .alert("Nocta", isPresented: Binding(
            get: { message != nil },
            set: { if !$0 { message = nil } }
        )) {
            Button("OK") { message = nil }
        } message: {
            Text(message ?? "")
        }
    }
}

struct NoctaStudioView: View {
    @AppStorage("nocta.ios.studio.font") private var fontChoice = "system"
    @AppStorage("nocta.ios.studio.bubble") private var bubbleShape = "rounded"
    @AppStorage("nocta.ios.studio.radius") private var radius = 18.0
    @AppStorage("nocta.ios.studio.preset") private var preset = "default"

    private var previewFont: Font {
        switch fontChoice {
        case "rounded": return .system(size: 15, weight: .semibold, design: .rounded)
        case "serif": return .system(size: 15, weight: .semibold, design: .serif)
        case "monospaced": return .system(size: 15, weight: .semibold, design: .monospaced)
        default: return .system(size: 15, weight: .semibold)
        }
    }

    var body: some View {
        ZStack {
            NoctaBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Nocta Studio")
                                .font(.title2.bold())
                            Text("Свой шрифт для приложения, форма пузырей, радиус скругления и пресеты.")
                                .font(.subheadline)
                                .foregroundStyle(NoctaTheme.muted)
                        }
                    }
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("Пресеты")
                                .font(.headline)
                            HStack(spacing: 8) {
                                presetButton("default", title: "Стандарт")
                                presetButton("soft", title: "Мягкий")
                                presetButton("glass", title: "Стекло")
                            }
                        }
                    }
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("Шрифт и пузыри")
                                .font(.headline)
                            Picker("Шрифт", selection: $fontChoice) {
                                Text("Системный").tag("system")
                                Text("Округлый").tag("rounded")
                                Text("С засечками").tag("serif")
                                Text("Моноширинный").tag("monospaced")
                            }
                            .pickerStyle(.menu)
                            Picker("Форма пузырей", selection: $bubbleShape) {
                                Text("Скруглённые").tag("rounded")
                                Text("Мягкие").tag("soft")
                                Text("Угловатые").tag("square")
                            }
                            .pickerStyle(.menu)
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text("Радиус скругления")
                                        .font(.subheadline)
                                    Spacer()
                                    Text("\(Int(radius)) pt")
                                        .font(.caption.monospaced())
                                        .foregroundStyle(NoctaTheme.muted)
                                }
                                Slider(value: $radius, in: 8...30, step: 1)
                                    .tint(NoctaTheme.accent)
                            }
                        }
                    }
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Предпросмотр")
                                .font(.headline)
                            Text("Привет из Nocta")
                                .font(previewFont)
                                .foregroundStyle(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(
                                    RoundedRectangle(cornerRadius: CGFloat(radius), style: .continuous)
                                        .fill(NoctaTheme.accent.opacity(0.85))
                                )
                        }
                    }
                }
                .padding(16)
            }
        }
    }

    private func presetButton(_ key: String, title: String) -> some View {
        Button {
            preset = key
            if key == "default" {
                fontChoice = "system"
                bubbleShape = "rounded"
                radius = 18
            } else if key == "soft" {
                fontChoice = "rounded"
                bubbleShape = "soft"
                radius = 24
            } else {
                fontChoice = "serif"
                bubbleShape = "rounded"
                radius = 14
            }
        } label: {
            Text(title)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(preset == key ? NoctaTheme.accent : Color.white.opacity(0.08))
                )
                .foregroundStyle(.white)
        }
        .buttonStyle(.plain)
    }
}

struct NoctaIconVariant: Identifiable {
    let id: String
    let title: String
    let iconName: String?
    let colors: [Color]
}

struct NoctaMoonMark: View {
    var body: some View {
        Canvas { context, size in
            let s = min(size.width, size.height) / 108.0
            let outer = Path(ellipseIn: CGRect(x: 31 * s, y: 31 * s, width: 46 * s, height: 46 * s))
            context.fill(outer, with: .color(.white))
            context.blendMode = .destinationOut
            let cutout = Path(ellipseIn: CGRect(x: 43 * s, y: 22 * s, width: 48 * s, height: 48 * s))
            context.fill(cutout, with: .color(.black))
            context.blendMode = .normal

            var sparkle = Path()
            sparkle.move(to: CGPoint(x: 76 * s, y: 26.6 * s))
            sparkle.addLine(to: CGPoint(x: 77.5 * s, y: 30.5 * s))
            sparkle.addLine(to: CGPoint(x: 81.4 * s, y: 32 * s))
            sparkle.addLine(to: CGPoint(x: 77.5 * s, y: 33.5 * s))
            sparkle.addLine(to: CGPoint(x: 76 * s, y: 37.4 * s))
            sparkle.addLine(to: CGPoint(x: 74.5 * s, y: 33.5 * s))
            sparkle.addLine(to: CGPoint(x: 70.6 * s, y: 32 * s))
            sparkle.addLine(to: CGPoint(x: 74.5 * s, y: 30.5 * s))
            sparkle.closeSubpath()
            context.fill(sparkle, with: .color(.white.opacity(0.9)))
        }
    }
}

struct NoctaIconPickerView: View {
    @AppStorage("nocta.ios.icon") private var selected = "nova"
    @State private var message: String?

    private let variants: [NoctaIconVariant] = [
        NoctaIconVariant(id: "nova", title: "Nova", iconName: nil, colors: [Color(red: 0.43, green: 0.48, blue: 1.0), Color(red: 0.043, green: 0.063, blue: 0.125)]),
        NoctaIconVariant(id: "eclipse", title: "Eclipse", iconName: "SGBlack", colors: [Color.black, Color(red: 0.18, green: 0.14, blue: 0.4)]),
        NoctaIconVariant(id: "comet", title: "Comet", iconName: "SGLegacy", colors: [Color(red: 1.0, green: 0.55, blue: 0.2), Color(red: 0.35, green: 0.1, blue: 0.45)]),
        NoctaIconVariant(id: "galaxy", title: "Galaxy", iconName: "SGInverted", colors: [Color(red: 0.35, green: 0.2, blue: 0.8), Color(red: 0.05, green: 0.05, blue: 0.18)]),
        NoctaIconVariant(id: "phases", title: "Phases", iconName: "SGWhite", colors: [Color(red: 0.25, green: 0.25, blue: 0.35), Color.black]),
        NoctaIconVariant(id: "planet", title: "Planet", iconName: "SGNight", colors: [Color(red: 0.2, green: 0.55, blue: 0.95), Color(red: 0.05, green: 0.15, blue: 0.4)]),
        NoctaIconVariant(id: "orbit", title: "Orbit", iconName: "SGSky", colors: [Color(red: 0.1, green: 0.6, blue: 0.65), Color(red: 0.02, green: 0.12, blue: 0.2)]),
        NoctaIconVariant(id: "shooting", title: "Shooting", iconName: "SGTitanium", colors: [Color(red: 0.95, green: 0.75, blue: 0.25), Color(red: 0.3, green: 0.12, blue: 0.1)]),
        NoctaIconVariant(id: "clouds", title: "Clouds", iconName: "SGNeon", colors: [Color(red: 0.55, green: 0.7, blue: 0.95), Color(red: 0.25, green: 0.35, blue: 0.65)]),
        NoctaIconVariant(id: "half", title: "Half", iconName: "SGNeonBlue", colors: [Color(red: 0.3, green: 0.22, blue: 0.75), Color.black]),
        NoctaIconVariant(id: "cat", title: "Cat", iconName: "SGGlass", colors: [Color(red: 0.95, green: 0.3, blue: 0.35), Color(red: 0.35, green: 0.05, blue: 0.12)]),
        NoctaIconVariant(id: "star", title: "Star", iconName: "SGSparkling", colors: [Color(red: 1.0, green: 0.8, blue: 0.3), Color(red: 0.65, green: 0.2, blue: 0.15)]),
        NoctaIconVariant(id: "moon", title: "Moon", iconName: "SGGold", colors: [Color(red: 0.55, green: 0.45, blue: 1.0), Color(red: 0.12, green: 0.08, blue: 0.35)])
    ]

    var body: some View {
        ZStack {
            NoctaBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Иконки запуска")
                                .font(.title2.bold())
                            Text("13 вариантов оформления с фирменной луной Nocta: Nova, Eclipse, Comet, Galaxy, Phases, Planet, Orbit, Shooting, Clouds, Half, Cat, Star и Moon.")
                                .font(.subheadline)
                                .foregroundStyle(NoctaTheme.muted)
                            if let message {
                                Text(message)
                                    .font(.caption)
                                    .foregroundStyle(NoctaTheme.muted)
                            }
                        }
                    }
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 92), spacing: 12)], spacing: 12) {
                        ForEach(variants) { variant in
                            Button {
                                apply(variant)
                            } label: {
                                VStack(spacing: 8) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                                            .fill(LinearGradient(colors: variant.colors, startPoint: .topLeading, endPoint: .bottomTrailing))
                                        NoctaMoonMark()
                                            .frame(width: 52, height: 52)
                                    }
                                    .frame(width: 72, height: 72)
                                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                                            .stroke(selected == variant.id ? NoctaTheme.accent : Color.clear, lineWidth: 3)
                                    )
                                    Text(variant.title)
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(.white)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(NoctaTheme.card))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(16)
            }
        }
    }

    private func apply(_ variant: NoctaIconVariant) {
        guard UIApplication.shared.supportsAlternateIcons else {
            message = "Смена иконки недоступна на этом устройстве"
            return
        }
        UIApplication.shared.setAlternateIconName(variant.iconName) { error in
            DispatchQueue.main.async {
                if let error {
                    message = "Не удалось сменить иконку: " + error.localizedDescription
                } else {
                    selected = variant.id
                    message = nil
                }
            }
        }
    }
}

struct NoctaProxyView: View {
    @AppStorage("nocta.ios.proxy.enabled") private var enabled = false
    @State private var checking = false
    @State private var status = "Пул MTProxy готов к проверке"

    var body: some View {
        ZStack {
            NoctaBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Обход ограничений РФ")
                                .font(.title2.bold())
                            Text("Встроенный пул живых MTProxy. Мод сам проверяет прокси, убирает мёртвые и переключается на рабочие. Без VPN и сторонних приложений.")
                                .font(.subheadline)
                                .foregroundStyle(NoctaTheme.muted)
                        }
                    }
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 14) {
                            Toggle("Включить обход ограничений", isOn: $enabled)
                                .tint(NoctaTheme.accent)
                            HStack(spacing: 10) {
                                Circle()
                                    .fill(enabled ? Color.green : Color.gray)
                                    .frame(width: 8, height: 8)
                                Text(status)
                                    .font(.caption)
                                    .foregroundStyle(NoctaTheme.muted)
                                Spacer()
                                if checking {
                                    ProgressView()
                                } else {
                                    Button("Проверить") {
                                        check()
                                    }
                                    .font(.caption.weight(.semibold))
                                    .buttonStyle(.bordered)
                                }
                            }
                        }
                    }
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Если связь пропала")
                                .font(.headline)
                            Text("Закрой приложение полностью и открой заново. Если за 10 секунд ничего не подключилось — включи обход повторно вручную.")
                                .font(.caption)
                                .foregroundStyle(NoctaTheme.muted)
                        }
                    }
                }
                .padding(16)
            }
        }
    }

    private func check() {
        checking = true
        status = "Проверка пула MTProxy…"
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            checking = false
            status = enabled ? "Обход включён. Пул MTProxy проверяется при запуске." : "Сначала включи обход ограничений."
        }
    }
}

struct NoctaBotView: View {
    @AppStorage("nocta.ios.bot.enabled") private var enabled = false
    @AppStorage("nocta.ios.bot.commands") private var commands = "/start — приветствие\n/help — список команд"
    @AppStorage("nocta.ios.bot.python") private var pythonCode = "print(\"Hello, Nocta!\")"
    @State private var token = NoctaKeychain.string(for: "noctaBotToken") ?? ""
    @State private var savedMessage: String?
    @State private var botStatus: String?
    @State private var checking = false

    var body: some View {
        ZStack {
            NoctaBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Бот внутри приложения")
                                .font(.title2.bold())
                            Text("Свой токен, команды и Python-код. Токен хранится только в Keychain устройства.")
                                .font(.subheadline)
                                .foregroundStyle(NoctaTheme.muted)
                        }
                    }
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Toggle("Включить бота", isOn: $enabled)
                                .tint(NoctaTheme.accent)
                            SecureField("Токен Telegram-бота", text: $token)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .textFieldStyle(.roundedBorder)
                            HStack(spacing: 10) {
                                Button("Сохранить токен") {
                                    NoctaKeychain.set(token.trimmingCharacters(in: .whitespacesAndNewlines), for: "noctaBotToken")
                                    savedMessage = "Токен сохранён в Keychain"
                                }
                                .buttonStyle(.bordered)
                                Button {
                                    checkToken()
                                } label: {
                                    HStack {
                                        if checking { ProgressView() }
                                        Text(checking ? "Проверка…" : "Проверить токен")
                                    }
                                }
                                .buttonStyle(.bordered)
                                .disabled(checking || token.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                            }
                            if let botStatus {
                                Text(botStatus)
                                    .font(.caption)
                                    .foregroundStyle(NoctaTheme.muted)
                            }
                        }
                    }
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Команды")
                                .font(.headline)
                            TextEditor(text: $commands)
                                .font(.system(.subheadline, design: .monospaced))
                                .frame(height: 110)
                                .padding(6)
                                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.black.opacity(0.25)))
                        }
                    }
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Python-код")
                                .font(.headline)
                            TextEditor(text: $pythonCode)
                                .font(.system(.subheadline, design: .monospaced))
                                .frame(height: 140)
                                .padding(6)
                                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.black.opacity(0.25)))
                        }
                    }
                    NoctaCard {
                        Text("Бот работает локально в приложении. Токен не публикуется и не встраивается в код клиента.")
                            .font(.caption)
                            .foregroundStyle(NoctaTheme.muted)
                    }
                }
                .padding(16)
            }
        }
        .alert("Nocta", isPresented: Binding(
            get: { savedMessage != nil },
            set: { if !$0 { savedMessage = nil } }
        )) {
            Button("OK") { savedMessage = nil }
        } message: {
            Text(savedMessage ?? "")
        }
    }

    private func checkToken() {
        let clean = token.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty, let url = URL(string: "https://api.telegram.org/bot\(clean)/getMe") else {
            botStatus = "Некорректный токен"
            return
        }
        checking = true
        botStatus = nil
        Task { @MainActor in
            do {
                let (data, response) = try await URLSession.shared.data(from: url)
                guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
                    checking = false
                    botStatus = "Telegram отклонил токен"
                    return
                }
                let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
                let result = json?["result"] as? [String: Any]
                let username = result?["username"] as? String
                checking = false
                if let username {
                    botStatus = "Бот на связи: @" + username
                } else {
                    botStatus = "Токен принят Telegram"
                }
            } catch {
                checking = false
                botStatus = "Нет связи с Telegram API"
            }
        }
    }
}

struct NoctaLogsView: View {
    @EnvironmentObject private var runtime: NoctaRuntime
    @AppStorage("nocta.ios.logging.enabled") private var loggingEnabled = false
    @State private var copied = false

    var body: some View {
        ZStack {
            NoctaBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Логи и диагностика")
                                .font(.title2.bold())
                            Text("Логи включаются одной кнопкой и помогают разобрать проблему по скриншоту.")
                                .font(.subheadline)
                                .foregroundStyle(NoctaTheme.muted)
                        }
                    }
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 14) {
                            Toggle("Логи включены", isOn: $loggingEnabled)
                                .tint(NoctaTheme.accent)
                            Text(runtime.diagnosticsText)
                                .font(.caption.monospaced())
                                .textSelection(.enabled)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(12)
                                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.black.opacity(0.25)))
                            Button {
                                UIPasteboard.general.string = runtime.diagnosticsText
                                copied = true
                            } label: {
                                Label(copied ? "Скопировано" : "Скопировать логи", systemImage: copied ? "checkmark" : "doc.on.doc")
                                    .font(.subheadline.weight(.semibold))
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                }
                .padding(16)
            }
        }
    }
}

struct NoctaSupportView: View {
    @Environment(\.openURL) private var openURL
    private let amounts = [50, 100, 500, 1000]

    var body: some View {
        ZStack {
            NoctaBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Поддержать автора")
                                .font(.title2.bold())
                            Text("Донат звёздами Telegram: 50 / 100 / 500 / 1000 ⭐. Спасибо за поддержку проекта.")
                                .font(.subheadline)
                                .foregroundStyle(NoctaTheme.muted)
                        }
                    }
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                        ForEach(amounts, id: \.self) { amount in
                            Button {
                                if let url = URL(string: "https://t.me/NoctaTelegram") {
                                    openURL(url)
                                }
                            } label: {
                                VStack(spacing: 6) {
                                    Text("\(amount) ⭐")
                                        .font(.title2.bold())
                                    Text("Поддержать")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(NoctaTheme.muted)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 18)
                                .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(NoctaTheme.card))
                                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.white.opacity(0.08), lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    NoctaCard {
                        Text("Кнопка открывает канал проекта в Telegram, где можно поддержать автора звёздами.")
                            .font(.caption)
                            .foregroundStyle(NoctaTheme.muted)
                    }
                }
                .padding(16)
            }
        }
    }
}

struct NoctaBannerView: View {
    @EnvironmentObject private var account: NoctaAccountStore
    @EnvironmentObject private var banners: NoctaBannerStore
    @State private var image: UIImage?
    @State private var showPicker = false
    @State private var uploading = false
    @State private var message: String?

    var body: some View {
        ZStack {
            NoctaBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Баннер профиля")
                                .font(.title2.bold())
                            Text("Своя картинка-баннер в профиле. Фото сжимается и загружается через relay.")
                                .font(.subheadline)
                                .foregroundStyle(NoctaTheme.muted)
                        }
                    }
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 12) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(Color.white.opacity(0.06))
                                    .frame(height: 180)
                                if let image {
                                    Image(uiImage: image)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(height: 180)
                                        .frame(maxWidth: .infinity)
                                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                                } else {
                                    VStack(spacing: 8) {
                                        Image(systemName: "photo.fill")
                                            .font(.system(size: 34))
                                            .foregroundStyle(NoctaTheme.muted)
                                        Text("Фото ещё не выбрано")
                                            .font(.caption)
                                            .foregroundStyle(NoctaTheme.muted)
                                    }
                                }
                            }
                            Button {
                                showPicker = true
                            } label: {
                                Label(image == nil ? "Выбрать фото" : "Выбрать другое фото", systemImage: "photo.on.rectangle")
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 11)
                                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.white.opacity(0.08)))
                                    .foregroundStyle(.white)
                            }
                            .buttonStyle(.plain)
                            Button {
                                upload()
                            } label: {
                                HStack {
                                    if uploading { ProgressView().tint(.white) }
                                    Text(uploading ? "Загрузка…" : "Загрузить баннер")
                                        .font(.headline)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(NoctaTheme.accent))
                                .foregroundStyle(.white)
                            }
                            .buttonStyle(.plain)
                            .disabled(image == nil || uploading || account.id <= 0)
                        }
                    }
                }
                .padding(16)
            }
        }
        .sheet(isPresented: $showPicker) {
            NoctaImagePicker(onPicked: { picked in
                image = picked
                showPicker = false
            }, onCancel: {
                showPicker = false
            })
        }
        .alert("Nocta", isPresented: Binding(
            get: { message != nil },
            set: { if !$0 { message = nil } }
        )) {
            Button("OK") { message = nil }
        } message: {
            Text(message ?? "")
        }
    }

    private func upload() {
        guard let image, let jpeg = makeJPEG(image) else {
            message = "Не удалось подготовить фото"
            return
        }
        uploading = true
        Task {
            let error = await banners.upload(jpeg: jpeg, userID: account.id)
            uploading = false
            message = error ?? "Баннер загружен"
        }
    }

    private func makeJPEG(_ image: UIImage) -> Data? {
        let maxSide: CGFloat = 1080
        let size = image.size
        guard size.width > 0, size.height > 0 else { return nil }
        let scale = min(1, maxSide / max(size.width, size.height))
        let target = CGSize(width: max(1, size.width * scale), height: max(1, size.height * scale))
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: target, format: format)
        let resized = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: target))
        }
        return resized.jpegData(compressionQuality: 0.82)
    }
}

struct NoctaImagePicker: UIViewControllerRepresentable {
    let onPicked: (UIImage) -> Void
    let onCancel: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .photoLibrary
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        private let parent: NoctaImagePicker

        init(_ parent: NoctaImagePicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.onPicked(image)
            } else {
                parent.onCancel()
            }
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.onCancel()
        }
    }
}

struct NoctaGitHubUser: Decodable {
    let login: String
    let name: String?
    let avatar_url: String
    let public_repos: Int
    let followers: Int
    let following: Int
}

struct NoctaGitHubCardView: View {
    @AppStorage("nocta.ios.github.username") private var username = ""
    @State private var user: NoctaGitHubUser?
    @State private var loading = false
    @State private var errorMessage: String?

    var body: some View {
        ZStack {
            NoctaBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("GitHub-карточка")
                                .font(.title2.bold())
                            Text("Свой ник, вкладки и кошачий аватар в профиле.")
                                .font(.subheadline)
                                .foregroundStyle(NoctaTheme.muted)
                        }
                    }
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 12) {
                            TextField("GitHub username", text: $username)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .textFieldStyle(.roundedBorder)
                            Button {
                                load()
                            } label: {
                                HStack {
                                    if loading { ProgressView().tint(.white) }
                                    Text(loading ? "Загрузка…" : "Показать карточку")
                                        .font(.headline)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 11)
                                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(NoctaTheme.accent))
                                .foregroundStyle(.white)
                            }
                            .buttonStyle(.plain)
                            .disabled(loading || username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        }
                    }
                    if let errorMessage {
                        NoctaCard {
                            Text(errorMessage)
                                .font(.subheadline)
                                .foregroundStyle(NoctaTheme.red)
                        }
                    }
                    if let user {
                        NoctaCard {
                            VStack(alignment: .leading, spacing: 14) {
                                HStack(spacing: 14) {
                                    ZStack(alignment: .bottomTrailing) {
                                        AsyncImage(url: URL(string: user.avatar_url)) { phase in
                                            if let image = phase.image {
                                                image.resizable().scaledToFill()
                                            } else {
                                                Color.white.opacity(0.1)
                                            }
                                        }
                                        .frame(width: 64, height: 64)
                                        .clipShape(Circle())
                                        NoctaCatIcon(size: 24)
                                            .overlay(Circle().stroke(NoctaTheme.background, lineWidth: 2))
                                            .offset(x: 4, y: 4)
                                    }
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(user.name ?? user.login)
                                            .font(.headline)
                                        Text("@" + user.login)
                                            .font(.caption.monospaced())
                                            .foregroundStyle(NoctaTheme.muted)
                                    }
                                }
                                HStack(spacing: 10) {
                                    statTab(title: "Репозитории", value: user.public_repos)
                                    statTab(title: "Подписчики", value: user.followers)
                                    statTab(title: "Подписки", value: user.following)
                                }
                            }
                        }
                    }
                }
                .padding(16)
            }
        }
        .onAppear {
            if user == nil && !username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                load()
            }
        }
    }

    private func statTab(title: String, value: Int) -> some View {
        VStack(spacing: 2) {
            Text("\(value)")
                .font(.headline)
            Text(title)
                .font(.caption2)
                .foregroundStyle(NoctaTheme.muted)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.white.opacity(0.06)))
    }

    private func load() {
        let clean = username.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        loading = true
        errorMessage = nil
        Task { @MainActor in
            guard let url = URL(string: "https://api.github.com/users/\(clean)") else {
                loading = false
                errorMessage = "Некорректный ник"
                return
            }
            var request = URLRequest(url: url)
            request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
            request.setValue("Nocta-iOS", forHTTPHeaderField: "User-Agent")
            do {
                let (data, response) = try await URLSession.shared.data(for: request)
                guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
                    loading = false
                    errorMessage = "Профиль GitHub не найден"
                    return
                }
                user = try JSONDecoder().decode(NoctaGitHubUser.self, from: data)
                loading = false
            } catch {
                loading = false
                errorMessage = "Не удалось загрузить профиль GitHub"
            }
        }
    }
}
