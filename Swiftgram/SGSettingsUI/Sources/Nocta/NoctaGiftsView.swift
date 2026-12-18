import SwiftUI

struct NoctaGiftsView: View {
    @EnvironmentObject private var account: NoctaAccountStore
    @EnvironmentObject private var gifts: NoctaGiftStore

    @State private var selectedKind = NoctaGiftCatalog.all.first?.kind ?? "toy_bear"
    @State private var backdrop = "midnight"
    @State private var pattern = "plain"
    @State private var model = "classic"
    @State private var attr = "original"
    @State private var recipient = ""
    @State private var message: String?
    @State private var isSending = false

    private var received: [NoctaGiftRecord] {
        gifts.records(for: account.id).sorted { $0.timestamp > $1.timestamp }
    }

    var body: some View {
        ZStack {
            NoctaBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    receivedSection
                    catalogSection
                    composeSection
                }
                .padding(16)
            }
            .refreshable { await gifts.refresh(force: true) }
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

    private var header: some View {
        NoctaCard {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Подарки Nocta")
                        .font(.title2.bold())
                    Spacer()
                    Button {
                        Task { await gifts.refresh(force: true) }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .frame(width: 34, height: 34)
                            .background(Circle().fill(Color.white.opacity(0.08)))
                    }
                    .buttonStyle(.plain)
                }
                Text("Каталог и общий JSON совместимы с Android-версией. Отправка идёт через ntfy relay.")
                    .font(.subheadline)
                    .foregroundStyle(NoctaTheme.muted)
                HStack(spacing: 14) {
                    Label("\(received.count)", systemImage: "gift")
                    Label("\(gifts.pendingCount()) в очереди", systemImage: "clock")
                }
                .font(.caption.weight(.medium))
                .foregroundStyle(NoctaTheme.muted)
                .padding(.top, 4)
            }
        }
    }

    @ViewBuilder
    private var receivedSection: some View {
        if received.isEmpty {
            NoctaCard {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Мои подарки")
                        .font(.headline)
                    Text("Пока пусто. Подарки появятся после обновления общего файла.")
                        .font(.subheadline)
                        .foregroundStyle(NoctaTheme.muted)
                }
            }
        } else {
            VStack(alignment: .leading, spacing: 10) {
                Text("Мои подарки")
                    .font(.headline)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 10)], spacing: 10) {
                    ForEach(received) { record in
                        if let type = record.type {
                            NoctaGiftCardView(
                                type: type,
                                backdrop: NoctaGiftCatalog.backdrop(record.backdrop),
                                compact: true
                            )
                        }
                    }
                }
            }
        }
    }

    private var catalogSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Каталог")
                .font(.headline)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: 10)], spacing: 10) {
                ForEach(NoctaGiftCatalog.all) { type in
                    Button {
                        selectedKind = type.kind
                    } label: {
                        NoctaGiftCardView(
                            type: type,
                            backdrop: NoctaGiftCatalog.backdrop(backdrop),
                            compact: true
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(selectedKind == type.kind ? NoctaTheme.accent : Color.clear, lineWidth: 2)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var composeSection: some View {
        NoctaCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Отправить")
                    .font(.headline)
                TextField("Telegram ID получателя", text: $recipient)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.roundedBorder)
                HStack {
                    Picker("Фон", selection: $backdrop) {
                        ForEach(NoctaGiftCatalog.backdrops) { item in
                            Text(item.name).tag(item.key)
                        }
                    }
                    .pickerStyle(.menu)
                    Picker("Узор", selection: $pattern) {
                        ForEach(NoctaGiftCatalog.patterns) { item in
                            Text(item.name).tag(item.key)
                        }
                    }
                    .pickerStyle(.menu)
                }
                HStack {
                    Picker("Модель", selection: $model) {
                        ForEach(NoctaGiftCatalog.models) { item in
                            Text(item.name).tag(item.key)
                        }
                    }
                    .pickerStyle(.menu)
                    Picker("Атрибут", selection: $attr) {
                        ForEach(NoctaGiftCatalog.attributes) { item in
                            Text(item.name).tag(item.key)
                        }
                    }
                    .pickerStyle(.menu)
                }
                Button {
                    send()
                } label: {
                    HStack {
                        if isSending { ProgressView().tint(.white) }
                        Text(isSending ? "Отправка..." : "Отправить подарок")
                            .font(.headline)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(NoctaTheme.accent)
                    )
                    .foregroundStyle(.white)
                }
                .disabled(isSending || recipient.trimmingCharacters(in: .whitespaces).isEmpty)
                if account.id <= 0 {
                    Text("Сначала войди в аккаунт Telegram.")
                        .font(.caption)
                        .foregroundStyle(NoctaTheme.red)
                }
            }
        }
    }

    private func send() {
        guard let to = Int64(recipient.trimmingCharacters(in: .whitespaces)), to > 0 else {
            message = "Проверь ID получателя"
            return
        }
        guard let type = NoctaGiftCatalog.type(for: selectedKind) else { return }
        isSending = true
        Task {
            let record = NoctaGiftRecord(
                kind: type.kind,
                backdrop: backdrop,
                pattern: pattern,
                model: model,
                attr: attr,
                sender: account.id
            )
            let error = await gifts.send(record, to: to)
            isSending = false
            message = error ?? "Подарок отправлен. Он появится у получателя после записи relay."
        }
    }
}
