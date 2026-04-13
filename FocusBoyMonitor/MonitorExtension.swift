import DeviceActivity
import ManagedSettings
import FamilyControls
import Foundation

// IMPORTANT: This class must be part of the "Device Activity Monitor" extension target
class MonitorExtension: DeviceActivityMonitor {
    let store = ManagedSettingsStore()
    
    // Replace with your actual App Group ID from FocusManager.swift
    let appGroupId = "group.com.placeholder.FocusBoy"
    
    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        
        print("Focus schedule started - Applying shields")
        
        // Load the saved selection from Shared UserDefaults
        if let userDefaults = UserDefaults(suiteName: appGroupId),
           let data = userDefaults.data(forKey: "selectedApps") {
            let decoder = JSONDecoder()
            if let decoded = try? decoder.decode(FamilyActivitySelection.self, from: data) {
                // Apply shields to selected applications and categories
                store.shield.applications = decoded.applicationTokens
                store.shield.applicationCategories = .specific(decoded.categoryTokens)
            }
        }
    }
    
    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        
        print("Focus schedule ended - Removing shields")
        
        // Clear all shields
        store.shield.applications = nil
        store.shield.applicationCategories = nil
    }
}
