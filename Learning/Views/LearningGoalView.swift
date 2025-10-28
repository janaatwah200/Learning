import SwiftUI

struct LearningGoalView: View {
    @EnvironmentObject var vm: LearningViewModel
    @Environment(\.dismiss) var dismiss
    
    // State variables initialized properly
    @State private var newTopic: String = ""
    @State private var newDuration: DurationType?
    @State private var showUpdateAlert: Bool = false
    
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
            .onAppear {
                // Initialize state from ViewModel when view appears
                newTopic = vm.currentGoal?.topic ?? ""
                newDuration = vm.currentGoal?.duration
            }
        }
    }
}

