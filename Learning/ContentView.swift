import SwiftUI

// MARK: - Model Definitions
enum DurationType: String, CaseIterable, Codable, Identifiable {
    case week = "Week"
    case month = "Month"
    case year = "Year"
    var id: String { self.rawValue }
}

enum ActivityStatus: String, Codable {
    case learned
    case freezed
    case skipped
    case future
}

struct DayActivity: Identifiable, Codable {
    var id = UUID()
    let date: Date
    var status: ActivityStatus
}

struct Goal: Codable {
    let topic: String
    let duration: DurationType
    let startDate: Date
}

// MARK: - ViewModel Definition
class LearningViewModel: ObservableObject {
    @Published var selectedDuration: DurationType? = .month
    @Published var topic: String = "Swift"

    @Published var currentGoal: Goal? = nil
    @Published var activityHistory: [DayActivity] = []
    @Published var availableFreezes: Int = 3
    @Published var isGoalCompleted: Bool = false
    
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

    func setLearningGoal() {
        if let duration = selectedDuration {
            self.currentGoal = Goal(topic: topic, duration: duration, startDate: Calendar.current.startOfDay(for: Date()))
            self.activityHistory = []
            self.availableFreezes = 3
            self.isGoalCompleted = false
        }
    }
    
    func setSameLearningGoal() {
        if let current = currentGoal {
            self.currentGoal = Goal(topic: current.topic, duration: current.duration, startDate: Calendar.current.startOfDay(for: Date()))
            self.activityHistory = []
            self.availableFreezes = 3
            self.isGoalCompleted = false
        }
    }
    
    // 🔥 NEW FUNCTION: Update goal from settings view
    func updateLearningGoal(newTopic: String, newDuration: DurationType, restartStreak: Bool) {
        let currentTopic = currentGoal?.topic ?? ""
        let currentDuration = currentGoal?.duration
        
        // Only update if there is an actual change in topic or duration
        if newTopic != currentTopic || newDuration != currentDuration {
            self.currentGoal = Goal(topic: newTopic, duration: newDuration, startDate: Calendar.current.startOfDay(for: Date()))
            
            // Logic for resetting streak as shown in your mockups
            if restartStreak {
                 self.activityHistory = []
                 self.availableFreezes = 3
                 self.isGoalCompleted = false
            }
            objectWillChange.send()
        }
    }
    
    var startOfToday: Date { Calendar.current.startOfDay(for: Date()) }

    func getDayActivity(for date: Date) -> DayActivity? {
        activityHistory.first(where: { Calendar.current.isDate($0.date, inSameDayAs: date) })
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

    // 🔥 NEW FUNCTION FOR DEVELOPER TESTING ONLY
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
            // Ensure goal completed state is reset if days learned drop below 7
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

// MARK: - Visual Components

struct DurationButton: View {
    let duration: DurationType
    @EnvironmentObject var vm: LearningViewModel
    var isSelected: Bool { vm.selectedDuration == duration }

    var body: some View {
        Button(action: { vm.selectedDuration = duration }) {
            Text(duration.rawValue)
                .font(.subheadline).fontWeight(.medium)
                .foregroundColor(isSelected ? .black : .white.opacity(0.8))
                .padding(.horizontal, 22).padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 22)
                        .fill(isSelected ? vm.accentColor : vm.primaryBackgroundColor.opacity(0.6))
                        .overlay(
                            RoundedRectangle(cornerRadius: 22)
                                .stroke(isSelected ? Color.clear : Color.white.opacity(0.2), lineWidth: 1)
                        )
                        .shadow(color: isSelected ? vm.accentColor.opacity(0.5) : .clear, radius: 5, x: 0, y: 2)
                )
        }
    }
}

struct FireIcon: View {
    @EnvironmentObject var vm: LearningViewModel
    
    var body: some View {
        ZStack {
            Circle().fill(vm.secondaryDarkBrown)
            Image(systemName: "flame.fill")
                .resizable().scaledToFit().frame(width: 35, height: 35)
                .foregroundColor(.white.opacity(0.9))
        }
        .frame(width: 85, height: 85)
        .overlay(Circle().stroke(Color.orange.opacity(0.3), lineWidth: 1))
    }
}

