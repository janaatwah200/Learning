import SwiftUI

// MARK: - Visual Components

struct DurationButton: View {
    let duration: DurationType
    @EnvironmentObject var vm: LearningViewModel
    var isSelected: Bool { vm.selectedDuration == duration }

    var body: some View {
        Button(action: { vm.selectedDuration = duration }) {
            Text(duration.rawValue)
                .font(.subheadline).fontWeight(.medium)
                .foregroundColor(.white)
                .padding(.horizontal, 22).padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 22)
                        .fill(
                            isSelected ? 
                            LinearGradient(gradient: Gradient(colors: [vm.accentColor.opacity(0.9), vm.accentColor]), startPoint: .top, endPoint: .bottom) :
                            LinearGradient(gradient: Gradient(colors: [Color.white.opacity(0.05), Color.white.opacity(0.02)]), startPoint: .top, endPoint: .bottom)
                        )
                        .shadow(color: isSelected ? Color.white.opacity(0.3) : Color.clear, radius: 8, x: 0, y: 4)
                        .shadow(color: isSelected ? Color.black.opacity(0.3) : Color.white.opacity(0.1), radius: 8, x: 0, y: -4)
                        .overlay(
                            RoundedRectangle(cornerRadius: 22)
                                .stroke(isSelected ? Color.white.opacity(0.3) : Color.white.opacity(0.1), lineWidth: 1)
                        )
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
                .resizable().scaledToFit().frame(width: 60, height: 40)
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
        HStack(spacing: 15) {
            Image(systemName: iconName)
                .font(.title2)
                .foregroundColor(color)
            
            VStack(alignment: .leading, spacing: 3) {
                Text("\(count)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                Text(label)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.vertical, 18)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(gradient: Gradient(colors: [color.opacity(0.85), color.opacity(0.7)]), startPoint: .top, endPoint: .bottom)
                )
                .shadow(color: Color.white.opacity(0.3), radius: 8, x: 0, y: 4)
                .shadow(color: Color.black.opacity(0.2), radius: 8, x: 0, y: -4)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                )
        )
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
#Preview {
    ContentView()
}
