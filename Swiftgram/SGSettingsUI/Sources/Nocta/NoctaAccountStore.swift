import Combine
import Foundation

@MainActor
final class NoctaAccountStore: ObservableObject {
    @Published var id: Int64 {
        didSet { defaults.set(id, forKey: idKey) }
    }
    @Published var name: String {
        didSet { defaults.set(name, forKey: nameKey) }
    }
    @Published var username: String {
        didSet { defaults.set(username, forKey: usernameKey) }
    }

    private let defaults: UserDefaults
    private let idKey = "nocta.ios.account.id"
    private let nameKey = "nocta.ios.account.name"
    private let usernameKey = "nocta.ios.account.username"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.id = Int64(defaults.integer(forKey: idKey))
        self.name = defaults.string(forKey: nameKey) ?? ""
        self.username = defaults.string(forKey: usernameKey) ?? ""
    }
}
