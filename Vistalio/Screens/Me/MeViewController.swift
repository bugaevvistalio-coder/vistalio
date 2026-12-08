//
//  MeViewController.swift
//  Vistalio
//
//  Created by Julia Konkova on 19.11.2026.
//

import UIKit

class MeViewController: UIViewController {
    
    @IBOutlet weak var headerUnderlayView: UIView!
    @IBOutlet weak var scrollView: UIScrollView!
    
    @IBOutlet weak var achievementsButton: UIButton!
    @IBOutlet weak var achievementsCollectionView: UICollectionView!
    @IBOutlet weak var achievementsGradientView: UIView!
    
    @IBOutlet weak var chartView: EmotionPieChartView!
    @IBOutlet weak var noDataView: UIStackView!
    
    @IBOutlet weak var joyEmotionView: EmotionView!
    @IBOutlet weak var angerEmotionView: EmotionView!
    @IBOutlet weak var sadnessEmotionView: EmotionView!
    @IBOutlet weak var fearEmotionView: EmotionView!
    
    @IBOutlet weak var joyPercentsLabel: UILabel!
    @IBOutlet weak var angerPercentsLabel: UILabel!
    @IBOutlet weak var sadnessPercentsLabel: UILabel!
    @IBOutlet weak var fearPercentsLabel: UILabel!
    
    @IBOutlet weak var missionsEmotionView: EmotionView!
    @IBOutlet weak var missionsForwardButton: UIButton!
    @IBOutlet weak var missionsBackButton: UIButton!
    
    @IBOutlet weak var missionStatsView1: MissionStatsView!
    @IBOutlet weak var missionStatsView2: MissionStatsView!
    @IBOutlet weak var missionStatsView3: MissionStatsView!
    
    @IBOutlet weak var noMissionsDataView: UIStackView!
    
    @IBOutlet weak var stepsNumberLabel: UILabel!
    @IBOutlet weak var todayButton: UIButton!
    @IBOutlet weak var stepsNumberToSuperview: NSLayoutConstraint!
    @IBOutlet weak var stepsNumberToButton: NSLayoutConstraint!
    @IBOutlet weak var stepsWeekLabel: UILabel!
    @IBOutlet weak var stepsArrowBack: UIButton!
    @IBOutlet weak var stepsArrowForward: UIButton!
    @IBOutlet weak var stepsCollectionView: UICollectionView!
    
    struct WeekStatsPage {
        let weekOffset: Int             // 0 — текущая неделя, -1 — прошлая, -2 — позапрошлая...
        let days: [DailyStepsStat]      // Ровно 7 элементов (Пн ... Вс)
    }
    
    private var achievements = [Achievement]()
    private var emotionsUpdated = false
    private var weekOffset = 0 {
        didSet {
            if weekOffset == 0 {
                stepsArrowForward.isUserInteractionEnabled = false
                stepsArrowForward.tintColor = .textGrey10
                todayButton.isHidden = true
                stepsNumberLabel.text = "Сколько шагов миссий выполнено"
                stepsNumberToSuperview.priority = .defaultHigh
                stepsNumberToButton.priority = .defaultLow
            } else {
                stepsArrowForward.isUserInteractionEnabled = true
                stepsArrowForward.tintColor = .textGrey40
                todayButton.isHidden = false
                stepsNumberLabel.text = "Сколько шагов выполнено"
                stepsNumberToSuperview.priority = .defaultLow
                stepsNumberToButton.priority = .defaultHigh
            }
            stepsWeekLabel.text = formattedWeekRange(weekOffset: weekOffset)
        }
    }
    private var stepsPages: [WeekStatsPage] = []
    private var earliestStepsLoadedOffset: Int = 0
    private var isLoadingMoreSteps: Bool = false
    private var hasPerformedInitialStepsScroll: Bool = false
    private let stepsPageBatchSize = 4 // Подгружаем сразу по 4 недели за один запрос в Core Data
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        headerUnderlayView.setShadow(offset: CGSize(width: 0, height: 0), radius: 10, cornerRadius: 30, shadowOpacity: 0.1)
        achievementsButton.setShadow(offset: CGSize(width: 0, height: 0), radius: 10, cornerRadius: 20, shadowOpacity: 0.1, bounds: CGRect(x: 0, y: 0, width: 40, height: 40))
        achievementsGradientView.setGradientLayer(colors: [.bgGrey.withAlphaComponent(0.01), .bgGrey], startPoint: CGPoint(x: 0.0, y: 0.5), endPoint: CGPoint(x: 1.0, y: 0.5), cornerRadius: 0, bounds: CGRect(x: 0, y: 0, width: 100, height: 68))
        
