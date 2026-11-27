//
//  MeViewController.swift
//  Vistalio
//
//  Created by Julia Konkova on 19.11.2026.
//

import UIKit

class MeViewController: UIViewController {
    
    @IBOutlet weak var headerUnderlayView: UIView!
    @IBOutlet weak var achievementsButton: UIButton!
    @IBOutlet weak var achievementsCollectionView: UICollectionView!
    @IBOutlet weak var achievementsGradientView: UIView!
    
    private var achievements = [Achievement]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        headerUnderlayView.setShadow(offset: CGSize(width: 0, height: 0), radius: 10, cornerRadius: 30, shadowOpacity: 0.1)
        achievementsButton.setShadow(offset: CGSize(width: 0, height: 0), radius: 10, cornerRadius: 20, shadowOpacity: 0.1, bounds: CGRect(x: 0, y: 0, width: 40, height: 40))
        achievementsGradientView.setGradientLayer(colors: [.bgGrey.withAlphaComponent(0.01), .bgGrey], startPoint: CGPoint(x: 0.0, y: 0.5), endPoint: CGPoint(x: 1.0, y: 0.5), cornerRadius: 0, bounds: CGRect(x: 0, y: 0, width: 100, height: 68))
        
        achievements = AchievementsHolder.shared.achievementsSorted
    }
}

extension MeViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return achievements.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "AchievementCell", for: indexPath)
        let achievement = achievements[indexPath.row]
        
        let imageView =  cell.viewWithTag(1) as! UIImageView
        imageView.image = UIImage(named: achievement.imageName)
        imageView.alpha = achievement.unlockDate != nil ? 1 : 0.5
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let vc = storyboard!.instantiateViewController(withIdentifier: "AchievementVC") as! AchievementViewController
        vc.achievement = achievements[indexPath.row]
        navigationController?.pushViewController(vc, animated: true)
    }
}
