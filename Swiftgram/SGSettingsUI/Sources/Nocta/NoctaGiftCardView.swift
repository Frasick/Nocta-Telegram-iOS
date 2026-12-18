import AppBundle
import SwiftUI
import UIKit

struct NoctaGiftCardView: View {
    let type: NoctaGiftType
    let backdrop: NoctaBackdrop
    var compact = false

    private var artwork: UIImage? {
        UIImage(bundleImageName: "gift_\(type.kind)")
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: compact ? 16 : 24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(noctaHex: backdrop.centerHex),
                            Color(noctaHex: backdrop.edgeHex)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            RoundedRectangle(cornerRadius: compact ? 16 : 24, style: .continuous)
                .stroke(Color.white.opacity(0.16), lineWidth: 1)
            VStack(spacing: compact ? 4 : 8) {
                if let artwork {
                    Image(uiImage: artwork)
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .frame(width: compact ? 74 : 116, height: compact ? 62 : 94)
                        .shadow(color: Color(noctaHex: backdrop.patternHex).opacity(0.35), radius: 8)
                } else {
                    Text(type.emoji)
                        .font(.system(size: compact ? 30 : 48))
                }
                Text(type.name)
                    .font(.system(size: compact ? 11 : 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color(noctaHex: backdrop.textHex))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                if !compact {
                    Text("\(type.price) ⭐")
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(Color(noctaHex: backdrop.textHex).opacity(0.72))
                }
            }
            .padding(8)
        }
        .frame(height: compact ? 106 : 158)
    }
}
