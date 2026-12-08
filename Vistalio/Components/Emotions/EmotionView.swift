//
//  EmotionView.swift
//  Vistalio
//
//  Created by Julia Konkova on 29.07.2026.
//

import UIKit

class EmotionView: UIView {
    
    @IBOutlet weak var emotionImageView: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var borderView: UIView!
    @IBOutlet weak var bgView: UIView!
    @IBOutlet weak var outerView: RoundedView!
    
    @IBOutlet weak var imageWidth: NSLayoutConstraint!
    @IBOutlet weak var imageLeading: NSLayoutConstraint!
    @IBOutlet weak var imageTrailing: NSLayoutConstraint!
    @IBOutlet weak var labelTrailing: NSLayoutConstraint!
    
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
    
    private func setup() {
        view.backgroundColor = .clear
    }
    
    @IBInspectable var height: CGFloat = 32
    var fixedWidth: CGFloat = 0
    
    @IBInspectable var imageSize: CGFloat = 20 {
        didSet {
            imageWidth.constant = imageSize
        }
    }
    @IBInspectable var imageLeft: CGFloat = 4 {
        didSet {
            imageLeading.constant = imageLeft
        }
    }
    @IBInspectable var imageRight: CGFloat = 6 {
        didSet {
            imageTrailing.constant = imageRight
        }
    }
    @IBInspectable var labelRight: CGFloat = 6 {
        didSet {
            labelTrailing.constant = labelRight
        }
    }
    @IBInspectable var fontSize: CGFloat = 12 {
        didSet {
            nameLabel.font = UIFont.systemFont(ofSize: fontSize, weight: .semibold)
        }
    }
    
    var emotion: MissionEmotion! {
        didSet {
            let nameAndImage = emotion.nameAndImage
            let margins = imageLeft + imageSize + imageRight + labelRight
            let textWidth = (fixedWidth > 0) ? (fixedWidth - margins - 6) : nameAndImage.0.width(withHeight: 15, font: nameLabel.font)
            
            let colors = emotion.colors
            bgView.setGradientLayer(colors: colors.0, startPoint: CGPoint(x: 0.5, y: 0.0), endPoint: CGPoint(x: 0.5, y: 1.0), cornerRadius: (height - 6)/2, bounds: CGRect(x: 0, y: 0, width: textWidth + margins, height: height - 6))
            borderView.setGradientLayer(colors: colors.1, startPoint: CGPoint(x: 0.5, y: 0.0), endPoint: CGPoint(x: 0.5, y: 1.0), cornerRadius: (height - 4)/2, bounds: CGRect(x: 0, y: 0, width: textWidth + margins + 2, height: height - 4))
            borderView.setShadow(offset: CGSize(width: 0, height: 1.24), radius: 1.24, cornerRadius: (height - 4)/2, shadowOpacity: 0.12)
            
            outerView.layer.borderColor = colors.2.cgColor
            outerView.layer.cornerRadius = height / 2
            
            nameLabel.text = nameAndImage.0
            emotionImageView.image = nameAndImage.1
        }
    }
    
    var width: CGFloat {
        let margins = imageLeft + imageSize + imageRight + labelRight
        return margins + 6 + (nameLabel.text?.width(withHeight: 15, font: nameLabel.font) ?? 0)
    }
}
