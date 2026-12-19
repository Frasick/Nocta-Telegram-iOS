import AccountContext
import Combine
import SwiftUI
import UIKit

enum NoctaPage: String, Identifiable {
    case gifts
    case badges
    case transcription
    case ghost
    case deletedMessages
    case oneSound
    case searchHistory
    case proxy
    case studio
    case icons
    case effects
    case bot
    case logs
    case support
    case banner
    case github

    var id: String { rawValue }

    var title: String {
        switch self {
        case .gifts: return "Подарки"
        case .badges: return "Бейджи"
        case .transcription: return "Транскрипция"
        case .ghost: return "Ghost mode"
        case .deletedMessages: return "Удалённые сообщения"
        case .oneSound: return "Один звук на чат"
        case .searchHistory: return "История поиска"
        case .proxy: return "Обход ограничений РФ"
        case .studio: return "Nocta Studio"
        case .icons: return "Иконки запуска"
        case .effects: return "Эффекты и Soundpad"
        case .bot: return "Бот внутри приложения"
        case .logs: return "Логи и диагностика"
        case .support: return "Поддержать автора"
        case .banner: return "Баннер профиля"
        case .github: return "GitHub-карточка"
        }
    }
}

struct NoctaRootView: View {
    let context: AccountContext

    @StateObject private var runtime: NoctaRuntime
    @StateObject private var accounts: NoctaAccountsModel
    @State private var page: NoctaPage?