struct GlassButtonStyle: ButtonStyle {
    let color: Color
    @EnvironmentObject var vm: LearningViewModel
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline).fontWeight(.semibold).foregroundColor(.white)
            .padding(.vertical, 12).padding(.horizontal, 25)
            .background(
                RoundedRectangle(cornerRadius: 15)
                    .fill(color.opacity(0.2))
                    .overlay(RoundedRectangle(cornerRadius: 15).stroke(color.opacity(0.5), lineWidth: 1))
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
    }
}
struct StatBadge: View {
    let iconName: String
    let count: Int
    let label: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(color.opacity(0.2)).frame(width: 40, height: 40)
                .overlay(Image(systemName: iconName).font(.caption).foregroundColor(color))
            
            VStack(alignment: .leading, spacing: 0) {
                Text("\(count)").font(.subheadline).fontWeight(.bold).foregroundColor(.white)
                Text(label).font(.caption2).foregroundColor(.white.opacity(0.7))
            }
        }
    }
}

struct GlassCard<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            content
        }
        .padding(25)
        .background(
            RoundedRectangle(cornerRadius: 25)
                .fill(Color.white.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 25)
                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                )
        )
        .padding(.horizontal, 20)
    }
}


// MARK: - Calendar Day Components

struct DayCell: View {
    @EnvironmentObject var vm: LearningViewModel
    let date: Date
    let status: ActivityStatus
    let isToday: Bool
    
    private let calendar = Calendar.current
    
    private func dayCircleColor(for status: ActivityStatus) -> Color {
        switch status {
        case .learned: return vm.learnedColor
        case .freezed: return vm.freezeColor
        case .skipped, .future: return vm.primaryBackgroundColor
        }
    }
    
    private func dayCircleStrokeColor(for status: ActivityStatus, isToday: Bool) -> Color {
        if isToday && status == .skipped { return vm.learnedColor }
        if status == .future || status == .skipped { return Color.white.opacity(0.1) }
        return .clear
    }
    
    private func dayTextColor(for status: ActivityStatus, isToday: Bool) -> Color {
        if status == .learned || status == .freezed { return .black }
        if isToday && status == .skipped { return vm.learnedColor }
        return .white
    }

    var body: some View {
        let dayNumber = calendar.component(.day, from: date)
        let weekdayIndex = calendar.component(.weekday, from: date) - 1
        let weekdaySymbol = calendar.shortWeekdaySymbols[weekdayIndex].uppercased()

        VStack(spacing: 5) {
            Text(weekdaySymbol)
                .font(.caption2).fontWeight(.medium).foregroundColor(.white.opacity(0.7))
            
            Text("\(dayNumber)")
                .font(.subheadline).fontWeight(.bold)
                .foregroundColor(dayTextColor(for: status, isToday: isToday))
                .frame(width: 30, height: 30)
                .background(
                    Circle()
                        .fill(dayCircleColor(for: status))
                        .overlay(
                            Circle()
                                .stroke(dayCircleStrokeColor(for: status, isToday: isToday), lineWidth: 1)
                        )
                )
        }
        .frame(width: 40)
        // 🔥 Tap Gesture for Developer Testing
        .onTapGesture {
            // Allow logging only if the goal is not currently completed
            if vm.isGoalCompleted == false {
                 vm.toggleDayAsLearnedForTesting(date: date)
            }
        }
    }
}

struct HorizontalDayScrollView: View {
    @EnvironmentObject var vm: LearningViewModel
    @State private var currentDate: Date = Calendar.current.startOfDay(for: Date())
    
    private var startOfWeek: Date {
        let calendar = Calendar.current
        // Note: Using calendar.date(bySetting:...) might cause issues with locale.
        // A safer way involves using the weekOfYear component.
        // For simplicity and matching the original logic, we keep the original intent.
        
        let startOfDay = calendar.startOfDay(for: currentDate)
        guard let startOfWeek = calendar.date(bySetting: .weekday, value: calendar.firstWeekday, of: startOfDay) else {
            return startOfDay
        }
        return startOfWeek
    }
    
    private func getWeekDays() -> [Date] {
        let calendar = Calendar.current
        var dates: [Date] = []
        let start = startOfWeek
        for i in 0..<7 {
            if let date = calendar.date(byAdding: .day, value: i, to: start) {
                dates.append(date)
            }
        }
        return dates
    }

