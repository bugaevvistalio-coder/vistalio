//
//  AchievementViewController.swift
//  Vistalio
//
//  Created by Julia Konkova on 20.11.2026.
//

import UIKit

class AchievementViewController: UIViewController {
    
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var navBar: UIView!
    
    @IBOutlet weak var mainStackView: UIStackView!
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleButton: UIButton!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var progressStackView: UIStackView!
    
    var achievement: Achievement!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        backButton.setShadow(offset: CGSize(width: 0, height: 0), radius: 10, cornerRadius: 20, shadowOpacity: 0.1, bounds: CGRect(x: 0, y: 0, width: 40, height: 40))
        
        navBar.layer.cornerRadius = 30
        navBar.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        navBar.setShadow(offset: CGSize(width: 0, height: 0), radius: 10, cornerRadius: 30, shadowOpacity: 0.1)
        
        mainStackView.setCustomSpacing(16, after: imageView)
        mainStackView.setCustomSpacing(0, after: titleLabel)
        
        displayAchievement()
        
        NotificationCenter.default.addObserver(self, selector: #selector(onAchievementUpdated(notification:)), name: .achievementUpdated, object: nil)
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self, name: .achievementUpdated, object: nil)
    }
    
    private func displayAchievement() {
        imageView.image = UIImage(named: achievement.imageName)
        titleLabel.text = achievement.title
        
        if let date = achievement.unlockDate {
            mainStackView.setCustomSpacing(8, after: subtitleButton)
            progressStackView.isHidden = true
            dateLabel.superview!.isHidden = false
            
            let df = DateFormatter()
            df.dateFormat = "d MMM yyyy"
            df.locale = Locale(identifier: "ru_RU")
            dateLabel.text = df.string(from: date).replacingOccurrences(of: ".", with: "")
            
            setAlpha(1)
        } else {
            mainStackView.setCustomSpacing(32, after: subtitleButton)
            setAlpha(0.5)
            dateLabel.superview!.isHidden = true
            displayProgress()
        }
        
        if achievement.action == .onboarding {
            subtitleButton.alpha = 1
            subtitleButton.setTitleColor(.highlightBlue, for: .normal)
            subtitleButton.setTitle(achievement.subtitle + " →", for: .normal)
        } else {
            subtitleButton.isUserInteractionEnabled = false
            subtitleButton.setTitle(achievement.subtitle, for: .normal)
        }
    }
    
    private func setAlpha(_ alpha: CGFloat) {
        imageView.alpha = alpha
        titleLabel.alpha = alpha
        subtitleButton.alpha = alpha
    }
    
    private func displayProgress() {
        guard let count = achievement.count, count > 0 else {
            progressStackView.isHidden = true
            return
        }
        
        progressStackView.subviews.forEach {
            $0.removeFromSuperview()
        }
        
        let progress = achievement.progress
        
        for i in 0..<count {
            let v = UIView()
            v.translatesAutoresizingMaskIntoConstraints = false
            v.backgroundColor = i < progress ? .highlightBlue : .textGrey10
            progressStackView.addArrangedSubview(v)
            
            NSLayoutConstraint.activate([
                v.widthAnchor.constraint(equalToConstant: 34),
                v.heightAnchor.constraint(equalToConstant: 4)
            ])
        }
    }
    
    @IBAction func backTapped(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
    
    @IBAction func onboardingTapped(_ sender: Any) {
        print("Show onboarding")
    }
    
    @objc func onAchievementUpdated(notification: Notification) {
        if let a = notification.object as? Achievement, a.id == achievement.id {
            displayAchievement()
        }
    }
}
