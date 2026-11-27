//
//  AchievementsHolder.swift
//  Vistalio
//
//  Created by Julia Konkova on 18.11.2026.
//

import UIKit

class AchievementsHolder {
    
    static let shared = AchievementsHolder()
    private init() {}
    
    var achievements = [Achievement]()
    
    func loadAchievements() {
        guard let url = Bundle.main.url(forResource: "achievements", withExtension: "json"), let data = try? Data(contentsOf: url) else {
            return
        }
        
        do {
            achievements = try JSONDecoder().decode([Achievement].self, from: data)
            
            let request = UserAchievement.fetchRequest()
            let unlocked = try CoreDataStack.shared.backgroundContext.fetch(request)
            
            achievements.forEach { a in
                if let u = unlocked.first(where: { $0.id == a.id }) {
                    a.unlockDate = u.date
                }
            }
        } catch {
            print("Ошибка парсинга Achievement: \(error)")
        }
    }
    
    var achievementsSorted: [Achievement] {
        return achievements.sorted {
            if $0.unlockDate != nil || $1.unlockDate != nil {
                if $0.unlockDate != nil && $1.unlockDate != nil {
                    return $0.unlockDate! > $1.unlockDate!
                }
                if $0.unlockDate != nil {
                    return true
                }
                return false
            }
            return $0.id < $1.id
        }
    }
    
    func getAchievement(id: Int) -> Achievement? {
        return achievements.first { $0.id == id }
    }
    
    func onMissionCreated() {
        if let achievement = achievements.first(where: { $0.action == .createMission }), achievement.unlockDate == nil {
            unlockAchievement(achievement)
        }
    }
    
    func onStepImplemented(mission: Mission? = nil) {
        let templateId = mission?.templateId
        if templateId == 0 {
            return
        }
        if let achievement = achievements.first(where: { $0.unlockDate == nil && ($0.action == .implementStep && $0.templateId == templateId || $0.action == .stepDays && $0.templateId == nil) }), let count = achievement.count {
            if achievement.progress >= count {
                unlockAchievement(achievement)
            }
            NotificationCenter.default.post(name: .achievementUpdated, object: achievement)
        }
        
        if let templateId = templateId, let achievement = achievements.first(where: { $0.action == .finish && $0.unlockDate == nil && $0.templateId == templateId }) {
            let missions = MissionsHolder.shared.getMissions(templateId: templateId)
            missions.forEach {
                let request = MissionStep.fetchRequest()
                request.predicate = NSPredicate(format: "id > 0 AND block.mission = %@ AND block.isSpecialBlock != YES AND implementedSteps.@count == 0", $0)
                let unimplementedCount = (try? CoreDataStack.shared.context.count(for: request)) ?? 0
                print("Unimplemented: \(unimplementedCount)")
                if unimplementedCount == 0 {
                    unlockAchievement(achievement)
                    NotificationCenter.default.post(name: .achievementUpdated, object: achievement)
                }
            }
        }
    }
    
    func onNote() {
        let achievements = achievements.filter { $0.unlockDate == nil && ($0.action == .media || $0.action == .emotion || $0.action == .location || $0.action == .write) }
        achievements.forEach {
            if let count = $0.count {
                if $0.progress >= count {
                    unlockAchievement($0)
                }
                NotificationCenter.default.post(name: .achievementUpdated, object: $0)
            }
        }
    }
    
    func unlockAchievement(_ achievement: Achievement) {
        achievement.unlockDate = Date()
        
        CoreDataStack.shared.performAndWait { context in
            let userAchievement = UserAchievement.create(context: context, achievement: achievement)
            
            AppNotification.create(context: context, title: "Получено достижение - \(achievement.title)", text: achievement.subtitle, isRead: false, achievement: userAchievement, type: .achievement)
        }
        
        NotificationCenter.default.post(name: .notificationsUpdated, object: nil)
        
        (UIApplication.shared.delegate as! AppDelegate).addNotification(text: "Получено достижение - \(achievement.title)", secondaryText: achievement.subtitle, image: UIImage(named: achievement.imageName)!) {
            (UIApplication.shared.delegate as! AppDelegate).openAchievements()
        }
    }
}