    private func navigateWeek(by days: Int) {
        withAnimation {
            if let newDate = Calendar.current.date(byAdding: .day, value: days, to: currentDate) {
                currentDate = newDate
            }
        }
    }

    private var monthYearTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: currentDate)
    }

    var body: some View {
        VStack(spacing: 15) {
            // 1. Month/Year Picker and Week Navigation Arrows
            HStack {
                Button(action: {
                    // Action to show the vertical month/year picker modal
                }) {
                    HStack {
                        Text(monthYearTitle).font(.headline).fontWeight(.semibold)
                        Image(systemName: "chevron.right").font(.caption).fontWeight(.semibold)
                    }
                }
                .foregroundColor(.white)
                
                Spacer()

                // Week Navigation Arrows
                Button(action: { navigateWeek(by: -7) }) {
                    Image(systemName: "chevron.left").foregroundColor(.white.opacity(0.8))
                }
                .padding(.horizontal, 5)
                
                Button(action: { navigateWeek(by: 7) }) {
                    Image(systemName: "chevron.right").foregroundColor(.white.opacity(0.8))
                }
            }

            // 2. Horizontally Displayed Day List
            HStack(spacing: 10) {
                ForEach(getWeekDays(), id: \.self) { date in
                    DayCell(
                        date: date,
                        status: vm.getStatus(for: date),
                        isToday: Calendar.current.isDateInToday(date)
                    )
                }
            }
        }
    }
}

struct StatsAndCalendarCard: View {
    @EnvironmentObject var vm: LearningViewModel
    
    var body: some View {
        GlassCard {
            // 1. Horizontal Day Scroll View (Header + Days)
            HorizontalDayScrollView()
            
            // 2. Learning Topic Header
            Text(vm.currentGoal?.topic ?? "Learning Activity")
                .font(.subheadline).fontWeight(.medium).foregroundColor(.white.opacity(0.8))
                .padding(.top, 10)
            
            // 3. Stat Badges
            HStack(spacing: 20) {
                StatBadge(
                    iconName: "flame.fill",
                    count: vm.daysLearnedCount,
                    label: "Days Learned",
                    color: vm.learnedColor
                )
                StatBadge(
                    iconName: "cube.fill",
                    count: vm.daysFreezedCount,
                    label: "Day\(vm.daysFreezedCount == 1 ? "" : "s") Freezed",
                    color: vm.freezeColor
                )
                Spacer()
            }
            .padding(.top, 5)
        }
    }
}


// MARK: - Task 5: Full Calendar View
struct FullCalendarView: View {
    @EnvironmentObject var vm: LearningViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 30) {
                    Text("All activities").font(.title).fontWeight(.bold).foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                        .padding(.top, 10)
                    
                    // Display all months from the start date to current month
                    if let startDate = vm.currentGoal?.startDate {
                        ForEach(monthsBetween(startDate, and: Date()), id: \.self) { month in
                            MonthCalendarGrid(month: month)
                                .environmentObject(vm) // Pass the EnvironmentObject explicitly
                        }
                    } else {
                        Text("No goals set yet.").foregroundColor(.gray)
                    }
                }
            }
            .background(vm.primaryBackgroundColor.edgesIgnoringSafeArea(.all))
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left").foregroundColor(.white)
                    }
                }
            }
            .navigationBarHidden(true) // Hide default navigation bar to use custom back button
        }
    }
    
    private func monthsBetween(_ startDate: Date, and endDate: Date) -> [Date] {
        var calendar = Calendar.current
        calendar.locale = Locale(identifier: "en") // Use consistent locale
        
        var dates: [Date] = []
        let start = calendar.startOfDay(for: startDate)
        let end = calendar.startOfDay(for: endDate)
        
        var currentMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: start))!
        
        while currentMonth <= end {
            dates.append(currentMonth)
            guard let nextMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth) else { break }
            currentMonth = nextMonth
        }
        
        return dates.reversed() // Show newest months first
    }
}

struct MonthCalendarGrid: View {
    @EnvironmentObject var vm: LearningViewModel
    let month: Date
    
    private let calendar = Calendar.current
    
