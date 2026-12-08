//
//  NotificationNames.swift
//  Vistalio
//
//  Created by Julia Konkova on 16.04.2026.
//

import Foundation

extension Notification.Name {
    static let missionUpdated = Notification.Name("missionUpdated")
    static let templatesUpdated = Notification.Name("templatesUpdated")
    static let stepUpdated = Notification.Name("stepUpdated")
    static let menuClosed = Notification.Name("menuClosed")
    static let noteUpdated = Notification.Name("noteAdded")
    static let recommendedStepsUpdated = Notification.Name("recommendedStepsUpdated")
    static let notificationsUpdated = Notification.Name("notificationsUpdated")
    static let achievementUpdated = Notification.Name("achievementUpdated")
    static let stepImplemented = Notification.Name("stepImplemented")
}
