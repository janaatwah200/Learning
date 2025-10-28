import SwiftUI

// MARK: - ViewModel Definition
class LearningViewModel: ObservableObject {
    @Published var selectedDuration: DurationType? = .month
    @Published var topic: String = "Swift"

    @Published var currentGoal: Goal? = nil
    @Published var activityHistory: [DayActivity] = []
    @Published var availableFreezes: Int = 2
    @Published var isGoalCompleted: Bool = false
    
    // Store all historical activities for calendar view
    private var allHistoricalActivities: [DayActivity] = []
    
    var isLearningStarted: Bool { currentGoal != nil }

    let accentColor = Color(red: 0.85, green: 0.4, blue: 0.15)
    let learnedColor = Color(red: 0.85, green: 0.4, blue: 0.15)
    let freezeColor = Color(red: 0.3, green: 0.7, blue: 0.9)
    let primaryBackgroundColor = Color.black
    let secondaryDarkBrown = Color(red: 0.2, green: 0.1, blue: 0.05)

    // Goal completion logic: Achieved after 7 days learned
    var isGoalAchieved: Bool {
        return currentGoal != nil && daysLearnedCount >= 7
    }
    
    func saveCurrentActivitiesToHistory() {
        if !activityHistory.isEmpty {
            for activity in activityHistory {
                if !allHistoricalActivities.contains(where: { 
                    Calendar.current.isDate($0.date, inSameDayAs: activity.date) && $0.status == activity.status 
                }) {
                    allHistoricalActivities.append(activity)
                }
            }
        }
    }

    func setLearningGoal() {
        if let duration = selectedDuration {
            // Save current activities to history before starting new goal
            saveCurrentActivitiesToHistory()
            
            self.currentGoal = Goal(topic: topic, duration: duration, startDate: Calendar.current.startOfDay(for: Date()))
            self.activityHistory = []  // Start fresh for new goal
            self.availableFreezes = 2
            self.isGoalCompleted = false
        }
    }
    
    func setSameLearningGoal() {
        if let current = currentGoal {
            // Save current activities to history before starting new goal
            saveCurrentActivitiesToHistory()
            
            self.currentGoal = Goal(topic: current.topic, duration: current.duration, startDate: Calendar.current.startOfDay(for: Date()))
            self.activityHistory = []  // Start fresh for new goal
            self.availableFreezes = 2  // Start with 2 freezes for the new goal
            self.isGoalCompleted = false
        }
    }
    
    func updateLearningGoal(newTopic: String, newDuration: DurationType, restartStreak: Bool) {
        let currentTopic = currentGoal?.topic ?? ""
        let currentDuration = currentGoal?.duration
        
        // Only update if there is an actual change in topic or duration
        if newTopic != currentTopic || newDuration != currentDuration {
            self.currentGoal = Goal(topic: newTopic, duration: newDuration, startDate: Calendar.current.startOfDay(for: Date()))
            
            // Logic for resetting streak as shown in your mockups
            if restartStreak {
                 // Don't clear activity history - keep all previous activities for viewing
                 // self.activityHistory = []
                 self.availableFreezes = 3
                 self.isGoalCompleted = false
            }
            objectWillChange.send()
        }
    }
    
    var startOfToday: Date { Calendar.current.startOfDay(for: Date()) }

    func getDayActivity(for date: Date) -> DayActivity? {
        // Only check current activity history (for current goal operations)
        return activityHistory.first(where: { Calendar.current.isDate($0.date, inSameDayAs: date) })
    }
    
    func getDayActivityForCalendar(for date: Date) -> DayActivity? {
        // Check current activity history first
        if let current = activityHistory.first(where: { Calendar.current.isDate($0.date, inSameDayAs: date) }) {
            return current
        }
        // Fall back to historical activities (for display in calendar view)
        return allHistoricalActivities.first(where: { Calendar.current.isDate($0.date, inSameDayAs: date) })
    }
    
    func getStatus(for date: Date) -> ActivityStatus {
        let today = Calendar.current.startOfDay(for: Date())
        let comparisonResult = Calendar.current.compare(date, to: today, toGranularity: .day)
        
        if let activity = getDayActivity(for: date) {
            return activity.status
        }
        
        if comparisonResult == .orderedDescending {
            return .future
        }
        
        return .skipped
    }
    
    func getStatusForCalendarView(for date: Date) -> ActivityStatus {
        let today = Calendar.current.startOfDay(for: Date())
        let comparisonResult = Calendar.current.compare(date, to: today, toGranularity: .day)
        
        if let activity = getDayActivityForCalendar(for: date) {
            return activity.status
        }
        
        if comparisonResult == .orderedDescending {
            return .future
        }
        
        return .skipped
    }

    var isTodayLogged: Bool {
        getDayActivity(for: Date())?.status == .learned || getDayActivity(for: Date())?.status == .freezed
    }
    
    func logDayAsLearned() {
        if isTodayLogged || isGoalCompleted { return }
        activityHistory.append(DayActivity(date: startOfToday, status: .learned))
        
        if isGoalAchieved {
            isGoalCompleted = true
        }
        objectWillChange.send()
    }
    
    func logDayAsFreezed() {
        if availableFreezes > 0 && !isTodayLogged && !isGoalCompleted {
            activityHistory.append(DayActivity(date: startOfToday, status: .freezed))
            availableFreezes -= 1
            objectWillChange.send()
        }
    }
    
    // New function to freeze a specific past day
    func logPastDayAsFreezed(for date: Date) {
        let startOfDay = Calendar.current.startOfDay(for: date)
        let today = Calendar.current.startOfDay(for: Date())
        
        // Can only freeze past days up to today
        if Calendar.current.compare(startOfDay, to: today, toGranularity: .day) != .orderedDescending {
            return
        }
        
        // Check if already frozen or learned
        if let _ = getDayActivity(for: startOfDay) {
            return
        }
        
        // Check if we have available freezes
        if availableFreezes > 0 && !isGoalCompleted {
            activityHistory.append(DayActivity(date: startOfDay, status: .freezed))
            availableFreezes -= 1
            objectWillChange.send()
        }
    }

    // Function for Developer Testing
    func toggleDayAsLearnedForTesting(date: Date) {
        let startOfDay = Calendar.current.startOfDay(for: date)
        
        // 1. Check if the day is already logged as learned
        if let index = activityHistory.firstIndex(where: { Calendar.current.isDate($0.date, inSameDayAs: startOfDay) && $0.status == .learned }) {
            // If already learned, remove it (toggle off)
            activityHistory.remove(at: index)
        } else if Calendar.current.compare(startOfDay, to: Date(), toGranularity: .day) != .orderedDescending {
            // 2. If not learned and not a future day, log it as learned (toggle on)
            // Remove any existing entry for that day first to ensure only one state
            activityHistory.removeAll(where: { Calendar.current.isDate($0.date, inSameDayAs: startOfDay) })
            activityHistory.append(DayActivity(date: startOfDay, status: .learned))
        }

        // 3. Check for goal completion after the toggle
        if isGoalAchieved {
            isGoalCompleted = true
        } else {
            isGoalCompleted = false
        }
        objectWillChange.send()
    }
    
    var daysLearnedCount: Int {
        activityHistory.filter { $0.status == .learned }.count
    }

    var daysFreezedCount: Int {
        activityHistory.filter { $0.status == .freezed }.count
    }
    
    var currentStreakDays: Int { 0 }
}

