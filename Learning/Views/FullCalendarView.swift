import SwiftUI

struct FullCalendarView: View {
    @EnvironmentObject var vm: LearningViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                vm.primaryBackgroundColor.edgesIgnoringSafeArea(.all)
                
                VStack(spacing: 0) {
                    // Header
                    HStack {
                        Button { dismiss() } label: {
                            Image(systemName: "chevron.left")
                                .foregroundColor(.white)
                                .font(.title3)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    
                    // Title
                    Text("All activities")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                        .padding(.top, 15)
                    
                    // Calendar Scroll
                    ScrollView {
                        VStack(spacing: 30) {
                            // Show all months from start of the year to current month
                            ForEach(monthsBetween(Calendar.current.date(from: DateComponents(year: Calendar.current.component(.year, from: Date()), month: 1, day: 1)) ?? Date(), and: Date()), id: \.self) { month in
                                MonthCalendarGrid(month: month)
                                    .environmentObject(vm)
                            }
                        }
                        .padding(.top, 20)
                    }
                }
            }
        }
    }
    
    private func monthsBetween(_ startDate: Date, and endDate: Date) -> [Date] {
        var calendar = Calendar.current
        calendar.locale = Locale(identifier: "en")
        
        var dates: [Date] = []
        let start = calendar.startOfDay(for: startDate)
        let end = calendar.startOfDay(for: endDate)
        
        var currentMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: start))!
        
        while currentMonth <= end {
            dates.append(currentMonth)
            guard let nextMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth) else { break }
            currentMonth = nextMonth
        }
        
        return dates.reversed()
    }
}

struct MonthCalendarGrid: View {
    @EnvironmentObject var vm: LearningViewModel
    let month: Date
    
    private let calendar = Calendar.current
    
    private var allDaysInMonth: [Date] {
        let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: month))!
        guard let range = calendar.range(of: .day, in: .month, for: monthStart) else { return [] }
        
        return range.compactMap { day -> Date? in
            calendar.date(byAdding: .day, value: day - 1, to: monthStart)
        }
    }
    
    private var monthYearTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: month)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text(monthYearTitle)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .padding(.leading, 20)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 7), spacing: 12) {
                // Weekday headers (S, M, T, W, T, F, S)
                ForEach(calendar.shortWeekdaySymbols, id: \.self) { symbol in
                    Text(symbol.uppercased())
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.white.opacity(0.4))
                }
                
                let firstDayOfMonth = allDaysInMonth.first!
                let firstWeekday = calendar.component(.weekday, from: firstDayOfMonth)
                
                // Add leading empty cells for alignment
                ForEach(0..<firstWeekday - 1, id: \.self) { _ in
                    Spacer().frame(height: 32)
                }
                
                // Day Cells
                ForEach(allDaysInMonth, id: \.self) { date in
                    CalendarDayCell(
                        date: date, 
                        status: vm.getStatusForCalendarView(for: date)
                    )
                        .environmentObject(vm)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
    }
}

// Calendar-specific Day Cell for Full Calendar View
struct CalendarDayCell: View {
    @EnvironmentObject var vm: LearningViewModel
    let date: Date
    let status: ActivityStatus
    
    private let calendar = Calendar.current
    
    private func dayCircleColor(for status: ActivityStatus) -> Color {
        switch status {
        case .learned: return vm.learnedColor
        case .freezed: return vm.freezeColor
        case .skipped, .future: return Color.clear
        }
    }
    
    private func dayCircleStrokeColor(for status: ActivityStatus) -> Color {
        if status == .future || status == .skipped {
            return Color.white.opacity(0.15)
        }
        return .clear
    }
    
    private func dayTextColor(for status: ActivityStatus) -> Color {
        // White text for all days
        return .white
    }
    
    var body: some View {
        let dayNumber = calendar.component(.day, from: date)
        
        Text("\(dayNumber)")
            .font(.system(size: 14, weight: .medium))
            .foregroundColor(dayTextColor(for: status))
            .frame(width: 32, height: 32, alignment: .center)
            .background(
                Circle()
                    .fill(dayCircleColor(for: status))
                    .overlay(
                        Circle()
                            .stroke(dayCircleStrokeColor(for: status), lineWidth: 0.5)
                    )
            )
            .onTapGesture {
                // Allow tapping only for days up to today
                if Calendar.current.compare(date, to: Date(), toGranularity: .day) != .orderedDescending {
                    if vm.isGoalCompleted == false {
                        vm.toggleDayAsLearnedForTesting(date: date)
                    }
                }
            }
    }
}
