import ManagedSettings
import ManagedSettingsUI
import UIKit

/// What a blocked app or website shows in its place.
final class BlockedScreen: ShieldConfigurationDataSource {
    private let screen = ShieldConfiguration(
        backgroundBlurStyle: nil,
        backgroundColor: .black,
        icon: nil,
        title: .init(text: "Not now", color: .white),
        subtitle: nil,
        primaryButtonLabel: .init(text: "Close", color: .black),
        primaryButtonBackgroundColor: .white,
        secondaryButtonLabel: nil)

    override func configuration(shielding application: Application) -> ShieldConfiguration { screen }

    override func configuration(shielding application: Application, in category: ActivityCategory)
        -> ShieldConfiguration { screen }

    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration { screen }

    override func configuration(shielding webDomain: WebDomain, in category: ActivityCategory)
        -> ShieldConfiguration { screen }
}
