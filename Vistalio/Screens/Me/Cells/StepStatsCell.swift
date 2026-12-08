//
//  StepStatsCell.swift
//  Vistalio
//
//  Created by Julia Konkova on 07.12.2026.
//

import UIKit

class StepStatsCell: UICollectionViewCell {
    
    @IBOutlet weak var bar1: StepsBar!
    @IBOutlet weak var bar2: StepsBar!
    @IBOutlet weak var bar3: StepsBar!
    @IBOutlet weak var bar4: StepsBar!
    @IBOutlet weak var bar5: StepsBar!
    @IBOutlet weak var bar6: StepsBar!
    @IBOutlet weak var bar7: StepsBar!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
    }
    
    var days: [DailyStepsStat]! {
        didSet {
            if days.count != 7 {
                return
            }
            let sorted = days.sorted { $0.count < $1.count }
            let min = sorted.first!.count
            let max = sorted.last!.count
            let bars = [bar1, bar2, bar3, bar4, bar5, bar6, bar7]
            days.enumerated().forEach { i, day in
                bars[i]?.data = StepsBarData(count: day.count, min: min, max: max, weekday: i)
            }
        }
    }
    
    var weekOffset: Int = 0 {
        didSet {
            var calendar = Calendar(identifier: .gregorian)
            calendar.firstWeekday = 2 // Неделя начинается с понедельника
            
            let now = Date().startOfDay
            
            // 1. Сдвигаем текущую дату на нужное количество недель (0, -1, -2...)
            guard let shiftedDate = calendar.date(byAdding: .weekOfYear, value: weekOffset, to: now),
                  // 2. Находим начало этой недели (понедельник 00:00:00)
                  let weekInterval = calendar.dateInterval(of: .weekOfYear, for: shiftedDate) else {
                return
            }
            
            let startOfWeek = weekInterval.start
            // Конец недели — воскресенье (startOfWeek + 6 дней)
            guard let startOfNextWeek = calendar.date(byAdding: .day, value: 7, to: startOfWeek) else {
                return
            }
        }
    }
}
