import SwiftUI

struct ParametersFormView: View {
    @ObservedObject var viewModel: ProfileViewModel
    @Binding var weightString: String
    @Binding var heightString: String
    @Binding var ageString: String
    
    @Binding var hasCalorieChanges: Bool
    @Binding var hasWaterChanges: Bool
    @FocusState.Binding var focusedField: SidebarView.Field?
    
    var body: some View {
        VStack(spacing: 16) {
            // Переключатель пола
            VStack(alignment: .leading, spacing: 6) {
                Text("ПОЛ").font(.system(size: 9, weight: .black)).foregroundColor(.white.opacity(0.35)).tracking(1.5)
                Picker("Пол", selection: $viewModel.isMale) {
                    Text("Мужчина").tag(true)
                    Text("Женщина").tag(false)
                }
                .pickerStyle(.segmented)
                .onChange(of: viewModel.isMale) { _, _ in
                    withAnimation { hasCalorieChanges = true; hasWaterChanges = true }
                }
            }
            
            // Числовые ячейки (Вес, Рост, Возраст)
            HStack(spacing: 10) {
                inputCell(title: "ВЕС (КГ)", value: $weightString, isWater: true, field: .weight)
                inputCell(title: "РОСТ (СМ)", value: $heightString, isWater: false, field: .height)
                inputCell(title: "ВОЗРАСТ", value: $ageString, isWater: false, field: .age)
            }
            
            Divider().background(Color.white.opacity(0.06))
            
            // Выбор фитнес-цели
            VStack(alignment: .leading, spacing: 6) {
                Text("ВАША ЦЕЛЬ").font(.system(size: 9, weight: .black)).foregroundColor(.white.opacity(0.35)).tracking(1.5)
                Picker("Цель", selection: $viewModel.goalRaw) {
                    Text("Похудение").tag(0)
                    Text("Баланс").tag(1)
                    Text("Набор массы").tag(2)
                }
                .pickerStyle(.segmented)
                .onChange(of: viewModel.goalRaw) { _, _ in withAnimation { hasCalorieChanges = true } }
            }
            
            // Выбор активности
            VStack(alignment: .leading, spacing: 6) {
                Text("ОБРАЗ ЖИЗНИ И ПОДВИЖНОСТЬ").font(.system(size: 9, weight: .black)).foregroundColor(.white.opacity(0.35)).tracking(1.5)
                Picker("Активность", selection: $viewModel.activityRaw) {
                    Text("Сидячий").tag(1.2)
                    Text("Умеренный").tag(1.375)
                    Text("Активный").tag(1.55)
                }
                .pickerStyle(.segmented)
                .onChange(of: viewModel.activityRaw) { _, _ in withAnimation { hasCalorieChanges = true } }
            }
        }
        .padding(14)
        .background(Color.white.opacity(0.02))
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Color.white.opacity(0.04), lineWidth: 0.8))
    }
    
    @ViewBuilder
    private func inputCell(title: String, value: Binding<String>, isWater: Bool, field: SidebarView.Field) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title).font(.system(size: 8, weight: .black)).foregroundColor(.white.opacity(0.25))
            TextField("", text: value)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .padding(.vertical, 8).padding(.horizontal, 10)
                .background(Color.white.opacity(0.04)).clipShape(RoundedRectangle(cornerRadius: 10))
                .keyboardType(field == .weight ? .decimalPad : .numberPad)
                .focused($focusedField, equals: field)
                .onChange(of: value.wrappedValue) { _, _ in
                    saveLocalData()
                    withAnimation {
                        hasCalorieChanges = true
                        if isWater { hasWaterChanges = true }
                    }
                }
        }
    }
    
    private func saveLocalData() {
        if let w = Double(weightString.replacingOccurrences(of: ",", with: ".")) { viewModel.weight = w }
        if let h = Double(heightString) { viewModel.height = h }
        if let a = Int(ageString) { viewModel.age = a }
    }
}
