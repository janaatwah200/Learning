import SwiftUI

struct ActivityView: View {
    @EnvironmentObject var vm: LearningViewModel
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
                        
                        Button { showingFullCalendar = true } label: {
                            Image(systemName: "calendar")
                                .font(.title2)
                                .foregroundColor(.white)
                                .frame(width: 44, height: 44)
                                .background(Circle().fill(Color.white.opacity(0.1)))
                        }
                        
                        Button { showingLearningGoalUpdate = true } label: {
                            Image(systemName: "pencil.and.outline")
                                .font(.title2)
                                .foregroundColor(.white)
                                .frame(width: 44, height: 44)
                                .background(Circle().fill(Color.white.opacity(0.1)))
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
                                .foregroundColor(.white)
                                .frame(width: circleSize, height: circleSize)
                                .background(
                                    Circle()
                                        .fill(
                                            isFreezed ?
                                            LinearGradient(gradient: Gradient(colors: [vm.primaryBackgroundColor, vm.primaryBackgroundColor]), startPoint: .top, endPoint: .bottom) :
                                            LinearGradient(gradient: Gradient(colors: [vm.learnedColor.opacity(0.9), vm.learnedColor]), startPoint: .top, endPoint: .bottom)
                                        )
                                        .shadow(color: Color.white.opacity(0.3), radius: 12, x: 0, y: 6)
                                        .shadow(color: Color.black.opacity(0.3), radius: 12, x: 0, y: -6)
                                        .overlay(
                                            Circle()
                                                .stroke(Color.white.opacity(0.3), lineWidth: vm.isTodayLogged ? 5 : 1)
                                        )
                                )
                            }
                            .disabled(vm.isTodayLogged)
                            
                            // Button 2: Log as Freezed
                            Button(action: {
                                vm.logDayAsFreezed()
                            }) {
                                Text("Log as Freezed")
                                    .font(.headline).fontWeight(.bold)
                                    .foregroundColor((vm.availableFreezes > 0 && !vm.isTodayLogged) ? .white : .gray.opacity(0.6))
                                    .frame(maxWidth: .infinity).padding(.vertical, 15)
                                    .background(
                                        RoundedRectangle(cornerRadius: 20)
                                            .fill(
                                                (vm.availableFreezes > 0 && !vm.isTodayLogged) ?
                                                LinearGradient(gradient: Gradient(colors: [vm.freezeColor.opacity(0.7), vm.freezeColor]), startPoint: .top, endPoint: .bottom) :
                                                LinearGradient(gradient: Gradient(colors: [Color.gray.opacity(0.1), Color.gray.opacity(0.05)]), startPoint: .top, endPoint: .bottom)
                                            )
                                            .shadow(color: (vm.availableFreezes > 0 && !vm.isTodayLogged) ? Color.white.opacity(0.3) : Color.clear, radius: 8, x: 0, y: 4)
                                            .shadow(color: (vm.availableFreezes > 0 && !vm.isTodayLogged) ? Color.black.opacity(0.2) : Color.white.opacity(0.1), radius: 8, x: 0, y: -4)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 20)
                                                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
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
            }
            .sheet(isPresented: $showingFullCalendar) {
                FullCalendarView().environmentObject(vm)
            }
            .sheet(isPresented: $showingLearningGoalUpdate) {
                LearningGoalView().environmentObject(vm)
            }
        }
    }
}

#Preview {
    ContentView()
}
