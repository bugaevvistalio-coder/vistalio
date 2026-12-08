//
//  MissionsHolder.swift
//  Vistalio
//
//  Created by Julia Konkova on 05.04.2026.
//

import UIKit
import CoreData

let blocksTimeUnit: Calendar.Component = .minute
let notificationsTimeUnit: Calendar.Component = .hour

class MissionsHolder {
    
    static let shared = MissionsHolder()
    private init() {}
    
    private(set) var templates = [MissionTemplate]()
    var openTemplateId: Int?
    
    func createMission(name: String, about: String?, coverPath: String?, category: MissionCategory?, onCreated: (Mission) -> ()) {
        var mission: Mission? = nil
        CoreDataStack.shared.performAndWait { context in
            mission = Mission.create(context: context, name: name, coverPath: coverPath, about: about, category: category?.rawValue)
        }
        if let mission = mission {
            onCreated(mission)
            AchievementsHolder.shared.onMissionCreated()
        }
    }
    
    func updateMission(mission: Mission, name: String, about: String?, coverPath: String?, category: MissionCategory?, onUpdated: (Mission) -> ()) {
        CoreDataStack.shared.performAndWait { context in
            mission.name = name
            mission.about = about
            if let coverPath = coverPath {
                mission.category = nil
                mission.photoPath = coverPath
            } else if let category = category {
                mission.photoPath = nil
                mission.category = category.rawValue
            }
        }
        onUpdated(mission)
    }
    
    func getMyMissions() -> [Mission] {
        let missionsRequest = Mission.missionFetchRequest()
        missionsRequest.sortDescriptors = [NSSortDescriptor(key: "sortOrder", ascending: false), NSSortDescriptor(key: "creationDate", ascending: false)]
        do {
            return try CoreDataStack.shared.context.fetch(missionsRequest)
        } catch {
            print("Failed to retrive missions and folders")
        }
        return [Mission]()
    }
    
    func getCovers() -> [Cover] {
        let coversRequest = Cover.coverFetchRequest()
        coversRequest.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        do {
            return try CoreDataStack.shared.context.fetch(coversRequest)
        } catch {
            print("Failed to retrive missions and folders")
        }
        return [Cover]()
    }
    
    func saveCover(path: String) -> Cover? {
        var cover: Cover? = nil
        CoreDataStack.shared.performAndWait { context in
            cover = Cover.create(context: context, path: path)
        }
        return cover
    }
    
    func loadTemplates() {
        if templates.isEmpty, let path = Bundle.main.path(forResource: "missions_list", ofType: "json") {
            do {
                let data = try Data(contentsOf: URL(fileURLWithPath: path), options: .mappedIfSafe)
                
                let decoder = JSONDecoder()
                let dateFormatter = DateFormatter()
                dateFormatter.dateFormat = "yyyy-MM-dd"
                decoder.dateDecodingStrategy = .formatted(dateFormatter)
                
                let templatesData = try decoder.decode(MissionTemplatesList.self, from: data)
                self.templates = templatesData.missions
                
                let request = HiddenMissionTemplate.hiddenMissionTemplateFetchRequest()
                let hiddenTemplates = try CoreDataStack.shared.backgroundContext.fetch(request)
                self.templates.forEach { t in
                    if let hidden = hiddenTemplates.first(where: { $0.templateId == t.id }) {
                        t.hiddenAt = hidden.date
                    }
                }
                
                DispatchQueue.main.async {
                    NotificationCenter.default.post(name: .templatesUpdated, object: nil)
                    if let templateId = self.openTemplateId {
                        self.openTemplateId = nil
                        (UIApplication.shared.delegate as! AppDelegate).openTemplate(id: templateId)
                    }
                }
                
            } catch let error as NSError {
                print(error)
            }
        }
    }
    
    func fetchBlocksWithPendingNotifications() -> [StepsBlock] {
        var blocks = [StepsBlock]()
        CoreDataStack.shared.performAndWait { context in
            let blocksRequest = StepsBlock.blockFetchRequest()
            blocksRequest.predicate = NSPredicate(format: "checkPeriod == YES AND mission.archivedAt == nil")
            do {
                blocks = try context.fetch(blocksRequest)
            } catch {
                print("Failed to retrive missions and folders")
            }
        }
        return blocks
    }