        scrollView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 50, right: 0)
        
        achievements = AchievementsHolder.shared.achievementsSorted
        
        let emotionWidth = (UIScreen.main.bounds.width - 128)/2
        joyEmotionView.fixedWidth = emotionWidth
        angerEmotionView.fixedWidth = emotionWidth
        sadnessEmotionView.fixedWidth = emotionWidth
        fearEmotionView.fixedWidth = emotionWidth
        
        joyEmotionView.emotion = .joy
        angerEmotionView.emotion = .anger
        sadnessEmotionView.emotion = .sadness
        fearEmotionView.emotion = .fear
        
        setupChartView()
        
        missionsEmotionView.fixedWidth = 124
        missionsEmotionView.emotion = .joy
        missionsBackButton.transform = CGAffineTransform(rotationAngle: -.pi)
        missionsForwardButton.setShadow(offset: CGSize(width: 0, height: 0), radius: 10, cornerRadius: 12, shadowOpacity: 0.1, bounds: CGRect(x: 0, y: 0, width: 24, height: 24))
        missionsBackButton.setShadow(offset: CGSize(width: 0, height: 0), radius: 10, cornerRadius: 12, shadowOpacity: 0.1, bounds: CGRect(x: 0, y: 0, width: 24, height: 24))
        
        setupMissionsStats()
        
        stepsArrowBack.transform = CGAffineTransform(rotationAngle: -.pi)
        weekOffset = 0
        loadInitialWeeks()
        
        NotificationCenter.default.addObserver(self, selector: #selector(onNoteUpdated(notification:)), name: .noteUpdated, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(onStepImplemented(notification:)), name: .stepImplemented, object: nil)
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self, name: .noteUpdated, object: nil)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if emotionsUpdated {
            setupChartView()
            setupMissionsStats()
            emotionsUpdated = false
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        // При первом открытии прокручиваем в самый конец (к текущей неделе, weekOffset = 0)
        if !hasPerformedInitialStepsScroll, !stepsPages.isEmpty, stepsCollectionView.bounds.width > 0 {
            hasPerformedInitialStepsScroll = true
            let lastIndex = IndexPath(item: stepsPages.count - 1, section: 0)
            stepsCollectionView.scrollToItem(at: lastIndex, at: .centeredHorizontally, animated: false)
        }
    }
    
    private func setupChartView() {
        print("Setup chart view")
        let slices = StatsProvider.getEmotionsPercents()
        if slices.isEmpty {
            chartView.isHidden = true
            noDataView.isHidden = false
            joyPercentsLabel.text = "0%"
            angerPercentsLabel.text = "0%"
            sadnessPercentsLabel.text = "0%"
            fearPercentsLabel.text = "0%"
        } else {
            chartView.isHidden = false
            noDataView.isHidden = true
            chartView.configure(with: slices)
            
            let percents = roundedPercentages(from: [
                slices.first(where: { $0.emotion == .joy })?.value ?? 0,
                slices.first(where: { $0.emotion == .anger })?.value ?? 0,
                slices.first(where: { $0.emotion == .sadness })?.value ?? 0,
                slices.first(where: { $0.emotion == .fear })?.value ?? 0
            ])
            
            joyPercentsLabel.text = "\(percents[0])%"
            angerPercentsLabel.text = "\(percents[1])%"
            sadnessPercentsLabel.text = "\(percents[2])%"
            fearPercentsLabel.text = "\(percents[3])%"
        }
    }
    
    private func setupMissionsStats() {
        let stats = StatsProvider.fetchTopMissions(for: missionsEmotionView.emotion.group)
        let views = [missionStatsView1, missionStatsView2, missionStatsView3]
        for (i, s) in stats.enumerated() {
            views[i]?.isHidden = false
            views[i]?.stats = s
        }
        if stats.count < views.count {
            for i in stats.count..<views.count {
                views[i]?.isHidden = true
            }
        }
        noMissionsDataView.isHidden = !stats.isEmpty
    }
    
    private func loadInitialWeeks() {
        stepsPages = buildPages(fromOffset: -(stepsPageBatchSize - 1), toOffset: 0)
        earliestStepsLoadedOffset = -(stepsPageBatchSize - 1)
        stepsCollectionView.reloadData()
    }
    
    private func loadPreviousWeeksIfNeeded() {
        guard !isLoadingMoreSteps else { return }
        isLoadingMoreSteps = true
        
        let newEndOffset = earliestStepsLoadedOffset - 1
        let newStartOffset = earliestStepsLoadedOffset - stepsPageBatchSize
        
        let olderPages = buildPages(fromOffset: newStartOffset, toOffset: newEndOffset)
        earliestStepsLoadedOffset = newStartOffset
        
        // Запоминаем текущую ширину контента и позицию скролла до вставки слева
        let oldContentWidth = stepsCollectionView.contentSize.width
        let oldOffsetX = stepsCollectionView.contentOffset.x
        
        // Отключаем анимацию, чтобы вставка в начало массива прошла незаметно для глаза
        UIView.performWithoutAnimation {
            stepsPages.insert(contentsOf: olderPages, at: 0)
            stepsCollectionView.reloadData()
            stepsCollectionView.layoutIfNeeded()
            
            // Сдвигаем contentOffset.x на ширину добавленных страниц, чтобы пользователь остался на той же неделе
            let newContentWidth = stepsCollectionView.contentSize.width
            let addedWidth = newContentWidth - oldContentWidth
            stepsCollectionView.contentOffset = CGPoint(x: oldOffsetX + addedWidth, y: 0)
        }
        
        isLoadingMoreSteps = false
    }
    
    /// Формирует массив страниц недель от `fromOffset` (более старая) до `toOffset` (более свежая)
    private func buildPages(fromOffset: Int, toOffset: Int) -> [WeekStatsPage] {
        
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "ru_RU")
        calendar.firstWeekday = 2 // Понедельник
        
        let now = Date()
        guard let firstShifted = calendar.date(byAdding: .weekOfYear, value: fromOffset, to: now),
              let firstInterval = calendar.dateInterval(of: .weekOfYear, for: firstShifted),
              let lastShifted = calendar.date(byAdding: .weekOfYear, value: toOffset, to: now),
              let lastInterval = calendar.dateInterval(of: .weekOfYear, for: lastShifted),
              let lastSunday = calendar.date(byAdding: .day, value: 6, to: lastInterval.start) else {
            return []
        }
        
        // 1. Делаем ОДИН общий запрос в Core Data сразу за все 4 недели
        let allDays = StatsProvider.fetchDailyImplementedSteps(
            from: firstInterval.start,
            to: lastSunday
        )
        
        // 2. Нарезаем сплошной массив дней на блоки по 7 дней (Пн...Вс)
        var result: [WeekStatsPage] = []
        let totalWeeks = toOffset - fromOffset + 1
        
        for i in 0..<totalWeeks {
            let startIndex = i * 7
            let endIndex = startIndex + 7
            guard endIndex <= allDays.count else { break }
            
            let weekDays = Array(allDays[startIndex..<endIndex])
            let offset = fromOffset + i
            
            result.append(WeekStatsPage(weekOffset: offset, days: weekDays))
        }
        
        return result
    }
    
    private func scrollWeek(by step: Int) {
        let pageWidth = stepsCollectionView.bounds.width
        guard pageWidth > 0, !stepsPages.isEmpty else { return }
        
        // 1. Определяем индекс текущей страницы (используем round, чтобы корректно работало даже во время анимации)
        let currentIndex = Int(round(stepsCollectionView.contentOffset.x / pageWidth))
        let targetIndex = currentIndex + step
        
        // 2. Проверяем, что не выходим за границы массива (справа упираемся в текущую неделю)
        guard stepsPages.indices.contains(targetIndex) else { return }
        
        // 3. Плавно прокручиваем на нужную страницу
        let indexPath = IndexPath(item: targetIndex, section: 0)
        stepsCollectionView.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: true)
    }
    
    @objc func onNoteUpdated(notification: Notification) {
        emotionsUpdated = true
    }
    
    @objc func onStepImplemented(notification: Notification) {
        if let count = notification.object as? Int, var todayStat = stepsPages.last?.days.first(where: { Calendar.current.isDateInToday($0.date) }) {
            todayStat.count += count
            stepsCollectionView.reloadData()
        }
    }
    
    @IBAction func missionsBackTapped(_ sender: Any) {
        let emotions: [MissionEmotion] = [.joy, .sadness, .anger, .fear]
        var index = emotions.firstIndex(of: missionsEmotionView.emotion)! - 1
        if index < 0 {
            index = 3
        }
        missionsEmotionView.emotion = emotions[index]
        setupMissionsStats()
    }
    
    @IBAction func missionsForwardTapped(_ sender: Any) {
        let emotions: [MissionEmotion] = [.joy, .sadness, .anger, .fear]
        var index = emotions.firstIndex(of: missionsEmotionView.emotion)! + 1
        if index > 3 {
            index = 0
        }
        missionsEmotionView.emotion = emotions[index]
        setupMissionsStats()
    }
    
    @IBAction func weekBackTapped(_ sender: Any) {
        weekOffset = weekOffset - 1
        scrollWeek(by: -1)
    }
    
    @IBAction func weekForwardTapped(_ sender: Any) {
        weekOffset = weekOffset + 1
        scrollWeek(by: 1)
    }
    
    @IBAction func todaydTapped(_ sender: Any) {
        scrollWeek(by: -weekOffset)
        weekOffset = 0
    }
}

