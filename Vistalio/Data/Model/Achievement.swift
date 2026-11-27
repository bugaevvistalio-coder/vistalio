//
//  Achievement.swift
//  Vistalio
//
//  Created by Julia Konkova on 18.11.2026.
//

import Foundation
import CoreData

enum AchievementAction: String, Codable {
    case onboarding
    case createMission
    case stepDays
    case media
    case write
    case emotion
    case location
    case implementStep
    case finish
}

final class Achievement: Codable, Identifiable {
    let id: Int
    let title: String
    let subtitle: String
    let image: String
    let count: Int?
    let templateId: Int?
    let action: AchievementAction
    let sortOrder: Int
    
    var unlockDate: Date?
    
    var imageName: String {
        return unlockDate != nil ? image : "\(image)_locked"
    }
    
    var progress: Int {
        var value = 0
        if action == .implementStep {
            if let templateId = templateId {
                let implementedSteps = MissionsHolder.shared.getImplementedSteps(templateId: templateId)
                let grouped = Dictionary(grouping: implementedSteps) { $0.step.block.mission }
                let maxCountInSingleMission = grouped
                    .values
                    .map(\.count)
                    .max() ?? 0
                print("Achievement count \(maxCountInSingleMission)")
                value = maxCountInSingleMission
            } else {
                let implementedSteps = MissionsHolder.shared.getImplementedSteps(templateId: nil)
                value = implementedSteps.count
            }
        } else if action == .media {
            value = MissionsHolder.shared.notesWithPhotoVideoCount
        } else if action == .emotion {
            value = MissionsHolder.shared.notesWithEmotionsCount
        } else if action == .location {
            value = MissionsHolder.shared.notesWithGeoCount
        } else if action == .write {
            value = MissionsHolder.shared.notesWithTextCount
        } else if action == .stepDays {
            let calendar = Calendar.current
            let todayStart = Date().startOfDay
            
            guard let yesterdayStart = calendar.date(byAdding: .day, value: -1, to: todayStart) else {
                return 0
            }
            
            let startDay = calendar.date(byAdding: .day, value: -7, to: todayStart)!
            
            let request = ImplementedStep.implementedStepFetchRequest()
            request.predicate = NSPredicate(format: "date >= %@", startDay as NSDate)
            
            guard let results = try? CoreDataStack.shared.context.fetch(request) else { return 0 }
            
            // 2. Собираем уникальные календарные дни (00:00:00 по локальному времени)
            let activeDays = Set(results.map { $0.date.toDay })
            
            // 3. Определяем стартовую точку отсчёта:
            // Если сегодня шаг уже сделан — считаем от сегодня.
            // Если сегодня ещё нет, но вчера шаг был — считаем от вчера.
            // Если не было ни сегодня, ни вчера — стрик сгорел (0).
            var checkDate: Date
            if activeDays.contains(todayStart) {
                checkDate = todayStart
            } else if activeDays.contains(yesterdayStart) {
                checkDate = yesterdayStart
            } else {
                return 0
            }
            
            // 4. Идём по дням назад, пока не встретим первый пропущенный день
            var streak = 0
            while activeDays.contains(checkDate) {
                streak += 1
                guard let previousDay = calendar.date(byAdding: .day, value: -1, to: checkDate) else {
                    break
                }
                checkDate = previousDay
            }
            
            value = streak
        }
        return min(value, count ?? 0)
    }
}

@objc(UserAchievement)
public class UserAchievement: NSManagedObject {

}

extension UserAchievement {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<UserAchievement> {
        return NSFetchRequest<UserAchievement>(entityName: "UserAchievement")
    }

    @NSManaged public var id: Int16
    @NSManaged public var date: Date

    @discardableResult
    class func create(context: NSManagedObjectContext, achievement: Achievement) -> UserAchievement? {
        guard let entityDescription = NSEntityDescription.entity(forEntityName: "UserAchievement", in: context) else { return nil }
        
        let a = UserAchievement(entity: entityDescription, insertInto: context)
        a.id = Int16(achievement.id)
        a.date = achievement.unlockDate ?? Date()
        
        return a
    }
}
