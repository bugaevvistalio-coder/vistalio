//
//  EmotionPieChartView.swift
//  Vistalio
//
//  Created by Julia Konkova on 28.11.2026.
//

import UIKit

struct EmotionSlice {
    let emotion: MissionEmotion
    let value: CGFloat
    
    init(
        emotion: MissionEmotion,
        value: CGFloat
    ) {
        self.emotion = emotion
        self.value = value
    }
}

final class EmotionPieChartView: UIView {
    
    var iconSize: CGSize = CGSize(width: 24, height: 24)
    var separatorWidth: CGFloat = 3.0       // Толщина светлого внутреннего канта и разделителя
    var separatorShadowWidth: CGFloat = 3.0 // Толщина тени от разделителя
    var rimThickness: CGFloat = 3.0         // Толщина внешнего цветного ободка по краю
    
    private var slices: [EmotionSlice] = []
    private var iconViews: [UIImageView] = []
    
    func configure(with slices: [EmotionSlice]) {
        self.slices = slices.filter { $0.value > 0 }
        setNeedsLayout()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        redrawChart()
    }
    
    private func redrawChart() {
        layer.sublayers?.forEach { $0.removeFromSuperlayer() }
        iconViews.forEach { $0.removeFromSuperview() }
        iconViews.removeAll()
        
        let total = slices.reduce(0) { $0 + $1.value }
        guard total > 0, bounds.width > 0, bounds.height > 0 else { return }
        
        let orderedSlices = rotatedStartingFromLargest(slices)
        
        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let radius = min(bounds.width, bounds.height) / 2
        let innerRimEdgeRadius = max(0, radius - rimThickness)
        let innerArcRadius = max(0, innerRimEdgeRadius - separatorWidth / 2)
        let usableRadius = max(0, innerRimEdgeRadius - separatorWidth)
        
        let chartContainerLayer = CALayer()
        chartContainerLayer.frame = bounds
        
        let circleMask = CAShapeLayer()
        circleMask.path = UIBezierPath(
            arcCenter: center,
            radius: radius,
            startAngle: 0,
            endAngle: 2 * .pi,
            clockwise: true
        ).cgPath
        chartContainerLayer.mask = circleMask
        layer.addSublayer(chartContainerLayer)
        
        // 1. Создаём контейнеры секторов с градиентом
        var sliceContainers: [CALayer] = []
        var angles: [(start: CGFloat, end: CGFloat)] = []
        
        var startAngle: CGFloat = 0
        for slice in orderedSlices {
            let sliceAngle = (slice.value / total) * 2 * .pi
            let endAngle = startAngle + sliceAngle
            angles.append((start: startAngle, end: endAngle))
            
            let slicePath = UIBezierPath()
            slicePath.move(to: center)
            slicePath.addArc(withCenter: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: true)
            slicePath.close()
            
            let sliceContainer = CALayer()
            sliceContainer.frame = bounds
            
            let sliceMask = CAShapeLayer()
            sliceMask.path = slicePath.cgPath
            sliceContainer.mask = sliceMask
            
            let fillColors = slice.emotion.colors.0
            let gradientLayer = CAGradientLayer()
            gradientLayer.type = .radial
            gradientLayer.frame = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
            gradientLayer.colors = fillColors.map(\.cgColor)
            if fillColors.count > 1 {
                let step = 1.0 / Double(fillColors.count - 1)
                gradientLayer.locations = (0..<fillColors.count).map { NSNumber(value: Double($0) * step) }
            }
            gradientLayer.startPoint = CGPoint(x: 0.5, y: 0.5)
            gradientLayer.endPoint = CGPoint(x: 1.0, y: 1.0)
            sliceContainer.addSublayer(gradientLayer)
            
            chartContainerLayer.addSublayer(sliceContainer)
            sliceContainers.append(sliceContainer)
            startAngle = endAngle
        }
        
        // 2. Сначала рисуем внутреннюю светлую дугу внутри каждого сектора (ПОД тенями, чтобы тени доходили до самого тёмного ободка)
        for (index, slice) in orderedSlices.enumerated() {
            let innerArcPath = UIBezierPath(
                arcCenter: center,
                radius: innerArcRadius,
                startAngle: angles[index].start,
                endAngle: angles[index].end,
                clockwise: true
            )
            let innerArcLayer = CAShapeLayer()
            innerArcLayer.path = innerArcPath.cgPath
            innerArcLayer.fillColor = UIColor.clear.cgColor
            innerArcLayer.strokeColor = slice.emotion.colors.1[2].cgColor
            innerArcLayer.lineWidth = separatorWidth
            sliceContainers[index].addSublayer(innerArcLayer)
        }

        // 3. Поверх дуг добавляем сначала все СЕПАРАТОРЫ, а затем поверх них — все ТЕНИ
        if orderedSlices.count > 1 {
            let lastIndex = orderedSlices.count - 1
            
            // --- СНАЧАЛА ДОБАВЛЯЕМ ВСЕ СЕПАРАТОРЫ ---
            // Границы большого сектора (index 0)
            addSeparator(to: sliceContainers[0], center: center, radius: innerRimEdgeRadius, angle: angles[0].end, color: orderedSlices[0].emotion.colors.1[2], side: .counterClockwise)
            addSeparator(to: sliceContainers[0], center: center, radius: innerRimEdgeRadius, angle: angles[0].start, color: orderedSlices[0].emotion.colors.1[2], side: .clockwise)
            
            // Сепараторы остальных секторов против часовой стрелки
            if orderedSlices.count > 2 {
                for index in stride(from: lastIndex, through: 2, by: -1) {
                    addSeparator(to: sliceContainers[index], center: center, radius: innerRimEdgeRadius, angle: angles[index].start, color: orderedSlices[index].emotion.colors.1[2], side: .clockwise)
                }
            }
            
            // --- ТЕПЕРЬ ПОВЕРХ СЕПАРАТОРОВ ДОБАВЛЯЕМ ВСЕ ТЕНИ ---
            // Правая граница большого сектора (index 0) -> тень на сектор 1
            addShadow(to: sliceContainers[1], center: center, radius: innerRimEdgeRadius, angle: angles[0].end, side: .clockwise)
            
            // Левая граница большого сектора (index 0) -> тень на последний сектор
            addShadow(to: sliceContainers[lastIndex], center: center, radius: innerRimEdgeRadius, angle: angles[0].start, side: .counterClockwise)
            
            // Каскад теней против часовой стрелки (от lastIndex до 2): каждый отбрасывает тень на index - 1
            if orderedSlices.count > 2 {
                for index in stride(from: lastIndex, through: 2, by: -1) {
                    addShadow(to: sliceContainers[index - 1], center: center, radius: innerRimEdgeRadius, angle: angles[index].start, side: .counterClockwise)
                }
            }
        }
        
        // 4. Сплошной внешний цветной ободок по краю круга
        for (index, slice) in orderedSlices.enumerated() {
            let rimRadius = radius - rimThickness / 2
            let rimPath = UIBezierPath(
                arcCenter: center,
                radius: rimRadius,
                startAngle: angles[index].start,
                endAngle: angles[index].end,
                clockwise: true
            )
            
            let rimLayer = CAShapeLayer()
            rimLayer.path = rimPath.cgPath
            rimLayer.fillColor = UIColor.clear.cgColor
            rimLayer.strokeColor = slice.emotion.colors.2.cgColor
            rimLayer.lineWidth = rimThickness
            chartContainerLayer.addSublayer(rimLayer)
            
            // 5. Размещаем картинку 24×24
            let sliceAngle = angles[index].end - angles[index].start
            let iconDistance = usableRadius * 0.65
            if canPlaceIcon(sliceAngle: sliceAngle, slicesCount: orderedSlices.count, iconDistance: iconDistance, usableRadius: usableRadius) {
                let image = slice.emotion.nameAndImage.1
                let midAngle = angles[index].start + sliceAngle / 2
                let iconCenter = CGPoint(
                    x: center.x + cos(midAngle) * iconDistance,
                    y: center.y + sin(midAngle) * iconDistance
                )
                
                let imageView = UIImageView(image: image)
                imageView.contentMode = .scaleAspectFit
                imageView.frame = CGRect(origin: .zero, size: iconSize)
                imageView.center = iconCenter
                imageView.layer.borderWidth = 1
                imageView.layer.borderColor = UIColor.white.cgColor
                imageView.layer.cornerRadius = 12
                addSubview(imageView)
                iconViews.append(imageView)
            }
        }
    }
    