extension MeViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView === achievementsCollectionView {
            return achievements.count
        }
        return stepsPages.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView === achievementsCollectionView {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "AchievementCell", for: indexPath)
            let achievement = achievements[indexPath.row]
            
            let imageView =  cell.viewWithTag(1) as! UIImageView
            imageView.image = UIImage(named: achievement.imageName)
            imageView.alpha = achievement.unlockDate != nil ? 1 : 0.5
            
            return cell
        }
        
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "StepStatsCell", for: indexPath) as! StepStatsCell
        let page = stepsPages[indexPath.item]
        cell.days = page.days
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let vc = storyboard!.instantiateViewController(withIdentifier: "AchievementVC") as! AchievementViewController
        vc.achievement = achievements[indexPath.row]
        navigationController?.pushViewController(vc, animated: true)
    }
    
    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        if collectionView === achievementsCollectionView {
            return CGSize(width: 68, height: 68)
        }
        return CGSize(width: UIScreen.main.bounds.width - 20, height: 176)
    }
    
    // Отслеживаем приближение к левому краю (прошлому) для бесконечной подгрузки
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if scrollView === stepsCollectionView {
            let pageWidth = scrollView.bounds.width
            guard pageWidth > 0, !stepsPages.isEmpty else { return }
            
            // Когда пользователь дошёл до предпоследней загруженной недели слева (индекс <= 1) — подгружаем ещё 4 недели
            if scrollView.contentOffset.x <= pageWidth * 1.5 {
                loadPreviousWeeksIfNeeded()
            }
            
            let calculatedIndex = Int(round(scrollView.contentOffset.x / pageWidth))
            let clampedIndex = max(0, min(calculatedIndex, stepsPages.count - 1))
            let newOffset = clampedIndex - (stepsPages.count - 1)
                
            if weekOffset != newOffset {
                weekOffset = newOffset
            }
        }
    }
}
