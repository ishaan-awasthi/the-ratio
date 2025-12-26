//
//  ConsistencyManager.swift
//  The Ratio
//
//  Created by ishaan on 12/25/25.
//

import Foundation

enum CountdownGranularity: String, CaseIterable {
    case all = "All Units"
    case noSeconds = "No Seconds"
    case daysOnly = "Days Only"
    case monthsDays = "Months & Days"
}

class ConsistencyManager: ObservableObject {
    @Published var consistentDates: Set<String> = []
    @Published var inconsistentDates: Set<String> = []
    @Published var targetDate: Date = Calendar.current.date(byAdding: .month, value: 3, to: Date()) ?? Date()
    @Published var countdownGranularity: CountdownGranularity = .all
    @Published var notificationsEnabled: Bool = true
    @Published var notificationTime: Date = {
        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day], from: Date())
        components.hour = 21 // 9 PM
        components.minute = 0
        return calendar.date(from: components) ?? Date()
    }()
    
    private let consistentKey = "consistentDates"
    private let inconsistentKey = "inconsistentDates"
    private let targetDateKey = "targetDate"
    private let granularityKey = "countdownGranularity"
    private let notificationsEnabledKey = "notificationsEnabled"
    private let notificationTimeKey = "notificationTime"
    
    init() {
        loadData()
    }
    
    var consistentCount: Int {
        consistentDates.count
    }
    
    var inconsistentCount: Int {
        inconsistentDates.count
    }
    
    var ratio: Double {
        let noCount = max(inconsistentCount, 1) // Pretend no=1 if it's 0 to avoid div by 0
        return Double(consistentCount) / Double(noCount)
    }
    
    var ratioDisplay: String {
        if consistentCount == 0 && inconsistentCount == 0 {
            return "0.00"
        }
        return String(format: "%.2f", ratio)
    }
    
    func markConsistent(for date: Date = Date()) {
        let dateString = dateKey(for: date)
        consistentDates.insert(dateString)
        inconsistentDates.remove(dateString)
        saveData()
    }
    
    func markInconsistent(for date: Date = Date()) {
        let dateString = dateKey(for: date)
        inconsistentDates.insert(dateString)
        consistentDates.remove(dateString)
        saveData()
    }
    
    func removeMark(for date: Date = Date()) {
        let dateString = dateKey(for: date)
        consistentDates.remove(dateString)
        inconsistentDates.remove(dateString)
        saveData()
    }
    
    func isConsistent(for date: Date) -> Bool? {
        let dateString = dateKey(for: date)
        if consistentDates.contains(dateString) {
            return true
        } else if inconsistentDates.contains(dateString) {
            return false
        }
        return nil
    }
    
    func dateKey(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
    
    func date(from key: String) -> Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.date(from: key)
    }
    
    private func saveData() {
        UserDefaults.standard.set(Array(consistentDates), forKey: consistentKey)
        UserDefaults.standard.set(Array(inconsistentDates), forKey: inconsistentKey)
        UserDefaults.standard.set(targetDate, forKey: targetDateKey)
        UserDefaults.standard.set(countdownGranularity.rawValue, forKey: granularityKey)
        UserDefaults.standard.set(notificationsEnabled, forKey: notificationsEnabledKey)
        UserDefaults.standard.set(notificationTime, forKey: notificationTimeKey)
    }
    
    private func loadData() {
        if let consistent = UserDefaults.standard.array(forKey: consistentKey) as? [String] {
            consistentDates = Set(consistent)
        }
        if let inconsistent = UserDefaults.standard.array(forKey: inconsistentKey) as? [String] {
            inconsistentDates = Set(inconsistent)
        }
        if let savedDate = UserDefaults.standard.object(forKey: targetDateKey) as? Date {
            targetDate = savedDate
        }
        if let granularityString = UserDefaults.standard.string(forKey: granularityKey),
           let granularity = CountdownGranularity(rawValue: granularityString) {
            countdownGranularity = granularity
        }
        if UserDefaults.standard.object(forKey: notificationsEnabledKey) != nil {
            notificationsEnabled = UserDefaults.standard.bool(forKey: notificationsEnabledKey)
        }
        if let savedTime = UserDefaults.standard.object(forKey: notificationTimeKey) as? Date {
            notificationTime = savedTime
        }
    }
    
    func updateTargetDate(_ date: Date) {
        targetDate = date
        saveData()
    }
    
    func updateGranularity(_ granularity: CountdownGranularity) {
        countdownGranularity = granularity
        saveData()
    }
    
    func updateNotificationsEnabled(_ enabled: Bool) {
        notificationsEnabled = enabled
        saveData()
    }
    
    func updateNotificationTime(_ time: Date) {
        notificationTime = time
        saveData()
    }
}

