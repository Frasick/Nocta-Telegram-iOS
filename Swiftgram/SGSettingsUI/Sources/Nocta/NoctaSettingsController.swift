import AccountContext
import Display
import SGSwiftUI
import TelegramPresentationData
import UIKit

@MainActor
public func noctaSettingsController(context: AccountContext) -> ViewController {
    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
    return SGSwiftUIController(
        title: "Nocta",
        presentationData: presentationData,
        presentationDataSignal: context.sharedContext.presentationData
    ) {
        NoctaRootView(context: context)
    }
}