    func openNextBlocks() {
        let blocks = fetchBlocksWithPendingNotifications()
        let calendar = Calendar.current
        blocks.forEach {
            print("Check block period")
            if let recommendedAt = $0.recommendedAt {
                let nextBlockDate = calendar.date(byAdding: blocksTimeUnit, value: Int($0.periodDays), to: recommendedAt)!
                if nextBlockDate <= Date() {
                    $0.unlockNextBlock(date: nextBlockDate)
                }
            }
        }
    }
    
    func getNotificationBlock(notificationId: String) -> StepsBlock? {
        let blocksRequest = StepsBlock.blockFetchRequest()
        blocksRequest.predicate = NSPredicate(format: "notificationId == %@", notificationId)
        return (try? CoreDataStack.shared.context.fetch(blocksRequest))?.first
    }
    
    func getNotificationMission(notificationId: String) -> Mission? {
        let request = Mission.missionFetchRequest()
        request.predicate = NSPredicate(format: "reminderNotificationRequestId == %@ OR emotionReminderNotificationRequestId == %@", notificationId, notificationId)
        return (try? CoreDataStack.shared.context.fetch(request))?.first
    }
    
    @discardableResult func getNotesMission(context: NSManagedObjectContext) -> Mission? {
        var mission = fetchNotesMission(context: context)
        if mission == nil {
            mission = Mission.create(context: context, name: "Общие заметки", coverPath: nil, about: "ⓘ Сюда попадают заметки, не привязанные к миссии", category: MissionCategory.notes.rawValue)
            mission?.creationDate = Date(timeIntervalSince1970: 0)
        }
        return mission
    }
    
    private func fetchNotesMission(context: NSManagedObjectContext) -> Mission? {
        let missionsRequest = Mission.missionFetchRequest()
        missionsRequest.predicate = NSPredicate(format: "category == %@", MissionCategory.notes.rawValue)
        do {
            return try context.fetch(missionsRequest).first
        } catch {
            print("Failed to retrive missions and folders")
        }
        return nil
    }
    
    func getMissions(templateId: Int) -> [Mission] {
        let missionsRequest = Mission.missionFetchRequest()
        missionsRequest.predicate = NSPredicate(format: "templateId == %d", templateId)
        do {
            return try CoreDataStack.shared.context.fetch(missionsRequest)
        } catch {
            print("Failed to retrive missions and folders")
        }
        return []
    }
    
    func getImplementedSteps(templateId: Int?) -> [ImplementedStep] {
        let request = ImplementedStep.implementedStepFetchRequest()
        if let templateId = templateId {
            request.predicate = NSPredicate(format: "step.block.mission.templateId == %d", templateId)
        }
        do {
            return try CoreDataStack.shared.context.fetch(request)
        } catch {
            print("Failed to retrive missions and folders")
        }
        return [ImplementedStep]()
    }
    
    var notesWithPhotoVideoCount: Int {
        return getNotesCount(predicate: "ANY images.byUser == YES")
    }
    
    var notesWithEmotionsCount: Int {
        return getNotesCount(predicate: "emotions.@count > 0")
    }
    
    var notesWithGeoCount: Int {
        return getNotesCount(predicate: "location != nil")
    }
    
    var notesWithTextCount: Int {
        return getNotesCount(predicate: "byUser == YES AND ((name != nil AND name != %@) OR (text != nil AND text != %@))")
    }
    
    func getNotesCount(predicate: String) -> Int {
        var count = 0
        CoreDataStack.shared.performAndWait { context in
            let request = MissionNote.noteFetchRequest()
            request.predicate = NSPredicate(format: predicate)
            
            do {
                count = try context.count(for: request)
            } catch {
                print("Failed to count emotions")
            }
        }
        return count
    }
    
