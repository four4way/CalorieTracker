import SwiftUI
import Combine

@MainActor
class TrackerViewModel: ObservableObject {
    // Выбранная дата в календаре (по дефолту — сегодня)
    @Published var selectedDate: Date = Date()
    
    // Списки всей добавленной еды и воды
    @Published var foodEntries: [FoodEntry] = []
    @Published var waterEntries: [WaterEntry] = []
    
    // Настройки пользователя, сохраненные в памяти телефона (UserDefaults)
    @AppStorage("u_name") var userName = ""
    @AppStorage("u_weight") var weight = 70.0
    @AppStorage("u_height") var height = 170.0
    @AppStorage("u_age") var age = 25
    @AppStorage("u_male") var isMale = true
    @AppStorage("u_goal") var goalRaw = 1
    @AppStorage("u_activity") var activityRaw = 1.2
    
    // Автоматический расчет цели калорий для главного экрана
    var dailyCalorieTarget: Int {
        let profile = UserProfile(name: userName, weight: weight, height: height, age: age, isMale: isMale, goalRaw: goalRaw, activityRaw: activityRaw)
        return CalorieCalculator.calculateCalories(profile: profile)
    }
    
    // Автоматический расчет цели воды
    var dailyWaterTarget: Int {
        CalorieCalculator.calculateWater(weight: weight, isMale: isMale)
    }
    // Вычисляем съеденные калории строго за выбранный день
    var consumedCaloriesForSelectedDate: Int {
        let calendar = Calendar.current
        let filtered = foodEntries.filter { calendar.isDate($0.date, inSameDayAs: selectedDate) }
        return filtered.reduce(0) { $0 + $1.calories }
    }
    
    // Вычисляем выпитую воду строго за выбранный день
    var consumedWaterForSelectedDate: Int {
        let calendar = Calendar.current
        let filtered = waterEntries.filter { calendar.isDate($0.date, inSameDayAs: selectedDate) }
        return filtered.reduce(0) { $0 + $1.amount }
    }
    
    // Функция добавления новой еды
    func addFood(name: String, calories: Int, protein: Double, fats: Double, carbs: Double) {
        let newFood = FoodEntry(name: name, calories: calories, protein: protein, fats: fats, carbs: carbs, date: selectedDate)
        foodEntries.append(newFood)
        saveData()
    }
    
    // Функция добавления воды
    func addWater(amount: Int) {
        let newWater = WaterEntry(amount: amount, date: selectedDate)
        waterEntries.append(newWater)
        saveData()
    }
    
    // Сохранение данных в UserDefaults в формате JSON
    private func saveData() {
        if let encodedFood = try? JSONEncoder().encode(foodEntries) {
            UserDefaults.standard.set(encodedFood, forKey: "saved_food_entries")
        }
        if let encodedWater = try? JSONEncoder().encode(waterEntries) {
            UserDefaults.standard.set(encodedWater, forKey: "saved_water_entries")
        }
    }
    
    // Загрузка сохраненных данных при старте приложения
    func loadData() {
        if let savedFood = UserDefaults.standard.data(forKey: "saved_food_entries"),
           let decodedFood = try? JSONDecoder().decode([FoodEntry].self, from: savedFood) {
            self.foodEntries = decodedFood
        }
        if let savedWater = UserDefaults.standard.data(forKey: "saved_water_entries"),
           let decodedWater = try? JSONDecoder().decode([WaterEntry].self, from: savedWater) {
            self.waterEntries = decodedWater
        }
    }
}
