//
//  UIStackView+Utils.swift
//  Vistalio
//
//  Created by Julia Konkova on 27.04.2026.
//

import UIKit

extension UIStackView {
    
    func addNotification(text: String, secondaryText: String? = nil, mission: Mission? = nil, onTapped: (() -> ())? = nil) {
        let notificationView = NotificationView()
        notificationView.translatesAutoresizingMaskIntoConstraints = false
        addArrangedSubview(notificationView)
        
        notificationView.text = text
        notificationView.secondaryText = secondaryText
        notificationView.mission = mission
        notificationView.onTapped = onTapped
    }
    
    func addNotification(text: String, secondaryText: String? = nil, image: UIImage, onTapped: (() -> ())? = nil) {
        let notificationView = NotificationView()
        notificationView.translatesAutoresizingMaskIntoConstraints = false
        addArrangedSubview(notificationView)
        
        notificationView.text = text
        notificationView.secondaryText = secondaryText
        notificationView.image = image
        notificationView.onTapped = onTapped
    }
}