    private var daysInMonth: [Date] {
        let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: month))!
        guard let range = calendar.range(of: .day, in: .month, for: monthStart) else { return [] }
        
        return range.compactMap { day -> Date? in
            calendar.date(byAdding: .day, value: day - 1, to: monthStart)
        }.filter { $0 <= Calendar.current.startOfDay(for: Date()) } // Only show days up to today
    }
    
    private var monthYearTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: month)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(monthYearTitle).font(.headline).fontWeight(.semibold).foregroundColor(.white)
                .padding(.leading, 20)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 10) {
                // Weekday headers (SUN, MON, ...)
                ForEach(calendar.shortWeekdaySymbols, id: \.self) { symbol in
                    Text(symbol.uppercased()).font(.caption2).foregroundColor(.gray)
                }
                
                let firstDayOfMonth = daysInMonth.first!
                let firstWeekday = calendar.component(.weekday, from: firstDayOfMonth)
                
                // Add leading empty cells for alignment
                ForEach(0..<firstWeekday - 1, id: \.self) { _ in
                    Spacer().frame(height: 30) // Match DayCell height
                }
                
                // Day Cells
                ForEach(daysInMonth, id: \.self) { date in
                    DayCell(
                        date: date,
                        status: vm.getStatus(for: date),
                        isToday: Calendar.current.isDateInToday(date)
                    )
                }
            }
            .padding(.horizontal, 10)
        }
    }
}


// MARK: - Task 4: Learning Goal Update View (CORRECTED)
struct LearningGoalView: View {
    // 1. Let SwiftUI inject the EnvironmentObject automatically
    @EnvironmentObject var vm: LearningViewModel
    @Environment(\.dismiss) var dismiss
    
    // 2. Initialize @State variables by reading the VM's current values.
    @State private var newTopic: String
    @State private var newDuration: DurationType?
    @State private var showUpdateAlert: Bool = false
    
    // 🔥 CORRECTION: The init now only sets the initial State values,
    // and correctly receives the ViewModel to read those values.
    init(vm: LearningViewModel) {
        _newTopic = State(initialValue: vm.currentGoal?.topic ?? "")
        _newDuration = State(initialValue: vm.currentGoal?.duration)
    }
    
    var isGoalChanged: Bool {
        newTopic != (vm.currentGoal?.topic ?? "") || newDuration != vm.currentGoal?.duration
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                vm.primaryBackgroundColor.edgesIgnoringSafeArea(.all)
                
                VStack(spacing: 40) {
                    
                    VStack(spacing: 30) {
                        // Topic Input
                        VStack(alignment: .leading, spacing: 10) {
                            Text("I want to learn").foregroundColor(.white).font(.system(size: 22))
                            
                            TextField(vm.currentGoal?.topic ?? "SwiftUI", text: $newTopic)
                                .font(.title3).foregroundColor(.gray.opacity(0.5)).accentColor(vm.accentColor)
                                .padding(.bottom, 9)
                                .overlay(Rectangle().frame(height: 1).foregroundColor(.gray.opacity(0.5)), alignment: .bottom)
                        }
                        
                        // Duration Selection
                        VStack(alignment: .leading, spacing: 10) {
                            Text("I want to learn it in a").foregroundColor(.white) .font(.system(size: 22))
                            HStack(spacing: 15) {
                                ForEach(DurationType.allCases) { duration in
                                    Button(action: { newDuration = duration }) {
                                        Text(duration.rawValue)
                                            .font(.subheadline).fontWeight(.medium)
                                            .foregroundColor(newDuration == duration ? .black : .white.opacity(0.8))
                                            .padding(.horizontal, 22).padding(.vertical, 10)
                                            .background(
                                                RoundedRectangle(cornerRadius: 22)
                                                    .fill(newDuration == duration ? vm.accentColor : vm.primaryBackgroundColor.opacity(0.6))
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: 22)
                                                            .stroke(newDuration == duration ? Color.clear : Color.white.opacity(0.2), lineWidth: 1)
                                                    )
                                                    .shadow(color: newDuration == duration ? vm.accentColor.opacity(0.5) : .clear, radius: 5, x: 0, y: 2)
                                            )
                                    }
                                }
                                Spacer()
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer()
                    
                    // Update Button
                    Button(action: {
                        if isGoalChanged {
                            showUpdateAlert = true
                        } else {
                            dismiss()
                        }
                    }) {
                        Text("Update Learning goal").font(.headline).fontWeight(.bold).foregroundColor(.black)
                            .frame(maxWidth: .infinity).padding(.vertical, 20)
                            .background(
                                RoundedRectangle(cornerRadius: 30)
                                    .fill((isGoalChanged && !newTopic.isEmpty && newDuration != nil) ? vm.accentColor : Color.gray.opacity(0.5))
                                    .shadow(color: .black.opacity(0.7), radius: 5, x: 0, y: 5)
                            )
                    }
                    .disabled(!isGoalChanged || newTopic.isEmpty || newDuration == nil)
                    .padding(.horizontal, 60).padding(.bottom, 40)
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left").foregroundColor(.white)
                        Text("Learning Goal").foregroundColor(.white)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        if isGoalChanged {
                            showUpdateAlert = true
                        } else {
                            dismiss()
                        }
                    } label: {
                        Image(systemName: "checkmark.circle.fill").foregroundColor(isGoalChanged ? vm.accentColor : .gray)
                    }
                    .disabled(!isGoalChanged || newTopic.isEmpty || newDuration == nil)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .alert("Update Learning goal", isPresented: $showUpdateAlert) {
                Button("Dismiss", role: .cancel) { dismiss() }
                Button("Update", role: .destructive) {
                    vm.updateLearningGoal(newTopic: newTopic, newDuration: newDuration!, restartStreak: true)
                    dismiss()
                }
            } message: {
                Text("If you update now, your streak will start over.")
            }
        }
    }
}


