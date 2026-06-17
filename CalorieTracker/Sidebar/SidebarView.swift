import SwiftUI
import PhotosUI

struct SidebarView: View {
    @Binding var isOpen: Bool
    @StateObject private var viewModel = ProfileViewModel()
    @FocusState var focusedField: Field?
    
    @State private var weightString: String = ""
    @State private var heightString: String = ""
    @State private var ageString: String = ""
    
    @State private var hasCalorieChanges: Bool = false
    @State private var hasWaterChanges: Bool = false
    
    // ⚡️ НОВАЯ ПЕРЕМЕННАЯ ДЛЯ НАТИВНОГО СДВИГА ШТОРКИ ПАЛЬЦЕМ
    @State private var dragOffset: CGFloat = 0.0
    
    let neonCoral = Color(red: 1.0, green: 0.28, blue: 0.24)
    let neonElectricBlue = Color(red: 0.0, green: 0.5, blue: 1.0)
    
    enum Field { case name, weight, height, age, customWeight }
    
    var body: some View {
        ZStack(alignment: .leading) {
            if isOpen {
                // Фоновая подложка (Затемнение)
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .environment(\.colorScheme, .dark)
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    .opacity(Double(1.0 - (dragOffset / -300.0))) // Плавное затухание фона при свайпе
                    .onTapGesture {
                        if focusedField != nil {
                            focusedField = nil
                        } else {
                            withAnimation(.easeInOut(duration: 0.25)) { isOpen = false }
                        }
                    }
                    .zIndex(1)
                
                // Главное выдвижное меню
                ScrollViewReader { proxy in
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: 20) {
                            
                            // 1. Аватар и имя
                            ProfileHeaderView(viewModel: viewModel, focusedField: $focusedField)
                            
                            // Невидимый разделитель для тапа
                            Color.black.opacity(0.0001)
                                .frame(height: 10)
                                .contentShape(Rectangle())
                                .onTapGesture { handleVoidTap() }
                            
                            // 2. Сетка параметров ввода
                            ParametersFormView(
                                viewModel: viewModel,
                                weightString: $weightString,
                                heightString: $heightString,
                                ageString: $ageString,
                                hasCalorieChanges: $hasCalorieChanges,
                                hasWaterChanges: $hasWaterChanges,
                                focusedField: $focusedField
                            )
                            // Невидимый разделитель для тапа
                            Color.black.opacity(0.0001)
                                .frame(height: 10)
                                .contentShape(Rectangle())
                                .onTapGesture { handleVoidTap() }
                            
                            // Кнопки расчета калорий и воды
                            VStack(spacing: 12) {
                                if hasCalorieChanges && !weightString.isEmpty {
                                    calculationButton(title: "Рассчитать калории", value: "\(viewModel.liveCalories) ккал", color: neonCoral, icon: "flame.fill") { hasCalorieChanges = false }
                                }
                                if hasWaterChanges && !weightString.isEmpty {
                                    calculationButton(title: "Рассчитать норму воды", value: "\(viewModel.liveWater) мл", color: neonElectricBlue, icon: "drop.fill") { hasWaterChanges = false }
                                }
                            }
                            
                            // 3. Виджет истории веса и графика
                            WeightHistoryWidget(viewModel: viewModel, weightString: $weightString, focusedField: $focusedField)
                                .id("weightWidget")
                            
                            // Невидимый разделитель для тапа
                            Color.black.opacity(0.0001)
                                .frame(height: 10)
                                .contentShape(Rectangle())
                                .onTapGesture { handleVoidTap() }
                            
                            // 4. Кружок ИМТ
                            BMIScaleView(viewModel: viewModel)
                            
                            // Интерактивная зона в самом низу
                            Spacer(minLength: 140)
                                .frame(maxWidth: .infinity)
                                .contentShape(Rectangle())
                                .background(Color.black.opacity(0.0001))
                                .onTapGesture { handleVoidTap() }
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 20)
                    }
                    .onChange(of: focusedField) { _, newValue in
                        if newValue == .customWeight {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                                withAnimation(.spring(response: 0.42, dampingFraction: 0.8)) {
                                    proxy.scrollTo("weightWidget", anchor: .center)
                                }
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                // ⚡️ НАТИВНОЕ СМЕЩЕНИЕ: Привязываем шторку к движению пальца по горизонтали
                .offset(x: min(0, dragOffset))
                .zIndex(2)
                .transition(.move(edge: .leading))
                
                // ⚡️ ЖЕЛЕЗОБЕТОННЫЙ ЖЕСТ: Двигает шторку вместе с пальцем и уносит влево при смахивании
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            focusedField = nil // Прячем клавиатуру при начале свайпа
                            // Позволяем сдвигать шторку только влево (в сторону закрытия)
                            if value.translation.width < 0 {
                                dragOffset = value.translation.width
                            }
                        }
                        .onEnded { value in
                            // Если смахнули влево сильнее чем на 70 пикселей ИЛИ скорость взмаха была высокой — закрываем
                            if value.translation.width < -70 || value.predictedEndTranslation.width < -100 {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.82)) {
                                    isOpen = false
                                }
                            } else {
                                // Если жест был слабым — мягко возвращаем шторку на место
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                    dragOffset = 0
                                }
                            }
                            // Сбрасываем оффсет после окончания анимации
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                if !isOpen { dragOffset = 0 }
                            }
                        }
                )
            }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .animation(.spring(response: 0.38, dampingFraction: 0.85), value: isOpen)
        .onAppear {
            viewModel.loadImage()
            weightString = viewModel.weight == 0 ? "" : String(format: "%.1f", viewModel.weight)
            heightString = viewModel.height == 0 ? "" : String(format: "%.0f", viewModel.height)
            ageString = viewModel.age == 0 ? "" : String(viewModel.age)
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("CloseSidebar"))) { _ in
            withAnimation(.easeInOut(duration: 0.25)) { isOpen = false }
        }
    }
    
    private func handleVoidTap() {
        if focusedField != nil {
            focusedField = nil
        } else {
            withAnimation(.easeInOut(duration: 0.25)) { isOpen = false }
        }
    }
    
    @ViewBuilder
    private func calculationButton(title: String, value: String, color: Color, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: {
            if let w = Double(weightString.replacingOccurrences(of: ",", with: ".")) { viewModel.weight = w }
            if let h = Double(heightString) { viewModel.height = h }
            if let a = Int(ageString) { viewModel.age = a }
            focusedField = nil
            withAnimation { action() }
        }) {
            HStack {
                Image(systemName: icon).foregroundColor(color)
                VStack(alignment: .leading) {
                    Text(title).font(.system(size: 13, weight: .bold)).foregroundColor(.white)
                    Text("Данные синхронизированы").font(.system(size: 11)).foregroundColor(.white.opacity(0.45))
                }
                Spacer()
                Text(value).font(.system(size: 16, weight: .bold)).foregroundColor(color)
            }
            .padding(16).background(Color.white.opacity(0.03)).clipShape(RoundedRectangle(cornerRadius: 18))
        }.buttonStyle(PlainButtonStyle())
    }
}
