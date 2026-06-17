import SwiftUI
import Combine

struct WeightRecord: Identifiable, Codable {
    var id = UUID()
    let date: String       // Для вывода на графике (например, "16.06")
    let value: Double      // Значение веса
    let fullDate: Date     // Системная дата для фильтрации по неделям/месяцам/годам
}

class ProfileViewModel: ObservableObject {
    @AppStorage("u_name") var userName: String = ""
    @AppStorage("u_weight") var weight: Double = 70.0
    @AppStorage("u_height") var height: Double = 170.0
    @AppStorage("u_age") var age: Int = 25
    @AppStorage("u_male") var isMale: Bool = true
    @AppStorage("u_goal") var goalRaw: Int = 1
    @AppStorage("u_activity") var activityRaw: Double = 1.2
    
    @AppStorage("u_weight_history_v2") private var weightHistoryData: String = ""
    @Published var weightHistory: [WeightRecord] = []
    @Published var profileImage: UIImage? = nil
    
    init() {
        loadWeightHistory()
    }
    
    func addWeightRecord(customValue: Double? = nil, customDate: Date = Date()) {
        let finalWeight = customValue ?? weight
        
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM"
        let dateString = formatter.string(from: customDate)
        
        // Удаляем дубликат за этот же день
        weightHistory.removeAll(where: {
            Calendar.current.isDate($0.fullDate, inSameDayAs: customDate)
        })
        
        let newRecord = WeightRecord(date: dateString, value: finalWeight, fullDate: customDate)
        weightHistory.append(newRecord)
        
        // Сортируем по дате, чтобы график шёл слева направо
        weightHistory.sort(by: { $0.fullDate < $1.fullDate })
        
        weight = finalWeight
        saveWeightHistory()
    }
    
    private func saveWeightHistory() {
        if let encoded = try? JSONEncoder().encode(weightHistory) {
            weightHistoryData = String(data: encoded, encoding: .utf8) ?? ""
        }
    }
    
    private func loadWeightHistory() {
        if let data = weightHistoryData.data(using: .utf8),
           let decoded = try? JSONDecoder().decode([WeightRecord].self, from: data) {
            weightHistory = decoded.sorted(by: { $0.fullDate < $1.fullDate })
        } else {
            // ⚡️ ГЕНЕРИРУЕМ КРАСИВЫЙ ТРЕНД ЗА ГОД ДЛЯ ТЕСТА ФИЛЬТРОВ (с 93кг до текущего)
            var mockHistory: [WeightRecord] = []
            let calendar = Calendar.current
            let formatter = DateFormatter()
            formatter.dateFormat = "dd.MM"
            
            // Генерируем 12 точек (раз в месяц назад)
            for i in (0...11).reversed() {
                if let pastDate = calendar.date(byAdding: .month, value: -i, to: Date()) {
                    // Плавный сброс веса для красоты тренда
                    let mockWeight = weight + (Double(i) * 2.0)
                    let dateStr = formatter.string(from: pastDate)
                    mockHistory.append(WeightRecord(date: dateStr, value: mockWeight, fullDate: pastDate))
                }
            }
            weightHistory = mockHistory
            saveWeightHistory()
        }
    }
    
    // Формулы живого расчета
    var liveCalories: Int {
        let profile = UserProfile(name: userName, weight: weight, height: height, age: age, isMale: isMale, goalRaw: goalRaw, activityRaw: activityRaw)
        return CalorieCalculator.calculateCalories(profile: profile)
    }
    
    var liveWater: Int {
        return CalorieCalculator.calculateWater(weight: weight, isMale: isMale)
    }
    
    var bmiValue: Double {
        CalorieCalculator.calculateBMI(weight: weight, height: height)
    }
    
    var bmiStatus: String {
        let bmi = bmiValue
        guard bmi > 0 else { return "Нет данных" }
        if bmi < 18.5 { return "Дефицит массы" }
        if bmi < 25.0 { return "Нормальный вес" }
        if bmi < 30.0 { return "Избыточный вес" }
        return "Ожирение"
    }
    
    var bmiColor: Color {
        if bmiValue >= 18.5 && bmiValue < 25.0 { return .green }
        if bmiValue < 18.5 { return .orange }
        return .red
    }
    
    func saveImage(_ image: UIImage) {
        if let data = image.jpegData(compressionQuality: 0.8) {
            UserDefaults.standard.set(data, forKey: "u_avatar_data")
            self.profileImage = image
        }
    }
    
    func loadImage() {
        if let data = UserDefaults.standard.data(forKey: "u_avatar_data"), let image = UIImage(data: data) {
            self.profileImage = image
        }
    }
}
