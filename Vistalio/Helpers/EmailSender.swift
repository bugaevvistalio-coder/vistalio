//
//  EmailSender.swift
//  Vistalio
//
//  Created by Julia Konkova on 24.11.2026.
//

import UIKit
import MessageUI

final class EmailSender: NSObject, MFMailComposeViewControllerDelegate {
    
    /// Опциональный колбэк, который сработает после закрытия окна почты
    var onComplete: ((MFMailComposeResult) -> Void)?
    
    /// Открывает окно отправки письма с переданного контроллера
    func sendEmail(
        from viewController: UIViewController,
        to recipient: String,
        subject: String = "",
        body: String = ""
    ) {
        if MFMailComposeViewController.canSendMail() {
            let mailComposer = MFMailComposeViewController()
            mailComposer.mailComposeDelegate = self
            mailComposer.setToRecipients([recipient])
            mailComposer.setSubject(subject)
            mailComposer.setMessageBody(body, isHTML: false)
            
            viewController.present(mailComposer, animated: true)
        } else {
            openMailtoFallback(from: viewController, recipient: recipient, subject: subject, body: body)
        }
    }
    
    // MARK: - Private Helpers
    
    private func openMailtoFallback(
        from viewController: UIViewController,
        recipient: String,
        subject: String,
        body: String
    ) {
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = recipient
        components.queryItems = [
            URLQueryItem(name: "subject", value: subject),
            URLQueryItem(name: "body", value: body)
        ]
        
        if let mailtoURL = components.url, UIApplication.shared.canOpenURL(mailtoURL) {
            UIApplication.shared.open(mailtoURL)
        } else {
            showNoMailAlert(from: viewController, recipient: recipient)
        }
    }
    
    private func showNoMailAlert(from viewController: UIViewController, recipient: String) {
        let alert = UIAlertController(
            title: "Почтовый клиент не найден",
            message: "Вы можете написать нам на адрес: \(recipient)",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Скопировать адрес", style: .default) { _ in
            UIPasteboard.general.string = recipient
        })
        alert.addAction(UIAlertAction(title: "ОК", style: .cancel))
        
        viewController.present(alert, animated: true)
    }
    
    // MARK: - MFMailComposeViewControllerDelegate
    
    func mailComposeController(
        _ controller: MFMailComposeViewController,
        didFinishWith result: MFMailComposeResult,
        error: Error?
    ) {
        controller.dismiss(animated: true) { [weak self] in
            self?.onComplete?(result)
        }
    }
}