    func getNotifications() -> [AppNotification] {
        let request = AppNotification.appNotificationFetchRequest()
        request.predicate = NSPredicate(format: "mission == nil OR mission.archivedAt == nil")
        request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]
        do {
            return try CoreDataStack.shared.context.fetch(request)
        } catch {
            print("Failed to retrive missions and folders")
        }
        return [AppNotification]()
    }
    
    func scheduleReminders(mission: Mission) {
        let implemeted = mission.addedSteps.flatMap { $0.implementedSteps?.allObjects ?? [] }.map { $0 as! ImplementedStep }
        var date = implemeted.max { $0.actionDate < $1.actionDate }?.actionDate ?? mission.creationDate!
        
        let groups =  mission.reminderGroups?.allObjects.map { $0 as! RemindersGroup } ?? []
        for g in groups {
            if let reminders = g.remindersSorted {
                
                UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
                    
                    var reminder: Reminder?
                    if let _ = requests.first(where: { $0.identifier == g.notificationRequestId }) {
                        if !g.isEmotionReminder {
                            reminder = reminders.first { $0.id == g.lastReminderId }
                        }
                    } else if !g.isEmotionReminder || implemeted.count > 0 {
                        reminder = reminders.first { $0.id > g.lastReminderId } ?? reminders.first
                    }
                    
                    if let reminder = reminder {
                        if g.isEmotionReminder {
                            date = mission.lastEmotionDate ?? mission.creationDate!
                            print("Schedule emotion, date is \(date)")
                        }
                        DispatchQueue.main.async {
                            self.scheduleNotification(group: g, startDate: date, reminder: reminder, requestId: g.notificationRequestId, implementedCount: implemeted.count)
                        }
                    }
                }
            }
        }
    }
    
    private func scheduleNotification(group: RemindersGroup, startDate: Date, reminder: Reminder, requestId: String, implementedCount: Int) {
        if !NotificationSettingsStorage.filters.missedStepsAndInactivity {
            return
        }
        let calendar = Calendar.current
        var triggerDate = calendar.date(byAdding: notificationsTimeUnit, value: Int(group.reminderDays), to: startDate)!
        
        if triggerDate < Date() {
            print("Schedule now or with delay")
            if group.isEmotionReminder {
                if implementedCount > 1 {
                    return
                }
                triggerDate = Date().addingTimeInterval(30)
                addNotification(title: reminder.title ?? "", body: reminder.body ?? "", notificationId: requestId, userInfo: ["isReminder": true], triggerDate: triggerDate)
            } else {
                triggerDate = Date()
                addNotification(title: reminder.title ?? "", body: reminder.body ?? "", notificationId: requestId, userInfo: ["isReminder": true])
            }
        } else {
            print("Schedule at trigger date")
            addNotification(title: reminder.title ?? "", body: reminder.body ?? "", notificationId: requestId, userInfo: ["isReminder": true], triggerDate: triggerDate)
        }
        
        CoreDataStack.shared.performAndWait { context in
            group.lastReminderId = reminder.id
        }
    }
    
    func removeEmotionNotification(mission: Mission) {
        let m = CoreDataStack.shared.context.object(with: mission.objectID) as! Mission
        if let group = m.reminderGroups?.allObjects.map({ $0 as! RemindersGroup }).filter({ $0.isEmotionReminder }).first {
            removeScheduledNotifications([group.notificationRequestId])
        }
    }
    
    func rescheduleStepsDailyNotifications() {
        DispatchQueue.global().async {
            let request = MissionStep.stepFetchRequest()
            request.predicate = NSPredicate(format: "notificationId != nil AND dailyNotificationScheduled == NO AND addedDate != nil AND block.mission.archivedAt == nil")
            let steps = (try? CoreDataStack.shared.context.fetch(request)) ?? []
            print("Reschedule \(steps.count) steps")
            CoreDataStack.shared.performAndWait { context in
                steps.forEach {
                    if let time = $0.formattedTime {
                        $0.scheduleDailyNotifications(time: time)
                    }
                }
            }
        }
    }
    
    func addOrRemoveStepsDailyNotifications(remove: Bool) {
        var toRemove = [String]()
        CoreDataStack.shared.performAndWait { context in
            let request = MissionStep.stepFetchRequest()
            request.predicate = NSPredicate(format: "time != nil AND addedDate != nil AND block.mission.archivedAt == nil")
            do {
                let steps = try context.fetch(request)
                steps.forEach {
                    if remove {
                        toRemove.append($0.notificationId!)
                        $0.dailyNotificationScheduled = false
                        $0.notificationId = nil
                    } else if let time = $0.formattedTime {
                        $0.scheduleDailyNotifications(time: time)
                    }
                }
            } catch {
                print("Failed to retrive missions and folders")
            }
        }
        removeScheduledNotifications(toRemove)
    }
    
    func removeReminderNotifications() {
        var reminderGroups = [RemindersGroup]()
        CoreDataStack.shared.performAndWait { context in
            let request = RemindersGroup.remindersGroupFetchRequest()
            request.predicate = NSPredicate(format: "mission.archivedAt == nil")
            do {
                reminderGroups = try context.fetch(request)
            } catch {
                print("Failed to retrive missions and folders")
            }
        }
        let notificationsToRemove = reminderGroups.map { $0.notificationRequestId }
        removeScheduledNotifications(notificationsToRemove)
    }
    
    
}
