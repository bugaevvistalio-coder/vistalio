//
//  Helpers.swift
//  Vistalio
//
//  Created by Julia Konkova on 04.12.2026.
//

import Foundation

func roundedPercentages(from values: [CGFloat]) -> [Int] {
    let total = values.reduce(0, +)
    guard total > 0 else {
        return Array(repeating: 0, count: values.count)
    }
    
    // 1. Вычисляем точные проценты
    let exactPercentages = values.map { ($0 / total) * 100.0 }
    
    // 2. Берём целую часть (округление вниз) для каждого элемента
    var integers = exactPercentages.map { Int(floor($0)) }
    
    // 3. Считаем, сколько процентов не хватает до 100 (от 0 до values.count - 1)
    let remainderToDistribute = 100 - integers.reduce(0, +)
    guard remainderToDistribute > 0 else { return integers }
    
    // 4. Сортируем индексы по убыванию дробной части (остатка)
    // Например, 33.67% (остаток 0.67) получит +1% раньше, чем 33.33% (остаток 0.33)
    let indicesByLargestRemainder = exactPercentages.enumerated()
        .map { index, value in
            (index: index, remainder: value - floor(value))
        }
        .sorted { $0.remainder > $1.remainder }
        .map(\.index)
    
    // 5. Раздаём недостающие единицы тем элементам, у которых был самый большой дробный хвост
    for i in 0..<min(remainderToDistribute, indicesByLargestRemainder.count) {
        let targetIndex = indicesByLargestRemainder[i]
        integers[targetIndex] += 1
    }
    
    return integers
}

func formattedWeekRange(weekOffset: Int) -> String {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "ru_RU")
    calendar.firstWeekday = 2 // Неделя начинается с понедельника
    
    let now = Date()
    
    // 1. Сдвигаем текущую дату на нужное количество недель (0, -1, -2...)
    guard let shiftedDate = calendar.date(byAdding: .weekOfYear, value: weekOffset, to: now),
          // 2. Находим начало этой недели (понедельник 00:00:00)
          let weekInterval = calendar.dateInterval(of: .weekOfYear, for: shiftedDate) else {
        return ""
    }
    
    let startOfWeek = weekInterval.start
    // Конец недели — воскресенье (startOfWeek + 6 дней)
    guard let endOfWeek = calendar.date(byAdding: .day, value: 6, to: startOfWeek) else {
        return ""
    }
    
    // 3. Форматируем даты в вид "10 сент 2025"
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "ru_RU")
    formatter.dateFormat = "d MMM yyyy"
    // Убираем точку после сокращённого месяца ("сент." -> "сент"), если нужно
    let startString = formatter.string(from: startOfWeek).replacingOccurrences(of: ".", with: "")
    let endString = formatter.string(from: endOfWeek).replacingOccurrences(of: ".", with: "")
    
    return "\(startString) – \(endString)"
}

func weekdayShortName(for index: Int) -> String {
    guard (0...6).contains(index) else { return "" }
    
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "ru_RU")
    
    // В Foundation массив shortWeekdaySymbols начинается с воскресенья [Вс, Пн, Вт, Ср, Чт, Пт, Сб]
    // Сдвигаем индекс так, чтобы 0 стал понедельником
    let symbols = calendar.shortWeekdaySymbols
    let shiftedIndex = (index + 1) % 7
    
    return symbols[shiftedIndex].capitalized // "Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс"
}
