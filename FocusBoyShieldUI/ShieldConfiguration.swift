import ManagedSettings
import ManagedSettingsUI
import UIKit

// IMPORTANT: This class must be part of the "Shield Configuration" extension target
class ShieldConfigurationExtension: ShieldConfigurationDataSource {
    
    override func configuration(shielding application: Application) -> ShieldConfiguration {
        return ShieldConfiguration(
            backgroundBlurStyle: .light,
            backgroundColor: .white,
            icon: UIImage(systemName: "app.badge.fill"),
            title: ShieldConfiguration.Label(text: "Focusing...", color: .black),
            subtitle: ShieldConfiguration.Label(text: "Stay away from Instagram and keep building.", color: .secondaryLabel),
            primaryButtonLabel: ShieldConfiguration.Label(text: "Close App", color: .white),
            primaryButtonBackgroundColor: .black
        )
    }
    
    override func configuration(shielding category: ActivityCategory) -> ShieldConfiguration {
        return ShieldConfiguration(
            backgroundBlurStyle: .light,
            backgroundColor: .white,
            icon: UIImage(systemName: "app.badge.fill"),
            title: ShieldConfiguration.Label(text: "Category Blocked", color: .black),
            subtitle: ShieldConfiguration.Label(text: "Focusing time is active.", color: .secondaryLabel),
            primaryButtonLabel: ShieldConfiguration.Label(text: "Got it", color: .white),
            primaryButtonBackgroundColor: .black
        )
    }
}
