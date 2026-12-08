//
//  StatsProvider.swift
//  Vistalio
//
//  Created by Julia Konkova on 04.12.2026.
//

import Foundation
import CoreData

struct TopMissionEmotionStat {
    let mission: Mission
    let percentage: Int // Целый процент от общего числа эмоций этой группы (0...100)
}

class DailyStepsStat {
    let date: Date   // Начало дня (00:00:00) в локальном часовом поясе
    var count: Int   // Количество ImplementedStep за этот день
    
    init(date: Date, count: Int) {
        self.date = date
        self.count = count
    }
}

class StatsProvider {
    
    class func getEmotionsPercents() -> [EmotionSlice] {
        var results: [[String: Any]]?
        
        CoreDataStack.shared.performAndWait { context in
            let request = NSFetchRequest<NSFetchRequestResult>(entityName: "MissionNoteEmotion")
            request.resultType = .dictionaryResultType
            request.propertiesToFetch = ["emotion"]
            request.predicate = NSPredicate(format: "emotion != nil AND emotion != %@", "")
            
            results = try? context.fetch(request) as? [[String: Any]]
        }
        
        guard let results = results else {
            return []
        }
        
        // 2. Преобразуем каждую строку в одну из 4 групп MissionEmotion
        let groups: [EmotionGroup] = results.compactMap { dict in
            guard let rawValue = dict["emotion"] as? String else { return nil }
            return MissionEmotion(rawValue: rawValue)?.group
        }
        
        let total = groups.count
        guard total > 0 else { return [] }
        
        // 3. Считаем количество записей в каждой группе
        let countsByGroup = Dictionary(grouping: groups, by: { $0 })
            .mapValues(\.count)
        return countsByGroup .sorted { $0.value > $1.value }
            .map { group, count in
                let percentage = (CGFloat(count) / CGFloat(total)) * 100
                return EmotionSlice(emotion: group.emotions.first!, value: percentage)
            }
    }

    class func fetchTopMissions(
        for group: EmotionGroup
    ) -> [TopMissionEmotionStat] {
        
        var items = [MissionNoteEmotion]()
        
        CoreDataStack.shared.performAndWait { context in
            let request = MissionNoteEmotion.noteEmotionFetchRequest()
            
            // 1. Фильтруем сразу на уровне базы только эмоции заданной группы, привязанные к миссии
            request.predicate = NSPredicate(
                format: "emotion IN %@ AND note.step.block.mission != nil",
                group.emotions.map { $0.rawValue }
            )
            
            // 2. Предзагружаем цепочку связей одним запросом, чтобы избежать тормозов N+1 при группировке
            request.relationshipKeyPathsForPrefetching = [
                "note",
                "note.step",
                "note.step.block",
                "note.step.block.mission"
            ]
            
            items = (try? context.fetch(request)) ?? []
        }
        
        if items.isEmpty {
            return []
        }
        
        // Общее количество эмоций заданной группы по всем миссиям (знаменатель для расчёта процентов)
        let totalInGroup = items.count
        
        // 3. Группируем по миссии
        let groupedByMission = Dictionary(grouping: items) { item in
            item.note.step?.block.mission
        }
        
        // 4. Сортируем миссии по убыванию количества эмоций и берём топ-3
        let topThree = groupedByMission
            .compactMap { mission, emotions -> (mission: Mission, count: Int)? in
                guard let mission else { return nil }
                return (mission: mission, count: emotions.count)
            }
            .sorted { $0.count > $1.count }
            .prefix(3)
        
        // 5. Считаем процент каждой из топ-3 миссий от общего количества эмоций этой группы
        return topThree.map { entry in
            let exactPercent = (Double(entry.count) / Double(totalInGroup)) * 100.0
            let roundedPercent = Int(exactPercent.rounded())
            return TopMissionEmotionStat(
                mission: entry.mission,
                percentage: roundedPercent
            )
        }
    }

    class func fetchDailyImplementedSteps(
        from startDate: Date,
        to endDate: Date
    ) -> [DailyStepsStat] {
        let calendar = Calendar.current
        
        // 1. Выравниваем границы интервала по локальным календарным суткам
        let startOfFirstDay = calendar.startOfDay(for: startDate)
        let startOfLastDay = calendar.startOfDay(for: endDate)
        
        // Верхняя граница — начало дня, следующего за endDate (не включительно)
        guard startOfFirstDay <= startOfLastDay,
              let exclusiveEndDate = calendar.date(byAdding: .day, value: 1, to: startOfLastDay) else {
            return []
        }
        
        // 2. Забираем из Core Data только поле `actionDate` за этот интервал
        let request = NSFetchRequest<NSFetchRequestResult>(entityName: "ImplementedStep")
        request.resultType = .dictionaryResultType
        request.propertiesToFetch = ["actionDate"]
        request.predicate = NSPredicate(
            format: "actionDate >= %@ AND actionDate < %@",
            startOfFirstDay as NSDate,
            exclusiveEndDate as NSDate
        )
        
        var results = [[String: Any]]()
        
        CoreDataStack.shared.performAndWait { context in
            results = (try? context.fetch(request) as? [[String: Any]]) ?? []
        }
        
        // 3. Группируем по локальному дню (`startOfDay`) и считаем количество
        var countsByDay: [Date: Int] = [:]
        for dict in results {
            guard let actionDate = dict["actionDate"] as? Date else { continue }
            let day = calendar.startOfDay(for: actionDate)
            countsByDay[day, default: 0] += 1
        }
        
        // 4. Формируем итоговый массив на каждую дату интервала по порядку (включая дни с 0)
        var dailyStats: [DailyStepsStat] = []
        var currentDay = startOfFirstDay
        
        while currentDay <= startOfLastDay {
            let count = countsByDay[currentDay] ?? 0
            dailyStats.append(DailyStepsStat(date: currentDay, count: count))
            
            guard let nextDay = calendar.date(byAdding: .day, value: 1, to: currentDay) else { break }
            currentDay = nextDay
        }
        
        return dailyStats
    }
}
