import SwiftUI

// Компонент фона, который адаптируется под тему оформления iOS
struct AppBackground: ViewModifier {
    func body(content: Content) -> some View {
        ZStack {
            // Системный сгруппированный фон Apple
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            // Сюда накладывается сам интерфейс экрана
            content
        }
    }
}

// Расширение, чтобы вызывать фон одной легкой строчкой
extension View {
    func appBackground() -> some View {
        self.modifier(AppBackground())
    }
}
