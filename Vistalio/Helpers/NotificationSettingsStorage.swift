//
//  NotificationSettingsStorage.swift
//  Vistalio
//
//  Created by Julia Konkova on 24.11.2026.
//

import Foundation

struct NotificationFilters: Codable {
    /// Выход новых шагов и миссий
    var newStepsAndMissions: Bool = true {
        didSet {
            if newStepsAndMissions == oldValue {
                return
            }
            let blocks = MissionsHolder.shared.fetchBlocksWithPendingNotifications()
            if newStepsAndMissions {
                blocks.forEach { $0.scheduleAppearNotification(ignoreSetting: true) }
            } else {
                let notificationsToRemove = blocks.compactMap { $0.notificationId }
                removeScheduledNotifications(notificationsToRemove)
            }
        }
    }
    
    var stepReminders: Bool = true {
        didSet {
            if stepReminders == oldValue {
                return
            }
            MissionsHolder.shared.addOrRemoveStepsDailyNotifications(remove: !stepReminders)
        }
    }
    
    /// Напоминания о пропущенных шагах и неактивности
    var missedStepsAndInactivity: Bool = true {
        didSet {
            if missedStepsAndInactivity == oldValue {
                return
            }
            if missedStepsAndInactivity {
                let missions = MissionsHolder.shared.getMyMissions().filter { $0.archivedAt == nil }
                missions.forEach { MissionsHolder.shared.scheduleReminders(mission: $0) }
            } else {
                MissionsHolder.shared.removeReminderNotifications()
            }
        }
    }
    
    /// Моя еженедельная сводка статистики
    var weeklyStatistics: Bool = true{
        didSet {
            
        }
    }
    
    /// Удобный метод для кнопок «Включить все» / «Отключить все»
    mutating func setAll(_ isEnabled: Bool) {
        newStepsAndMissions = isEnabled
        stepReminders = isEnabled
        missedStepsAndInactivity = isEnabled
        weeklyStatistics = isEnabled
    }
}

final class NotificationSettingsStorage {
    private static let key = "notification_filters_key"
    
    static var filters: NotificationFilters {
        get {
            guard let data = UserDefaults.standard.data(forKey: key),
                  let decoded = try? JSONDecoder().decode(NotificationFilters.self, from: data) else {
                return NotificationFilters()
            }
            return decoded
        }
        set {
            if let encoded = try? JSONEncoder().encode(newValue) {
                UserDefaults.standard.set(encoded, forKey: key)
            }
        }
    }
}
