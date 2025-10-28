import SwiftUI
struct ContentView: View {
    @StateObject private var vm = LearningViewModel()
    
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
