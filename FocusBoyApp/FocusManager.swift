import Foundation
import Combine
import SwiftUI

// MARK: - Models

struct FocusSchedule: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var startTime: Date
    var endTime: Date
    var weekdays: Set<Int> // 1 = Sunday, 2 = Monday, ..., 7 = Saturday
    var isEnabled: Bool
    
    static var defaultSchedule: FocusSchedule {
        let calendar = Calendar.current
        let start = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: Date()) ?? Date()
        let end = calendar.date(bySettingHour: 17, minute: 0, second: 0, of: Date()) ?? Date()
        return FocusSchedule(name: "Work", startTime: start, endTime: end, weekdays: [2, 3, 4, 5, 6], isEnabled: false)
    }
}

// MARK: - Manager

class FocusManager: ObservableObject {
    static let shared = FocusManager()
    
    // MARK: - Persistent State
    
    @Published var isFocusSessionActive: Bool {
        didSet { UserDefaults.standard.set(isFocusSessionActive, forKey: "isFocusSessionActive") }
    }
    
    @Published var attemptCount: Int {
        didSet { UserDefaults.standard.set(attemptCount, forKey: "attemptCount") }
    }
    
    @Published var isStrictMode: Bool {
        didSet { UserDefaults.standard.set(isStrictMode, forKey: "isStrictMode") }
    }
    
    @Published var schedules: [FocusSchedule] {
        didSet { saveSchedules() }
    }
    
    @Published var sessionDurationMinutes: Double = 25.0
    @Published var timeRemaining: TimeInterval = 0
    
    // MARK: - Internal Storage
    
    private var lastResetDate: Date? {
        get { UserDefaults.standard.object(forKey: "lastResetDate") as? Date }
        set { UserDefaults.standard.set(newValue, forKey: "lastResetDate") }
    }
    
    private var sessionEndDate: Date? {
        get { UserDefaults.standard.object(forKey: "sessionEndDate") as? Date }
        set { 
            UserDefaults.standard.set(newValue, forKey: "sessionEndDate")
            objectWillChange.send()
        }
    }
    
    private var timer: AnyCancellable?
    
    // MARK: - Init
    
    private init() {
        self.isFocusSessionActive = UserDefaults.standard.bool(forKey: "isFocusSessionActive")
        self.attemptCount = UserDefaults.standard.integer(forKey: "attemptCount")
        self.isStrictMode = UserDefaults.standard.bool(forKey: "isStrictMode")
        
        // Load Schedules
        if let data = UserDefaults.standard.data(forKey: "schedules"),
           let decoded = try? JSONDecoder().decode([FocusSchedule].self, from: data) {
            self.schedules = decoded
        } else {
            self.schedules = [FocusSchedule.defaultSchedule]
        }
        
        checkAndResetIfNeeded()
        resumeSessionIfPossible()
    }
    
    // MARK: - Logic
    
    private func saveSchedules() {
        if let encoded = try? JSONEncoder().encode(schedules) {
            UserDefaults.standard.set(encoded, forKey: "schedules")
        }
    }
    
    func checkAndResetIfNeeded() {
        let now = Date()
        let calendar = Calendar.current
        
        if let lastReset = lastResetDate {
            if !calendar.isDate(now, inSameDayAs: lastReset) {
                attemptCount = 0
                lastResetDate = now
            }
        } else {
            lastResetDate = now
        }
    }
    
    func logAttempt() {
        checkAndResetIfNeeded()
        if isEffectiveSessionActive {
            attemptCount += 1
        }
    }
    
    var isEffectiveSessionActive: Bool {
        if isFocusSessionActive { return true }
        
        let now = Date()
        let calendar = Calendar.current
        let currentWeekday = calendar.component(.weekday, from: now)
        
        for schedule in schedules where schedule.isEnabled {
            // Check Weekday
            guard schedule.weekdays.contains(currentWeekday) else { continue }
            
            // Check Time
            let currentComponents = calendar.dateComponents([.hour, .minute], from: now)
            let startComponents = calendar.dateComponents([.hour, .minute], from: schedule.startTime)
            let endComponents = calendar.dateComponents([.hour, .minute], from: schedule.endTime)
            
            guard let currentDate = calendar.date(from: currentComponents),
                  let startDate = calendar.date(from: startComponents),
                  let endDate = calendar.date(from: endComponents) else { continue }
            
            // Handle overnight schedules
            if endDate < startDate {
                if currentDate >= startDate || currentDate <= endDate {
                    return true
                }
            } else {
                if currentDate >= startDate && currentDate <= endDate {
                    return true
                }
            }
        }
        
        return false
    }
    
    // MARK: - Session Control
    
    func startSession() {
        let endDate = Date().addingTimeInterval(sessionDurationMinutes * 60)
        self.sessionEndDate = endDate
        self.isFocusSessionActive = true
        startTimer(to: endDate)
    }
    
    func stopSession() {
        isFocusSessionActive = false
        sessionEndDate = nil
        timer?.cancel()
        timer = nil
    }
    
    private func resumeSessionIfPossible() {
        if let endDate = sessionEndDate, endDate > Date() {
            isFocusSessionActive = true
            startTimer(to: endDate)
        } else if sessionEndDate != nil {
            stopSession()
        }
    }
    
    private func startTimer(to endDate: Date) {
        timer?.cancel()
        timeRemaining = endDate.timeIntervalSince(Date())
        
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                let remaining = endDate.timeIntervalSince(Date())
                if remaining > 0 {
                    self.timeRemaining = remaining
                } else {
                    self.stopSession()
                }
            }
    }
    
    var timeString: String {
        let minutes = Int(timeRemaining) / 60
        let seconds = Int(timeRemaining) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    var progress: Double {
        let total = sessionDurationMinutes * 60
        guard total > 0 else { return 0 }
        return 1.0 - (timeRemaining / total)
    }
}
