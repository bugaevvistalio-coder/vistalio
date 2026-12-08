//
//  MissionStatsView.swift
//  Vistalio
//
//  Created by Julia Konkova on 04.12.2026.
//

import UIKit

class MissionStatsView: UIView {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var percentsLabel: UILabel!
    
    var stats: TopMissionEmotionStat! {
        didSet {
            imageView.displayMissionCover(mission: stats.mission)
            nameLabel.text = stats.mission.name
            percentsLabel.text = "\(stats.percentage)%"
        }
    }
}
