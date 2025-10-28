import SwiftUI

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
                    .padding(.horizontal, 20)
                    .frame(maxWidth: .infinity, alignment: .leading)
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
                    Text("Start learning")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                        .background(
                            RoundedRectangle(cornerRadius: 30)
                                .fill(
                                    (vm.selectedDuration != nil && !vm.topic.isEmpty) ?
                                    LinearGradient(gradient: Gradient(colors: [vm.accentColor.opacity(0.9), vm.accentColor]), startPoint: .top, endPoint: .bottom) :
                                    LinearGradient(gradient: Gradient(colors: [Color.gray.opacity(0.3), Color.gray.opacity(0.2)]), startPoint: .top, endPoint: .bottom)
                                )
                                .shadow(color: (vm.selectedDuration != nil && !vm.topic.isEmpty) ? Color.white.opacity(0.3) : Color.clear, radius: 8, x: 0, y: 4)
                                .shadow(color: (vm.selectedDuration != nil && !vm.topic.isEmpty) ? Color.black.opacity(0.3) : Color.white.opacity(0.1), radius: 8, x: 0, y: -4)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 30)
                                        .stroke(Color.white.opacity(0.3), lineWidth: 1)
                                )
                        )
                }
                .disabled(vm.selectedDuration == nil || vm.topic.isEmpty)
                .padding(.horizontal, 60).padding(.bottom, 40)
            }
        }
    }
}

