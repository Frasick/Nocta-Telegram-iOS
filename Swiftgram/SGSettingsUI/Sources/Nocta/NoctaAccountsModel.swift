import Combine
import Foundation
import UIKit
import AccountContext
import AvatarNode
import TelegramCore
import SwiftSignalKit

struct NoctaProfile: Equatable {
    let recordID: Int64
    let userID: Int64
    let name: String
    let username: String
    let unread: Int32
    let avatar: UIImage?

    var title: String {
        if !name.isEmpty { return name }
        if !username.isEmpty { return "@" + username }
        return "Аккаунт " + String(userID)
    }

    var initials: String {
        let source = name.isEmpty ? username : name
        let letters = source.filter { $0.isLetter || $0.isNumber }
        return String(letters.prefix(2)).uppercased()
    }

    static func == (lhs: NoctaProfile, rhs: NoctaProfile) -> Bool {
        lhs.recordID == rhs.recordID &&
        lhs.userID == rhs.userID &&
        lhs.name == rhs.name &&
        lhs.username == rhs.username &&
        lhs.unread == rhs.unread &&
        lhs.avatar === rhs.avatar
    }
}

@MainActor
final class NoctaAccountsModel: ObservableObject {
    @Published private(set) var profile: NoctaProfile
    @Published private(set) var accounts: [NoctaProfile] = []
    @Published private(set) var switchedMessage: String?

    private let context: AccountContext
    private var disposable: Disposable?
    private var nameDisposables: [Int64: Disposable] = [:]
    private var avatarDisposables: [Int64: Disposable] = [:]
    private var started = false

    init(context: AccountContext) {
        self.context = context
        let userID = context.account.peerId.id._internalGetInt64Value()
        self.profile = NoctaProfile(
            recordID: context.account.id.int64,
            userID: userID,
            name: "Аккаунт",
            username: "",
            unread: 0,
            avatar: nil
        )
    }

    func start() {
        guard !started else { return }
        started = true
        self.disposable = (context.sharedContext.activeAccountContexts |> deliverOnMainQueue).start(next: { [weak self] value in
            MainActor.assumeIsolated {
                guard let self else { return }
                let items: [NoctaProfile] = value.accounts.map { recordID, accountContext, unread in
                    let userID = accountContext.account.peerId.id._internalGetInt64Value()
                    let existing = self.accounts.first { $0.recordID == recordID.int64 }
                    return NoctaProfile(
                        recordID: recordID.int64,
                        userID: userID,
                        name: existing?.name ?? "Аккаунт",
                        username: existing?.username ?? "",
                        unread: unread,
                        avatar: existing?.avatar
                    )
                }
                if !items.isEmpty {
                    self.accounts = items
                }
                let activeRecordID = value.primary?.account.id.int64 ?? self.context.account.id.int64
                if let active = self.accounts.first(where: { $0.recordID == activeRecordID }) {
                    self.profile = active
                }
                self.fetchNames(for: value.accounts)
            }
        })
    }

    private func fetchNames(for list: [(AccountRecordId, AccountContext, Int32)]) {
        for (recordID, accountContext, _) in list {
            let key = recordID.int64
            if nameDisposables[key] != nil { continue }
            let userID = accountContext.account.peerId.id._internalGetInt64Value()
            if accountContext.account.id != context.account.id && accounts.first(where: { $0.recordID == key }) == nil {
                accounts.append(NoctaProfile(recordID: key, userID: userID, name: "Аккаунт", username: "", unread: 0, avatar: nil))
            }
            let disposable = (accountContext.engine.data.get(TelegramEngine.EngineData.Item.Peer.Peer(id: accountContext.account.peerId)) |> deliverOnMainQueue).start(next: { [weak self] peer in
                MainActor.assumeIsolated {
                    guard let self, let peer else { return }
                    let title = peer.debugDisplayTitle
                    let username = peer.addressName ?? ""
                    if let index = self.accounts.firstIndex(where: { $0.recordID == key }) {
                        let old = self.accounts[index]
                        let updated = NoctaProfile(recordID: old.recordID, userID: old.userID, name: title, username: username, unread: old.unread, avatar: old.avatar)
                        self.accounts[index] = updated
                        if self.profile.recordID == key {
                            self.profile = updated
                        }
                    }

                    self.avatarDisposables[key]?.dispose()
                    let avatarDisposable = (peerAvatarCompleteImage(account: accountContext.account, peer: peer, size: CGSize(width: 96, height: 96), round: true) |> deliverOnMainQueue).start(next: { [weak self] image in
                        MainActor.assumeIsolated {
                            guard let self, let image, !peer.profileImageRepresentations.isEmpty else { return }
                            guard let index = self.accounts.firstIndex(where: { $0.recordID == key }) else { return }
                            let old = self.accounts[index]
                            let updated = NoctaProfile(recordID: old.recordID, userID: old.userID, name: old.name, username: old.username, unread: old.unread, avatar: image)
                            self.accounts[index] = updated
                            if self.profile.recordID == key {
                                self.profile = updated
                            }
                        }
                    })
                    self.avatarDisposables[key] = avatarDisposable
                }
            })
            nameDisposables[key] = disposable
        }
    }

    func switchToNextAccount() {
        guard accounts.count > 1 else {
            switchedMessage = "Других аккаунтов пока нет"
            return
        }
        let currentID = profile.recordID
        let index = accounts.firstIndex(where: { $0.recordID == currentID }) ?? 0
        let next = accounts[(index + 1) % accounts.count]
        guard next.recordID != currentID else { return }
        context.sharedContext.switchToAccount(
            id: AccountRecordId(rawValue: next.recordID),
            fromSettingsController: nil,
            withChatListController: nil
        )
        switchedMessage = "Аккаунт переключён"
    }

    func clearMessage() {
        switchedMessage = nil
    }
}
