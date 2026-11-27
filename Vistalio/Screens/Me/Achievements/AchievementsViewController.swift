//
//  AchievementsViewController.swift
//  Vistalio
//
//  Created by Julia Konkova on 20.11.2026.
//

import UIKit

class AchievementsViewController: UIViewController {
    
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var navBar: UIView!
    @IBOutlet weak var collectionView: UICollectionView!
    
    private var achievements = [Achievement]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        backButton.setShadow(offset: CGSize(width: 0, height: 0), radius: 10, cornerRadius: 20, shadowOpacity: 0.1, bounds: CGRect(x: 0, y: 0, width: 40, height: 40))
        
        navBar.layer.cornerRadius = 30
        navBar.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        navBar.setShadow(offset: CGSize(width: 0, height: 0), radius: 10, cornerRadius: 30, shadowOpacity: 0.1)
        
        collectionView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 50, right: 0)
        
        achievements = AchievementsHolder.shared.achievementsSorted
        
        NotificationCenter.default.addObserver(self, selector: #selector(onAchievementUpdated(notification:)), name: .achievementUpdated, object: nil)
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self, name: .achievementUpdated, object: nil)
    }
    
    @IBAction func backTapped(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
    
    @objc func onAchievementUpdated(notification: Notification) {
        achievements = AchievementsHolder.shared.achievementsSorted
        collectionView.reloadData()
    }
}

extension AchievementsViewController: UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return achievements.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "AchievementCell", for: indexPath)
        let achievement = achievements[indexPath.row]
        
        let imageView = cell.viewWithTag(1) as! UIImageView
        imageView.image = UIImage(named: achievement.imageName)
        
        let titleLabel = cell.viewWithTag(2) as! UILabel
        titleLabel.text = achievement.title
        
        let subtitleLabel = cell.viewWithTag(3) as! UILabel
        subtitleLabel.text = achievement.subtitle
        
        cell.contentView.alpha = achievement.unlockDate != nil ? 1 : 0.5
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let vc = storyboard!.instantiateViewController(withIdentifier: "AchievementVC") as! AchievementViewController
        vc.achievement = achievements[indexPath.row]
        navigationController?.pushViewController(vc, animated: true)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = (UIScreen.main.bounds.width - 24)/2
        return CGSize(width: width, height: 240)
    }
}

