import Foundation
import Combine
import SwiftUI

class FocusManager: ObservableObject {
    static let shared = FocusManager()
    
    @Published var isFocusSessionActive: Bool {
        didSet {
            UserDefaults.standard.set(isFocusSessionActive, forKey: "isFocusSessionActive")
        }
    }
    
    @Published var attemptCount: Int {
        didSet {
            UserDefaults.standard.set(attemptCount, forKey: "attemptCount")
        }
    }
    
    private var lastResetDate: Date? {
        get { UserDefaults.standard.object(forKey: "lastResetDate") as? Date }
        set { UserDefaults.standard.set(newValue, forKey: "lastResetDate") }
    }
    
    @Published var sessionDurationMinutes: Double = 25.0
    @Published var timeRemaining: TimeInterval = 0
    
    private var timer: AnyCancellable?
    
    private init() {
        self.isFocusSessionActive = UserDefaults.standard.bool(forKey: "isFocusSessionActive")
        self.attemptCount = UserDefaults.standard.integer(forKey: "attemptCount")
        
        checkAndResetIfNeeded()
    }
    
    func checkAndResetIfNeeded() {
        let now = Date()
        let calendar = Calendar.current
        
        if let lastReset = lastResetDate {
            if !calendar.isDate(now, inSameDayAs: lastReset) {
                // It is a new day!
                attemptCount = 0
                lastResetDate = now
            }
        } else {
            // First time ever
            lastResetDate = now
        }
    }
    
    func logAttempt() {
        checkAndResetIfNeeded()
        if isFocusSessionActive {
            attemptCount += 1
        }
    }
    
    func startSession() {
        isFocusSessionActive = true
        timeRemaining = sessionDurationMinutes * 60
        
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                if self.timeRemaining > 0 {
                    self.timeRemaining -= 1
                } else {
                    self.stopSession()
                }
            }
    }
    
    func stopSession() {
        isFocusSessionActive = false
        timeRemaining = 0
        timer?.cancel()
        timer = nil
    }
    
    var timeString: String {
        let minutes = Int(timeRemaining) / 60
        let seconds = Int(timeRemaining) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