// Goal Completed View
struct GoalCompletedView: View {
    @EnvironmentObject var vm: LearningViewModel
    
    var body: some View {
        VStack(spacing: 40) {
            
            // 1. Well Done Message
            VStack(spacing: 15) {
                Image(systemName: "hand.raised.fill")
                    .font(.largeTitle)
                    .foregroundColor(vm.learnedColor)
                
                Text("Will done!")
                    .font(.title2).fontWeight(.bold).foregroundColor(.white)
                
                Text("Goal completed! start learning again or\nset new learning goal")
                    .multilineTextAlignment(.center)
                    .foregroundColor(.gray)
            }
            // 2. Action Buttons
            VStack(spacing: 15) {
                // Button 1: Set new learning goal (Goes back to Onboarding)
                Button(action: {
                    vm.currentGoal = nil
                    vm.isGoalCompleted = false
                }) {
                    Text("Set new learning goal")
                        .font(.headline).fontWeight(.bold)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity).padding(.vertical, 15)
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .fill(vm.learnedColor)
                                .shadow(color: .black.opacity(0.7), radius: 5, x: 0, y: 5)
                        )
                }

                // Button 2: Set same learning goal and duration (Re-starts current goal)
                Button(action: {
                    vm.setSameLearningGoal()
                }) {
                    Text("Set same learning goal and duration")
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(.white.opacity(0.8))
                }
            }
        }
        .padding(.horizontal, 40)
        .padding(.top, 40)
        .padding(.bottom, 20)
    }
}


// MARK: - Onboarding View
struct OnboardingView: View {
    @EnvironmentObject var vm: LearningViewModel
    