    init(context: AccountContext) {
        self.context = context
        _runtime = StateObject(wrappedValue: NoctaRuntime())
        _accounts = StateObject(wrappedValue: NoctaAccountsModel(context: context))
    }

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "13.2.1"
    }

    var body: some View {
        ZStack {
            NoctaBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    headerCard
                    accountCard

                    sectionTitle("Основное")
                    NoctaMenuRow(icon: "eye.slash.fill", tint: NoctaTheme.accent, title: "Ghost mode", subtitle: "Скрыть печать и прочтения") {
                        page = .ghost
                    }
                    NoctaMenuRow(icon: "trash.fill", tint: NoctaTheme.red, title: "Удалённые сообщения", subtitle: "Сохраняются навсегда, видны после перезапуска") {
                        page = .deletedMessages
                    }
                    NoctaMenuRow(icon: "speaker.wave.2.fill", tint: NoctaTheme.gold, title: "Один звук на чат", subtitle: "Без спама уведомлениями") {
                        page = .oneSound
                    }
                    NoctaMenuRow(icon: "magnifyingglass", tint: NoctaTheme.accent, title: "История поиска", subtitle: "Общая по всем чатам, с просмотром и очисткой") {
                        page = .searchHistory
                    }
                    NoctaMenuRow(icon: "waveform", tint: Color.green, title: "Локальная транскрипция", subtitle: "Бесплатно • русский по умолчанию • модель ~46 МБ") {
                        page = .transcription
                    }
                    NoctaMenuRow(icon: "shield.fill", tint: NoctaTheme.accent, title: "Обход ограничений РФ", subtitle: "Пул живых MTProxy без VPN и сторонних приложений") {
                        page = .proxy
                    }

                    sectionTitle("Контент и оформление")
                    NoctaMenuRow(icon: "gift.fill", tint: Color(red: 1.0, green: 0.45, blue: 0.65), title: "Подарки", subtitle: "Каталог из 30 подарков с настоящими картинками") {
                        page = .gifts
                    }
                    NoctaMenuRow(icon: "rosette", tint: NoctaTheme.gold, title: "Бейджи", subtitle: "Плашки CREATOR и VIP рядом с ником") {
                        page = .badges
                    }
                    NoctaMenuRow(icon: "photo.fill", tint: NoctaTheme.accent, title: "Баннер профиля", subtitle: "Своя картинка-баннер в профиле") {
                        page = .banner
                    }
                    NoctaMenuRow(icon: "sparkles", tint: NoctaTheme.gold, title: "Эффекты и Soundpad", subtitle: "10 эффектов для кружков, музыка и звуки") {
                        page = .effects
                    }
                    NoctaMenuRow(icon: "paintbrush.fill", tint: NoctaTheme.accent, title: "Nocta Studio", subtitle: "Шрифт, форма пузырей, радиус и пресеты") {
                        page = .studio
                    }
                    NoctaMenuRow(icon: "app.badge.fill", tint: Color(red: 1.0, green: 0.55, blue: 0.35), title: "Иконки запуска", subtitle: "13 вариантов оформления") {
                        page = .icons
                    }

                    sectionTitle("Инструменты")
                    NoctaMenuRow(icon: "chevron.left.slash.chevron.right", tint: NoctaTheme.accent, title: "GitHub-карточка", subtitle: "Свой ник, вкладки и кошачий аватар") {
                        page = .github
                    }
                    NoctaMenuRow(icon: "cpu", tint: NoctaTheme.gold, title: "Бот внутри приложения", subtitle: "Свой токен, команды и Python-код") {
                        page = .bot
                    }
                    NoctaMenuRow(icon: "doc.text.fill", tint: NoctaTheme.muted, title: "Логи и диагностика", subtitle: "Включаются одной кнопкой, удобно для issues") {
                        page = .logs
                    }
                    NoctaMenuRow(icon: "star.fill", tint: NoctaTheme.gold, title: "Поддержать автора", subtitle: "Звёзды Telegram: 50 / 100 / 500 / 1000") {
                        page = .support
                    }

                    sectionTitle("Ссылки")
                    linksCard

                    Text("Nocta для Telegram iOS • версия " + appVersion)
                        .font(.caption2)
                        .foregroundStyle(NoctaTheme.muted.opacity(0.75))
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 4)
                }
                .padding(16)
                .padding(.bottom, 24)
            }
        }
        .onAppear {
            runtime.start()
            accounts.start()
            runtime.applyProfile(accounts.profile)
        }
        .onReceive(accounts.$profile) { profile in
            runtime.applyProfile(profile)
        }
        .sheet(item: $page) { page in
            NoctaSheetContainer(title: page.title, onClose: {
                self.page = nil
            }) {
                pageContent(page)
            }
            .environmentObject(runtime)
            .environmentObject(runtime.account)
            .environmentObject(runtime.gifts)
            .environmentObject(runtime.badges)
            .environmentObject(runtime.banners)
        }
        .alert("Аккаунт", isPresented: Binding(
            get: { accounts.switchedMessage != nil },
            set: { if !$0 { accounts.clearMessage() } }
        )) {
            Button("OK") { accounts.clearMessage() }
        } message: {
            Text(accounts.switchedMessage ?? "")
        }
    }

    @ViewBuilder
    private func pageContent(_ page: NoctaPage) -> some View {
        switch page {
        case .gifts:
            NoctaGiftsView()
        case .badges:
            NoctaBadgesView()
        case .transcription:
            NoctaTranscriptionView()
        case .ghost:
            NoctaGhostView()
        case .deletedMessages:
            NoctaDeletedMessagesView()
        case .oneSound:
            NoctaOneSoundView()
        case .searchHistory:
            NoctaSearchHistoryView()
        case .proxy:
            NoctaProxyView()
        case .studio:
            NoctaStudioView()
        case .icons:
            NoctaIconPickerView()
        case .effects:
            NoctaEffectsView()
        case .bot:
            NoctaBotView()
        case .logs:
            NoctaLogsView()
        case .support:
            NoctaSupportView()
        case .banner:
            NoctaBannerView()
        case .github:
            NoctaGitHubCardView()
        }
    }

    private var headerCard: some View {
        NoctaCard {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [NoctaTheme.accent, Color(red: 0.24, green: 0.16, blue: 0.5)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 62, height: 62)
                    Image(systemName: "moon.stars.fill")
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundStyle(NoctaTheme.gold)
                }
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text("Nocta")
                            .font(.system(size: 27, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        Text("iOS")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(NoctaTheme.accent)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(Capsule(style: .continuous).fill(NoctaTheme.accent.opacity(0.18)))
                    }
                    Text("Возможности Telegram в одном месте")
                        .font(.subheadline)
                        .foregroundStyle(NoctaTheme.muted)
                    Text("Версия " + appVersion)
                        .font(.caption2)
                        .foregroundStyle(NoctaTheme.muted.opacity(0.8))
                }
            }
        }
    }

    private var accountCard: some View {
        Button {
            accounts.switchToNextAccount()
        } label: {
            HStack(spacing: 12) {
                Group {
                    if let avatar = accounts.profile.avatar {
                        Image(uiImage: avatar)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 48, height: 48)
                            .clipShape(Circle())
                    } else {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [NoctaTheme.accent, NoctaTheme.red],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 48, height: 48)
                            Text(accounts.profile.initials.isEmpty ? "N" : accounts.profile.initials)
                                .font(.headline.bold())
                                .foregroundStyle(.white)
                        }
                    }
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(accounts.profile.title)
                        .font(.headline)
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Text(accountSubtitle)
                        .font(.caption)
                        .foregroundStyle(NoctaTheme.muted)
                        .lineLimit(1)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Image(systemName: "arrow.left.arrow.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(NoctaTheme.accent)
                    if accounts.accounts.count > 1 {
                        Text("\(accounts.accounts.count) акк.")
                            .font(.caption2)
                            .foregroundStyle(NoctaTheme.muted)
                    }
                }
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(NoctaTheme.card))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(NoctaTheme.accent.opacity(0.35), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var accountSubtitle: String {
        let profile = accounts.profile
        let idText = "ID " + String(profile.userID)
        let base: String
        if profile.username.isEmpty {
            base = idText
        } else {
            base = "@" + profile.username + " • " + idText
        }
        if accounts.accounts.count > 1 {
            return base + " • нажми, чтобы переключить"
        }
        return base
    }

    private var linksCard: some View {
        NoctaCard {
            VStack(spacing: 0) {
                Link(destination: NoctaConfig.github) {
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .fill(Color.white.opacity(0.09))
                                .frame(width: 34, height: 34)
                            Image(systemName: "chevron.left.slash.chevron.right")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(.white)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text("GitHub")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.white)
                            Text("Frasick/Nocta")
                                .font(.caption)
                                .foregroundStyle(NoctaTheme.muted)
                        }
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(NoctaTheme.muted)
                    }
                    .padding(.vertical, 10)
                }
                Divider().background(Color.white.opacity(0.08))
                Link(destination: NoctaConfig.telegramChannel) {
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .fill(NoctaTheme.red)
                                .frame(width: 34, height: 34)
                            NoctaCatIcon(size: 34)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Telegram")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.white)
                            Text("@NoctaTelegram")
                                .font(.caption)
                                .foregroundStyle(NoctaTheme.muted)
                        }
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(NoctaTheme.muted)
                    }
                    .padding(.vertical, 10)
                }
            }
        }
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title.uppercased())
            .font(.caption.weight(.semibold))
            .foregroundStyle(NoctaTheme.muted)
            .padding(.leading, 4)
            .padding(.top, 6)
    }
}

struct NoctaMenuRow: View {
    let icon: String
    let tint: Color
    let title: String
    let subtitle: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(tint.opacity(0.16))
                        .frame(width: 42, height: 42)
                    Image(systemName: icon)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(tint)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(NoctaTheme.muted)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(NoctaTheme.muted.opacity(0.7))
            }
            .padding(12)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(NoctaTheme.card))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.white.opacity(0.06), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

struct NoctaSheetContainer<Content: View>: View {
    let title: String
    let onClose: () -> Void
    let content: Content

    init(title: String, onClose: @escaping () -> Void, @ViewBuilder content: () -> Content) {
        self.title = title
        self.onClose = onClose
        self.content = content()
    }

    var body: some View {
        ZStack {
            NoctaBackground()
            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Spacer()
                    Button("Готово", action: onClose)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(NoctaTheme.accent)
                        .buttonStyle(.plain)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.white.opacity(0.04))
                Divider()
                    .background(Color.white.opacity(0.08))
                content
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
}
