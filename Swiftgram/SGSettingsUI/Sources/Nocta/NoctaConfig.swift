import Foundation

public enum NoctaConfig {
    public static let adminID: Int64 = 8_028_880_492
    public static let repo = "Frasick/Nocta"
    public static let giftsFile = "nocta_gifts.json"
    public static let badgesFile = "nocta_badges.json"
    public static let bannersDirectory = "nocta-banners"

    public static let actionTopic = "nocta_act_9c4e2a7b1f6d8035b2e7c9a4d1f60835"
    public static let updateTopic = "nocta_upd_4f8b1d6a3e9c7025a1d8f4b6c2e90357"
    public static let ntfyBase = URL(string: "https://ntfy.sh/")!

    public static let rawBase = "https://raw.githubusercontent.com/\(repo)/main/"
    public static let giftMirrors: [String] = [
        "https://cdn.jsdelivr.net/gh/\(repo)@main/\(giftsFile)",
        "https://fastly.jsdelivr.net/gh/\(repo)@main/\(giftsFile)",
        "https://gcore.jsdelivr.net/gh/\(repo)@main/\(giftsFile)",
        "https://raw.githack.com/\(repo)/main/\(giftsFile)",
        "https://cdn.statically.io/gh/\(repo)/main/\(giftsFile)",
        "https://ghproxy.net/https://raw.githubusercontent.com/\(repo)/main/\(giftsFile)",
        "https://gh-proxy.com/https://raw.githubusercontent.com/\(repo)/main/\(giftsFile)",
        "https://raw.githubusercontent.com/\(repo)/main/\(giftsFile)"
    ]
    public static let badgeMirrors: [String] = giftMirrors.map { $0.replacingOccurrences(of: giftsFile, with: badgesFile) }

    public static let refreshInterval: TimeInterval = 15
    public static let slowRefreshInterval: TimeInterval = 120
    public static let maxGiftsPerUser = 60

    public static let telegramChannel = URL(string: "https://t.me/NoctaTelegram")!
    public static let github = URL(string: "https://github.com/Frasick/Nocta")!
    public static let githubAPI = URL(string: "https://api.github.com/repos/\(repo)/contents/")!
}