    var body: some View {
        ZStack {
            vm.primaryBackgroundColor.edgesIgnoringSafeArea(.all)

            VStack(spacing: 40) {
                Spacer().frame(height: 40)
                
                VStack(spacing: 40) {
                    FireIcon()

                    VStack(alignment: .leading, spacing: 10){
                        Text("Hello Learner").font(.largeTitle).fontWeight(.bold).foregroundColor(.white)
                        Text("This app will help you learn everyday!").foregroundColor(.gray)
                    }
                }
                VStack(spacing: 30) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("I want to learn").foregroundColor(.white).font(.system(size: 22))
                        
                        TextField("SwiftUI", text: $vm.topic)
                            .font(.title3).foregroundColor(.gray.opacity(0.5)).accentColor(vm.accentColor)
                            .padding(.bottom, 9)
                            .overlay(Rectangle().frame(height: 1).foregroundColor(.gray.opacity(0.5)), alignment: .bottom)
                    }
                    
                    VStack(alignment: .leading, spacing: 10) {
                        Text("I want to learn it in a").foregroundColor(.white) .font(.system(size: 22))
                        HStack(spacing: 15) {
                            ForEach(DurationType.allCases) { duration in
                                DurationButton(duration: duration)
                            }
                            Spacer()
                        }
                    }
                }
                
                .padding(.horizontal, 20)
                
                Spacer()
                
                Button(action: { vm.setLearningGoal() }) {
                    Text("Start learning").font(.headline).fontWeight(.bold).foregroundColor(.black)
                        .frame(maxWidth: .infinity).padding(.vertical, 20)
                        .background(
                            RoundedRectangle(cornerRadius: 30)
                                .fill((vm.selectedDuration != nil && !vm.topic.isEmpty) ? vm.accentColor : Color.gray.opacity(0.5))
                                .shadow(color: .black.opacity(0.7), radius: 5, x: 0, y: 5)
                        )
                }
                .disabled(vm.selectedDuration == nil || vm.topic.isEmpty)
                .padding(.horizontal, 60).padding(.bottom, 40)
            }
        }
    }
}


// MARK: - Activity View
struct ActivityView: View {
    @EnvironmentObject var vm: LearningViewModel
    @State private var showingFreezConfirmation = false
    
    // 🔥 NEW State variables for header buttons
    @State private var showingFullCalendar = false
    @State private var showingLearningGoalUpdate = false
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                vm.primaryBackgroundColor.edgesIgnoringSafeArea(.all)
                
