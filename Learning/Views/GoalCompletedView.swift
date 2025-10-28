import SwiftUI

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
                    // Save current activities to history before going to onboarding
                    if !vm.activityHistory.isEmpty {
                        vm.saveCurrentActivitiesToHistory()
                    }
                    
                    // Clear the current goal to go back to onboarding
                    vm.currentGoal = nil
                    vm.isGoalCompleted = false
                    vm.activityHistory = []
                    vm.availableFreezes = 2
                }) {
                    Text("Set new learning goal")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .fill(
                                    LinearGradient(gradient: Gradient(colors: [vm.learnedColor.opacity(0.9), vm.learnedColor]), startPoint: .top, endPoint: .bottom)
                                )
                                .shadow(color: Color.white.opacity(0.3), radius: 8, x: 0, y: 4)
                                .shadow(color: Color.black.opacity(0.3), radius: 8, x: 0, y: -4)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 15)
                                        .stroke(Color.white.opacity(0.3), lineWidth: 1)
                                )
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

