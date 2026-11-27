//
//  SettingsViewController.swift
//  Vistalio
//
//  Created by Julia Konkova on 24.11.2026.
//

import UIKit

class SettingsViewController: UIViewController {
    
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var navBar: UIView!
    
    @IBOutlet weak var tableView: UITableView!
    
    private let texts = ["Уведомления на телефон", "О приложении", "Связаться с нами", "Оценить приложение"]
    private let emailSender = EmailSender()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        backButton.setShadow(offset: CGSize(width: 0, height: 0), radius: 10, cornerRadius: 20, shadowOpacity: 0.1, bounds: CGRect(x: 0, y: 0, width: 40, height: 40))
        
        navBar.layer.cornerRadius = 30
        navBar.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        navBar.setShadow(offset: CGSize(width: 0, height: 0), radius: 10, cornerRadius: 30, shadowOpacity: 0.1)
        
        tableView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 50, right: 0)
    }
    
    @IBAction func backTapped(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
    
    @IBAction func policyTapped(_ sender: Any) {
        guard let url = URL(string: "https://vistalio.tilda.ws/privacypolicy"), UIApplication.shared.canOpenURL(url) else {
            return
        }
        
        UIApplication.shared.open(url)
    }
}

extension SettingsViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 4
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "SettingCell", for: indexPath)
        
        let label = cell.viewWithTag(1) as! UILabel
        label.text = texts[indexPath.row]
        
        let imageView = cell.viewWithTag(2) as! UIImageView
        if imageView.layer.cornerRadius == 0 {
            imageView.setShadow(offset: CGSize(width: 0, height: 0), radius: 10, cornerRadius: 12, shadowOpacity: 0.1, bounds: CGRect(x: 0, y: 0, width: 24, height: 24))
        }
        
        let separator = cell.viewWithTag(3)!
        separator.isHidden = indexPath.row == 3
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: false)
        if indexPath.row == 0 {
            let vc = storyboard!.instantiateViewController(withIdentifier: "NotificationSettingsVC") as! NotificationSettingsViewController
            presentFullScreen(vc)
        } else if indexPath.row == 1 {
            let vc = storyboard!.instantiateViewController(withIdentifier: "AboutVC")
            navigationController?.pushViewController(vc, animated: true)
        } else if indexPath.row == 2 {
            emailSender.sendEmail(from: self, to: "info@vistalio.com")
        } else if indexPath.row == 3 {
            let urlString = "https://apps.apple.com/app/id1632381333"
            guard let url = URL(string: urlString) else { return }
                
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
            }
        }
    }
}
