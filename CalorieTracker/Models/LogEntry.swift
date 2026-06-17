import Foundation

// Модель для сохранения съеденной еды
struct FoodEntry: Identifiable, Codable {
    var id = UUID()
    var name: String
    var calories: Int
    var protein: Double
    var fats: Double
    var carbs: Double
    var date: Date
}

// Модель для сохранения выпитой воды
struct WaterEntry: Identifiable, Codable {
    var id = UUID()
    var amount: Int // в миллилитрах (например, 250)
    var date: Date
}
