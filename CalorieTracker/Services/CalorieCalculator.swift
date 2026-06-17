import Foundation

struct CalorieCalculator {
    // 1. Расчет калорий (Миффлин-Сан Жеор)
    static func calculateCalories(profile: UserProfile) -> Int {
        guard profile.weight > 0, profile.height > 0, profile.age > 0 else { return 2000 }
        var bmr = (10.0 * profile.weight) + (6.25 * profile.height) - (5.0 * Double(profile.age))
        bmr += profile.isMale ? 5 : -161
        
        let goalModifiers = [0.85, 1.0, 1.15] // Дефицит 15%, Норма, Профицит 15%
        return Int(round(bmr * profile.activityRaw * goalModifiers[profile.goalRaw]))
    }
    
    // 2. Расчет нормы воды (Стандарт Apple Health)
    static func calculateWater(weight: Double, isMale: Bool) -> Int {
        guard weight > 0 else { return 2000 }
        return Int(round(weight * (isMale ? 35.0 : 30.0)))
    }
    
    // 3. Индекс массы тела (ИМТ)
    static func calculateBMI(weight: Double, height: Double) -> Double {
        guard weight > 0, height > 0 else { return 0.0 }
        let heightInMeters = height / 100.0
        return weight / (heightInMeters * heightInMeters)
    }
}
