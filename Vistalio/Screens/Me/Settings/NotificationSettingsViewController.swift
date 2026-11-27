//
//  NotificationSettingsViewController.swift
//  Vistalio
//
//  Created by Julia Konkova on 24.11.2026.
//

import UIKit

class NotificationSettingsViewController: UIViewController {
    
    @IBOutlet weak var closeButton: UIButton!
    
    @IBOutlet private weak var newStepsSwitch: UIButton!
    @IBOutlet private weak var stepRemindersSwitch: UIButton!
    @IBOutlet private weak var missedStepsSwitch: UIButton!
    @IBOutlet private weak var weeklyStatsSwitch: UIButton!
    
    private var isSystemEnabled: Bool?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        closeButton.setShadow(offset: CGSize(width: 0, height: 0), radius: 10, cornerRadius: 20, shadowOpacity: 0.1, bounds: CGRect(x: 0, y: 0, width: 40, height: 40))
        
        syncSwitchesState()
        
        // Обновляем свитчи, если пользователь сходил в Настройки iOS и вернулся обратно
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleWillEnterForeground),
            name: UIApplication.willEnterForegroundNotification,
            object: nil
        )
    }
    
    deinit {
        print("DEINIT")
    }
    
    @IBAction func closeTapped() {
        dismiss(animated: true)
    }
    
    @objc private func handleWillEnterForeground() {
        syncSwitchesState()
    }
    
    /// Проверяет системные права и выставляет состояние свитчей
    private func syncSwitchesState() {
        UNUserNotificationCenter.current().getNotificationSettings { [weak self] settings in
            switch settings.authorizationStatus {
            case .authorized, .provisional, .ephemeral:
                self?.isSystemEnabled = true
            case .denied:
                self?.isSystemEnabled = false
            case .notDetermined:
                self?.isSystemEnabled = nil
            @unknown default:
                self?.isSystemEnabled = false
            }
            
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.updateSwitches()
            }
        }
    }
    
    private func updateSwitches() {
        if isSystemEnabled ?? false {
            // Системные уведомления включены — берём сохранённые настройки (по умолчанию все true)
            let filters = NotificationSettingsStorage.filters
            self.newStepsSwitch.isSelected = filters.newStepsAndMissions
            self.stepRemindersSwitch.isSelected = filters.stepReminders
            self.missedStepsSwitch.isSelected = filters.missedStepsAndInactivity
            self.weeklyStatsSwitch.isSelected = filters.weeklyStatistics
        } else {
            // Системные уведомления отключены — выключаем все свитчи визуально
            self.newStepsSwitch.isSelected = false
            self.stepRemindersSwitch.isSelected = false
            self.missedStepsSwitch.isSelected = false
            self.weeklyStatsSwitch.isSelected = false
        }
    }
    
    @IBAction func enableAllTapped(_ sender: UIButton) {
        if isSystemEnabled == nil {
            requestSystemPermission { [weak self] in
                self?.enableAll(true)
            }
        } else if isSystemEnabled == true {
            enableAll(true)
        } else {
            showOpenSettingsAlert()
        }
        
    }

    @IBAction private func disableAllTapped(_ sender: UIButton) {
        enableAll(false)
    }
    
    @IBAction private func newStepsTapped(_ sender: UIButton) {
        toggleFilter(button: sender) { filters, newValue in
            filters.newStepsAndMissions = newValue
        }
    }
    
    @IBAction private func stepRemindersTapped(_ sender: UIButton) {
        toggleFilter(button: sender) { filters, newValue in
            filters.stepReminders = newValue
        }
    }
    
    @IBAction private func missedStepsTapped(_ sender: UIButton) {
        toggleFilter(button: sender) { filters, newValue in
            filters.missedStepsAndInactivity = newValue
        }
    }
        
    @IBAction private func weeklyStatsTapped(_ sender: UIButton) {
        toggleFilter(button: sender) { filters, newValue in
            filters.weeklyStatistics = newValue
        }
    }
    
    private func enableAll(_ enable: Bool) {
        var filters = NotificationSettingsStorage.filters
        filters.setAll(enable)
        NotificationSettingsStorage.filters = filters
        updateSwitches()
    }
        
    private func toggleFilter(
        button: UIButton,
        update: @escaping (inout NotificationFilters, Bool) -> Void
    ) {
        let targetState = !button.isSelected
        
        if targetState {
            if isSystemEnabled == nil {
                requestSystemPermission { [weak self] in
                    self?.applyFilterChange(button: button, isEnabled: true, update: update)
                }
            } else if isSystemEnabled == true {
                applyFilterChange(button: button, isEnabled: true, update: update)
            } else {
                showOpenSettingsAlert()
            }
        } else {
            applyFilterChange(button: button, isEnabled: false, update: update)
        }
    }
    
    private func applyFilterChange(
        button: UIButton,
        isEnabled: Bool,
        update: (inout NotificationFilters, Bool) -> Void
    ) {
        var filters = NotificationSettingsStorage.filters
        update(&filters, isEnabled)
        NotificationSettingsStorage.filters = filters
        button.isSelected = isEnabled
    }
    
    private func requestSystemPermission(onGranted: @escaping () -> Void) {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { [weak self] granted, _ in
            DispatchQueue.main.async {
                if granted {
                    self?.isSystemEnabled = true
                    onGranted()
                } else {
                    self?.isSystemEnabled = false
                    self?.updateSwitches()
                }
            }
        }
    }
        
    private func showOpenSettingsAlert() {
        let sb = UIStoryboard(name: "Main", bundle: nil)
        let vc = sb.instantiateViewController(withIdentifier: "SelectActionVC") as! SelectActionViewController
        vc.popupTitle = "Уведомления на телефон для Vistalio отключены"
        vc.popupText = "Разрешить в настройках."
        vc.showClose = true
        vc.buttons = [
            ActionButton(type: .primary, title: "В настройки", action: { _ in
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            })
        ]
        presentBottomSheet(vc, height: 200)
    }
}
