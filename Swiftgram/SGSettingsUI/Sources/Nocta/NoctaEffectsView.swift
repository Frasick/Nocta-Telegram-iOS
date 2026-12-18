import SwiftUI

struct NoctaEffectsView: View {
    @AppStorage("nocta.ios.effects.round") private var roundEffects = true
    @AppStorage("nocta.ios.effects.music") private var profileMusic = false
    @AppStorage("nocta.ios.effects.soundpad") private var soundpad = false
    @AppStorage("nocta.ios.effects.videoEffects") private var videoEffects = true

    private let effects = ["💥", "🎉", "❤️", "🔥", "✨", "🤙", "😂", "💩", "❄️", "🎆"]

    var body: some View {
        ZStack {
            NoctaBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    NoctaCard {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Эффекты и Soundpad")
                                .font(.title2.bold())
                            Text("Кружки с эффектами, музыка в профиле и локальные звуки для быстрых вставок.")
                                .font(.subheadline)
                                .foregroundStyle(NoctaTheme.muted)
                        }
                    }

                    NoctaCard {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("Оформление")
                                .font(.headline)
                            Toggle("Круглые эффекты", isOn: $roundEffects)
                            Toggle("Эффекты для кружков", isOn: $videoEffects)
                            Toggle("Музыка в профиле", isOn: $profileMusic)
                            Toggle("Soundpad", isOn: $soundpad)
                        }
                        .accentColor(NoctaTheme.accent)
                    }

                    NoctaCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("10 эффектов для кружков")
                                .font(.headline)
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 5), spacing: 10) {
                                ForEach(effects, id: \.self) { effect in
                                    Text(effect)
                                        .font(.system(size: 28))
                                        .frame(maxWidth: .infinity, minHeight: 54)
                                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.white.opacity(0.07)))
                                }
                            }
                            Text("Меню эффектов открывается кнопкой ✨ во время записи кружка. Эффект попадает прямо в видео, камера остаётся видимой.")
                                .font(.caption)
                                .foregroundStyle(NoctaTheme.muted)
                        }
                    }

                    NoctaCard {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Музыка к кружку")
                                .font(.headline)
                            Text("Свой трек поверх видеосообщения. Включи «Музыка в профиле» и выбери трек при записи.")
                                .font(.subheadline)
                                .foregroundStyle(NoctaTheme.muted)
                        }
                    }

                    ZStack {
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .fill(
                                RadialGradient(
                                    colors: [NoctaTheme.accent.opacity(0.75), NoctaTheme.background],
                                    center: .center,
                                    startRadius: 4,
                                    endRadius: 180
                                )
                            )
                            .frame(height: 170)
                        Image(systemName: "moon.stars.fill")
                            .font(.system(size: 64))
                            .foregroundStyle(NoctaTheme.gold)
                    }
                }
                .padding(16)
            }
        }
    }
}
