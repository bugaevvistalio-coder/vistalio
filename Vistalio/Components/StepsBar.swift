//
//  StepsBar.swift
//  Vistalio
//
//  Created by Julia Konkova on 06.12.2026.
//

import UIKit

struct StepsBarData {
    let count: Int
    let min: Int
    let max: Int
    let weekday: Int
}

class StepsBar: UIView {
    
    @IBOutlet private weak var barView: UIView!
    @IBOutlet private weak var barHeight: NSLayoutConstraint!
    @IBOutlet private weak var insideLabel: UILabel!
    @IBOutlet private weak var outsideLabel: UILabel!
    @IBOutlet private weak var batteryImageView: UIImageView!
    @IBOutlet private weak var weekdayLabel: UILabel!
    
    @IBInspectable var barMaxHeight: Int = 100
    var barWidth: Int = 50

    private var view: UIView!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        view = xibSetup()
        setup()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        view = xibSetup()
        setup()
    }
    
    func setup() {
        barView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        barView.layer.borderWidth = 2
    }
    
    var data: StepsBarData! {
        didSet {
            barView.layer.cornerRadius = data.count == 0 ? 0 : 10
            
            let fraction = data.max > 0 ? CGFloat(data.count) / CGFloat(data.max) : 0
            barHeight.constant = fraction * CGFloat(barMaxHeight - 2) + 2
            
            let bounds = CGRect(x: 0, y: 0, width: Int(bounds.width), height: Int(barHeight.constant))
            
            if data.count == data.max && data.max != data.min {
                batteryImageView.isHidden = false
                batteryImageView.image = .batteryHigh
                barView.layer.borderColor = UIColor.brightGreen.cgColor
                barView.setGradientLayer(colors: [.brightGreen.withAlphaComponent(0.3), .bgGrey.withAlphaComponent(0.3)], startPoint: CGPoint(x: 0.5, y: 0.0), endPoint: CGPoint(x: 0.5, y: 1.0), cornerRadius: 10, bounds: bounds)
            } else if data.count == data.min && (data.min == 0 || data.max != data.min) {
                batteryImageView.isHidden = false
                batteryImageView.image = .batteryLow
                barView.layer.borderColor = UIColor.brightOrange.cgColor
                if data.count == 0 {
                    barView.removeGradientLayer()
                } else {
                    barView.setGradientLayer(colors: [.brightOrange.withAlphaComponent(0.3), .bgGrey.withAlphaComponent(0.3)], startPoint: CGPoint(x: 0.5, y: 0.0), endPoint: CGPoint(x: 0.5, y: 1.0), cornerRadius: 10, bounds: bounds)
                }
            } else {
                batteryImageView.isHidden = true
                barView.layer.borderColor = UIColor.highlightBlue.cgColor
                barView.setGradientLayer(colors: [.highlightBlue.withAlphaComponent(0.3), .bgGrey.withAlphaComponent(0.3)], startPoint: CGPoint(x: 0.5, y: 0.0), endPoint: CGPoint(x: 0.5, y: 1.0), cornerRadius: 10, bounds: bounds)
            }
            
            insideLabel.text = "\(data.count)"
            outsideLabel.text = "\(data.count)"
            
            if barHeight.constant < 26 {
                insideLabel.isHidden = true
                outsideLabel.isHidden = false
            } else {
                insideLabel.isHidden = false
                outsideLabel.isHidden = true
            }
            
            weekdayLabel.text = weekdayShortName(for: data.weekday)
        }
    }
}
