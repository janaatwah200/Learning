import SwiftUI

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
        .onTapGesture {
            if vm.isGoalCompleted == false {
                 vm.toggleDayAsLearnedForTesting(date: date)
            }
        }
    }
}

struct HorizontalDayScrollView: View {
    @EnvironmentObject var vm: LearningViewModel
    @State private var currentDate: Date = Calendar.current.startOfDay(for: Date())
    @State private var showDatePicker = false
    
    private var startOfWeek: Date {
        let calendar = Calendar.current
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
                    showDatePicker = true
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
            .frame(maxWidth: .infinity)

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
            .frame(maxWidth: .infinity, alignment: .center)
        }
        .sheet(isPresented: $showDatePicker) {
            DatePickerModal(selectedDate: $currentDate)
                .environmentObject(vm)
        }
    }
}

// MARK: - Date Picker Modal
struct DatePickerModal: View {
    @EnvironmentObject var vm: LearningViewModel
    @Binding var selectedDate: Date
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedYear: Int = Calendar.current.component(.year, from: Date())
    @State private var selectedMonth: Int = Calendar.current.component(.month, from: Date())
    @State private var selectedDay: Int = Calendar.current.component(.day, from: Date())
    
    private let months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
    private let years = Array(2020...2030)
    
    private var daysInSelectedMonth: [Int] {
        let calendar = Calendar.current
        let dateComponents = DateComponents(year: selectedYear, month: selectedMonth)
        if let date = calendar.date(from: dateComponents),
           let range = calendar.range(of: .day, in: .month, for: date) {
            return Array(range)
        }
        return []
    }
    
    var body: some View {
        VStack(spacing: 25) {
            // Header
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark")
                        .foregroundColor(.white.opacity(0.7))
                        .font(.title3)
                }
                Spacer()
                Button(action: {
                    let calendar = Calendar.current
                    if let newDate = calendar.date(from: DateComponents(year: selectedYear, month: selectedMonth, day: selectedDay)) {
                        selectedDate = newDate
                        dismiss()
                    }
                }) {
                    Text("Done")
                        .foregroundColor(.white)
                        .fontWeight(.semibold)
                }
            }
            .padding(.horizontal, 25)
            .padding(.top, 15)
            
            // Three Column Picker
            HStack(spacing: 15) {
                // Days Column
                VStack(spacing: 5) {
                    Text("Day")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.4))
                    
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 8) {
                            ForEach(daysInSelectedMonth, id: \.self) { day in
                                Button(action: { selectedDay = day }) {
                                    Text("\(day)")
                                        .font(.system(size: 17, weight: selectedDay == day ? .bold : .medium))
                                        .foregroundColor(selectedDay == day ? .white : .white.opacity(0.6))
                                        .frame(width: 50, height: 30)
                                }
                            }
                        }
                    }
                    .frame(height: 250)
                }
                .frame(width: 70)
                
                // Months Column
                VStack(spacing: 5) {
                    Text("Month")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.4))
                    
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 8) {
                            ForEach(months.indices, id: \.self) { index in
                                Button(action: { selectedMonth = index + 1 }) {
                                    Text(months[index])
                                        .font(.system(size: 17, weight: selectedMonth == index + 1 ? .bold : .medium))
                                        .foregroundColor(selectedMonth == index + 1 ? .white : .white.opacity(0.6))
                                        .frame(height: 30)
                                }
                            }
                        }
                    }
                    .frame(height: 250)
                }
                .frame(width: 110)
                
                // Years Column
                VStack(spacing: 5) {
                    Text("Year")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.4))
                    
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 8) {
                            ForEach(years, id: \.self) { year in
                                Button(action: { selectedYear = year }) {
                                    Text("\(year)")
                                        .font(.system(size: 17, weight: selectedYear == year ? .bold : .medium))
                                        .foregroundColor(selectedYear == year ? .white : .white.opacity(0.6))
                                        .frame(height: 30)
                                }
                            }
                        }
                    }
                    .frame(height: 250)
                }
                .frame(width: 90)
            }
            .padding(.horizontal, 30)
            .padding(.bottom, 30)
        }
        .presentationDetents([.medium])
        .presentationBackground(vm.primaryBackgroundColor)
        .onAppear {
            let calendar = Calendar.current
            selectedYear = calendar.component(.year, from: selectedDate)
            selectedMonth = calendar.component(.month, from: selectedDate)
            selectedDay = calendar.component(.day, from: selectedDate)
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
            HStack(spacing: 15) {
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
            }
            .padding(.top, 10)
        }
    }
}
#Preview {
    ContentView()
}
