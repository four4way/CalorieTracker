import Foundation

struct UserProfile {
    var name: String
    var weight: Double
    var height: Double
    var age: Int
    var isMale: Bool
    var goalRaw: Int       // 0 - похудение, 1 - удержание, 2 - набор массы
    var activityRaw: Double // Уровень активности от 1.2 до 1.9
}
