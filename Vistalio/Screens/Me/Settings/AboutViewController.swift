//
//  AboutViewController.swift
//  Vistalio
//
//  Created by Julia Konkova on 27.11.2026.
//

import UIKit

class AboutViewController: UIViewController {
    
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var topBar: UIView!
    @IBOutlet weak var scrollView: UIScrollView!
    
    @IBOutlet weak var appIconView: UIImageView!
    @IBOutlet weak var dataAndPrivacyLabel: UILabel!
    @IBOutlet weak var authorTextView: GrowingTextView!
    @IBOutlet weak var versionLabel: UILabel!
    
    @IBOutlet weak var arrow1: UIImageView!
    @IBOutlet weak var arrow2: UIImageView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        backButton.setShadow(offset: CGSize(width: 0, height: 0), radius: 10, cornerRadius: 20, shadowOpacity: 0.1, bounds: CGRect(x: 0, y: 0, width: 40, height: 40))
        appIconView.setShadow(offset: CGSize(width: 0, height: 6), radius: 16, cornerRadius: 20, shadowOpacity: 0.13, bounds: CGRect(x: 0, y: 0, width: 90, height: 90))
        arrow1.setShadow(offset: CGSize(width: 0, height: 0), radius: 10, cornerRadius: 12, shadowOpacity: 0.1, bounds: CGRect(x: 0, y: 0, width: 24, height: 24))
        arrow2.setShadow(offset: CGSize(width: 0, height: 0), radius: 10, cornerRadius: 12, shadowOpacity: 0.1, bounds: CGRect(x: 0, y: 0, width: 24, height: 24))
        
        topBar.layer.cornerRadius = 30
        topBar.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        topBar.setShadow(offset: CGSize(width: 0, height: 0), radius: 10, cornerRadius: 30, shadowOpacity: 0.1)
        
        scrollView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 50, right: 0)
        
        dataAndPrivacyLabel.superview?.isHidden = true
        
        authorTextView.textContainerInset = UIEdgeInsets(top: 24, left: 26, bottom: 24, right: 26)
        authorTextView.textContainer.lineFragmentPadding = 0
        authorTextView.isEditable = false
        authorTextView.isSelectable = true
        authorTextView.dataDetectorTypes = .link
        authorTextView.linkTextAttributes = [
            .foregroundColor: UIColor.highlightBlue,
            .underlineStyle: NSUnderlineStyle.single.rawValue
        ]
        
        arrow1.transform = CGAffineTransform(rotationAngle: .pi / 2)
        arrow2.transform = CGAffineTransform(rotationAngle: -.pi / 2)
        
        versionLabel.text = "Версия \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")"
    }
    
    @IBAction func backTapped(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
    
    @IBAction func dataAndPrivacyTapped(_ sender: Any) {
        if dataAndPrivacyLabel.superview!.isHidden {
            dataAndPrivacyLabel.superview?.isHidden = false
            authorTextView.isHidden = true
            arrow1.transform = CGAffineTransform(rotationAngle: -.pi / 2)
            arrow2.transform = CGAffineTransform(rotationAngle: .pi / 2)
            DispatchQueue.main.async {
                self.scrollView.scrollToViewBottom(self.dataAndPrivacyLabel.superview!)
            }
        } else {
            dataAndPrivacyLabel.superview?.isHidden = true
            arrow1.transform = CGAffineTransform(rotationAngle: .pi / 2)
        }
    }
    
    @IBAction func authorTapped(_ sender: Any) {
        if authorTextView.isHidden {
            dataAndPrivacyLabel.superview?.isHidden = true
            authorTextView.isHidden = false
            arrow1.transform = CGAffineTransform(rotationAngle: .pi / 2)
            arrow2.transform = CGAffineTransform(rotationAngle: -.pi / 2)
            DispatchQueue.main.async {
                self.scrollView.scrollToViewBottom(self.authorTextView)
            }
        } else {
            authorTextView.isHidden = true
            arrow2.transform = CGAffineTransform(rotationAngle: .pi / 2)
        }
    }
}