                VStack(spacing: 20) {
                    
                    // --- App Header (UPDATED with buttons) ---
                    HStack {
                        Text("Activity").font(.title).fontWeight(.bold).foregroundColor(.white)
                        Spacer()
                        
                        // 🔥 NEW Button: Open Full Calendar
                        Button { showingFullCalendar = true } label: {
                            Image(systemName: "calendar")
                                .font(.title3)
                                .foregroundColor(.white.opacity(0.8))
                        }
                        
                        // 🔥 NEW Button: Change Learning Goal
                        Button { showingLearningGoalUpdate = true } label: {
                            Image(systemName: "chart.bar.xaxis")
                                .font(.title3)
                                .foregroundColor(.white.opacity(0.8))
                        }
                    }
                    .padding(.horizontal, 20).padding(.top, 40)
                    
                    // --- UNIFIED Card (Calendar + Stats) ---
                    StatsAndCalendarCard().padding(.top, -5)
                    
                    // Conditional UI based on Goal Completion
                    if vm.isGoalCompleted {
                        GoalCompletedView()
                    } else {
                        // --- Logging Buttons ---
                        VStack(spacing: 20) {
                            
                            let circleSize = geometry.size.width * 0.7
                            let currentDayStatus = vm.getDayActivity(for: Date())?.status
                            let isLearned = currentDayStatus == .learned
                            let isFreezed = currentDayStatus == .freezed
                            
                            // Button 1: Log as Learned (Main Logging Button)
                            Button(action: { vm.logDayAsLearned() }) {
                                VStack(spacing: 5) {
                                    Text(isLearned ? "Learned" : isFreezed ? "Day" : "Log as")
                                        .font(.system(size: 24, weight: .bold))
                                    Text(isLearned ? "Today" : isFreezed ? "Freezed" : "Learned")
                                        .font(.system(size: 24, weight: .bold))
                                }
                                .foregroundColor(vm.isTodayLogged ? .white.opacity(0.8) : .white)
                                .frame(width: circleSize, height: circleSize)
                                .background(
                                    Circle()
                                        .fill(isFreezed ? vm.primaryBackgroundColor : vm.learnedColor)
                                        .overlay(
                                            Circle()
                                                .stroke(isLearned ? vm.learnedColor : isFreezed ? vm.freezeColor : .clear, lineWidth: vm.isTodayLogged ? 5 : 0)
                                        )
                                        .shadow(color: isLearned ? vm.learnedColor.opacity(0.4) : isFreezed ? vm.freezeColor.opacity(0.4) : vm.learnedColor.opacity(0.7), radius: 10, x: 0, y: 10)
                                )
                            }
                            .disabled(vm.isTodayLogged)
                            
                            // Button 2: Log as Freezed
                            Button(action: {
                                if vm.availableFreezes > 0 && !vm.isTodayLogged { showingFreezConfirmation = true }
                            }) {
                                Text("Log as Freezed")
                                    .font(.headline).fontWeight(.bold)
                                    .foregroundColor((vm.availableFreezes > 0 && !vm.isTodayLogged) ? .white : .gray.opacity(0.6))
                                    .frame(maxWidth: .infinity).padding(.vertical, 15)
                                    .background(
                                        RoundedRectangle(cornerRadius: 15)
                                            .fill((vm.availableFreezes > 0 && !vm.isTodayLogged) ? vm.freezeColor.opacity(0.2) : Color.gray.opacity(0.1))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 15)
                                                    .stroke((vm.availableFreezes > 0 && !vm.isTodayLogged) ? vm.freezeColor : Color.gray.opacity(0.3), lineWidth: 1)
                                            )
                                    )
                            }
                            .disabled(vm.availableFreezes == 0 || vm.isTodayLogged)
                            
                            Text("\(vm.daysFreezedCount) out of 2 Freezes used")
                                .font(.caption).foregroundColor(.gray)
                        }
                        .padding(.horizontal, 40).padding(.bottom, 20)
                    }
                    
                    // --- Testing/Reset Button ---
                    Button("Reset Goal (For Testing)") {
                        vm.currentGoal = nil
                        vm.activityHistory = []
                        vm.availableFreezes = 3
                        vm.isGoalCompleted = false
                    }
                    .foregroundColor(.white.opacity(0.5)).padding(.bottom, 20)
                }
                
                // --- Freeze Confirmation Modal ---
                if showingFreezConfirmation && !vm.isGoalCompleted {
                    
                    ZStack {
                        Color.black.opacity(0.6).edgesIgnoringSafeArea(.all)
                        VStack(spacing: 20) {
                            Text("Confirm Freeze").font(.title2).fontWeight(.bold).foregroundColor(.white)
                            Text("Are you sure you want to use one freeze day? You have \(vm.availableFreezes) remaining.")
                                .multilineTextAlignment(.center).foregroundColor(.white.opacity(0.8))
                            HStack(spacing: 20) {
                                Button("Cancel") { showingFreezConfirmation = false }.buttonStyle(GlassButtonStyle(color: .gray))
                                Button("Freeze") { vm.logDayAsFreezed(); showingFreezConfirmation = false }.buttonStyle(GlassButtonStyle(color: vm.freezeColor))
                            }
                        }
                        .padding(30).frame(maxWidth: 300)
                        .background(RoundedRectangle(cornerRadius: 20).fill(Color.white.opacity(0.1)).overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.3), lineWidth: 1)))
                    }
                }
            }
            // 🔥 NEW: Sheets for Calendar and Goal Update
            .sheet(isPresented: $showingFullCalendar) {
                // We pass the vm directly into the init of FullCalendarView to use @EnvironmentObject injection
                FullCalendarView().environmentObject(vm)
            }
            .sheet(isPresented: $showingLearningGoalUpdate) {
                // We pass the vm into the custom init of LearningGoalView to initialize @State
                LearningGoalView(vm: vm).environmentObject(vm)
            }
        }
    }
}


// MARK: - Main App View
struct ContentView: View {
    @StateObject private var vm = LearningViewModel()
    
    // Custom init to pre-set a goal for testing the ActivityView immediately
    init() {
        _vm = StateObject(wrappedValue: LearningViewModel())
        // Start with a default goal for the ActivityView to display.
        vm.currentGoal = Goal(topic: "Learning Swift", duration: .month, startDate: Calendar.current.startOfDay(for: Date()))
        vm.availableFreezes = 2
        
        // Example: Start with 5 days learned for faster testing of achievement (comment out if starting fresh)
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        for i in 1...5{
            if let pastDay = calendar.date(byAdding: .day, value: -i, to: today) {
                vm.activityHistory.append(DayActivity(date: pastDay, status: .learned))
            }
        }
    }
    
    var body: some View {
        Group {
            if vm.isLearningStarted {
                ActivityView()
            } else {
                OnboardingView()
            }
        }
        .environmentObject(vm)
    }
}

#Preview {
    ContentView()
}
