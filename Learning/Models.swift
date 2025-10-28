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
