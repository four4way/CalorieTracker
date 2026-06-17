import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = TrackerViewModel()
    @State private var isSidebarOpen = false
    @State private var dragOffset: CGFloat = 0
    
    // Анимация для колец
    @State private var animatedCalorieProgress: CGFloat = 0
    @State private var animatedWaterProgress: CGFloat = 0
    
    let neonCoral = Color(red: 1.0, green: 0.41, blue: 0.38)
    let softGray = Color(red: 0.95, green: 0.95, blue: 0.97)
    
    var body: some View {
        ZStack(alignment: .leading) {
            GeometryReader { geometry in
                VStack(spacing: 0) {
                    // Шапка профиля
                    ProfileHeaderView(isSidebarOpen: $isSidebarOpen, viewModel: $viewModel)
                        .padding(.horizontal)
                        .padding(.top, 10)
                    
                    Spacer()
                    
                    // Кольца прогресса
                    ZStack {
                        Circle()
                            .trim(from: 0, to: animatedCalorieProgress)
                            .stroke(
                                neonCoral,
                                style: StrokeStyle(lineWidth: 14, lineCap: .round)
                            )
                            .frame(width: 240, height: 240)
                            .rotationEffect(.degrees(-90))
                            .shadow(color: neonCoral.opacity(0.3), radius: 8, x: 0, y: 4)
                        
                        Circle()
                            .trim(from: 0, to: animatedWaterProgress)
                            .stroke(
                                Color.blue,
                                style: StrokeStyle(lineWidth: 14, lineCap: .round)
                            )
                            .frame(width: 195, height: 195)
                            .rotationEffect(.degrees(-90))
                            .shadow(color: Color.blue.opacity(0.3), radius: 8, x: 0, y: 4)
                        
                        // ЦЕНТР — ЦИФРЫ
                        VStack(spacing: 8) {
                            VStack(spacing: 1) {
                                HStack(spacing: 10) {
                                    Image(systemName: "flame.fill").font(.system(size: 15, weight: .bold)).foregroundColor(neonCoral).shadow(color: neonCoral.opacity(0.4), radius: 4)
                                    Text("\(viewModel.consumedCaloriesForSelectedDate)").font(.system(size: 34, weight: .medium, design: .rounded)).foregroundColor(.primary).tracking(-0.5).shadow(color: neonCoral.opacity(0.3), radius: 6)
                                }
                                Text("из \(Int(viewModel.dynamicCalorieTarget)) ккал").font(.system(size: 10, weight: .medium, design: .rounded)).foregroundColor(.secondary)
                            }
                            
                            Divider()
                                .frame(width: 60)
                            
                            VStack(spacing: 1) {
                                HStack(spacing: 10) {
                                    Image(systemName: "drop.fill").font(.system(size: 15, weight: .bold)).foregroundColor(.blue).shadow(color: .blue.opacity(0.4), radius: 4)
                                    Text("\(viewModel.consumedWaterForSelectedDate)").font(.system(size: 34, weight: .medium, design: .rounded)).foregroundColor(.primary).tracking(-0.5).shadow(color: .blue.opacity(0.3), radius: 6)
                                }
                                Text("из \(Int(viewModel.dynamicWaterTarget)) мл").font(.system(size: 10, weight: .medium, design: .rounded)).foregroundColor(.secondary)
                            }
                        }
                        .zIndex(1)
                    }
                    .frame(maxWidth: .infinity)
                    
                    Spacer()
                    
                    // Зоны нажатия для тапа (быстрое добавление внизу)
                    VStack(spacing: 0) {
                        Button(action: {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                                viewModel.addFood(name: "Калории", calories: 200, protein: 0, fats: 0, carbs: 0)
                                updateAnimatedProgress()
                            }
                        }) {
                            Color.white.opacity(0.0001)
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        Button(action: {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                                viewModel.addWater(amount: 250)
                                updateAnimatedProgress()
                            }
                        }) {
                            Color.white.opacity(0.0001)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .frame(height: 120)
                    .padding(.bottom, 20)
                }
                .blur(radius: isSidebarOpen ? 5 : 0)
                .disabled(isSidebarOpen)
            }
            
            if isSidebarOpen {
                Color.black.opacity(0.3)
                    .edgesIgnoringSafeArea(.all)
                    .onTapGesture {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                            isSidebarOpen = false
                        }
                    }
                
                SidebarView(isSidebarOpen: $isSidebarOpen, viewModel: $viewModel)
                    .transition(.move(edge: .leading))
                    .zIndex(5)
            }
        }
        .appBackground() // Твой кастомный фон применяется здесь
        .blur(radius: isSidebarOpen ? 5 : 0)
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: isSidebarOpen)
        .gesture(
            DragGesture()
                .onChanged { gesture in
                    if isSidebarOpen && gesture.translation.width < 0 {
                        dragOffset = gesture.translation.width
                    }
                }
                .onEnded { gesture in
                    if isSidebarOpen && gesture.translation.width < -100 {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                            isSidebarOpen = false
                        }
                    }
                    dragOffset = 0
                }
        )
        .onAppear {
            viewModel.loadData()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                updateAnimatedProgress()
            }
        }
    }
    
    private func updateAnimatedProgress() {
        let calProgress = min(CGFloat(viewModel.consumedCaloriesForSelectedDate) / CGFloat(max(1, viewModel.dynamicCalorieTarget)), 1.0)
        let watProgress = min(CGFloat(viewModel.consumedWaterForSelectedDate) / CGFloat(max(1, viewModel.dynamicWaterTarget)), 1.0)
        
        withAnimation(.spring(response: 1.3, dampingFraction: 0.78)) {
            animatedCalorieProgress = calProgress
            animatedWaterProgress = watProgress
        }
    }
}

#Preview {
    ContentView()
}