    // MARK: - Helpers
    
    private enum RaySide {
        case clockwise          // В сторону увеличения угла (по часовой от луча)
        case counterClockwise   // В сторону уменьшения угла (против часовой от луча)
    }
    
    private func addSeparator(
        to container: CALayer,
        center: CGPoint,
        radius: CGFloat,
        angle: CGFloat,
        color: UIColor,
        side: RaySide
    ) {
        let layer = CALayer()
        layer.bounds = CGRect(x: 0, y: 0, width: radius, height: separatorWidth)
        layer.anchorPoint = CGPoint(x: 0, y: side == .clockwise ? 0.0 : 1.0)
        layer.position = center
        layer.transform = CATransform3DMakeRotation(angle, 0, 0, 1)
        layer.backgroundColor = color.cgColor
        container.addSublayer(layer)
        }
        private func addShadow(
        to container: CALayer,
        center: CGPoint,
        radius: CGFloat,
        angle: CGFloat,
        side: RaySide
        ) {
        let gradient = CAGradientLayer()
        gradient.bounds = CGRect(x: 0, y: 0, width: radius, height: separatorShadowWidth)
        gradient.anchorPoint = CGPoint(x: 0, y: side == .clockwise ? 0.0 : 1.0)
        gradient.position = center
        gradient.transform = CATransform3DMakeRotation(angle, 0, 0, 1)
        if side == .clockwise {
        gradient.colors = [
        UIColor.black.withAlphaComponent(0.06).cgColor,
        UIColor.black.withAlphaComponent(0.0).cgColor
        ]
        } else {
        gradient.colors = [
        UIColor.black.withAlphaComponent(0.0).cgColor,
        UIColor.black.withAlphaComponent(0.06).cgColor
        ]
        }
        gradient.startPoint = CGPoint(x: 0.5, y: 0.0)
        gradient.endPoint = CGPoint(x: 0.5, y: 1.0)
        container.addSublayer(gradient)
        }
        private func rotatedStartingFromLargest(_ items: [EmotionSlice]) -> [EmotionSlice] {
        guard let maxIndex = items.enumerated().max(by: { $0.element.value < $1.element.value })?.offset,
        maxIndex > 0 else {
        return items
        }
        return Array(items[maxIndex...]) + Array(items[..<maxIndex])
        }
        private func canPlaceIcon(
        sliceAngle: CGFloat,
        slicesCount: Int,
        iconDistance: CGFloat,
        usableRadius: CGFloat
        ) -> Bool {
        let iconRadius = max(iconSize.width, iconSize.height) / 2 + 1
        let edgeMargin: CGFloat = 0
        guard iconDistance + iconRadius <= usableRadius else {
        return false
        }
        if slicesCount == 1 {
        return usableRadius >= iconRadius
        }
        if sliceAngle < .pi {
        let distanceToSideEdge = iconDistance * sin(sliceAngle / 2)
        return distanceToSideEdge >= (iconRadius + edgeMargin)
        }
        return iconDistance >= (iconRadius + edgeMargin)
        }
        }
