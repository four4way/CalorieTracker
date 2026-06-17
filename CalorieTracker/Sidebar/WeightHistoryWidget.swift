import SwiftUI
import Charts

struct WeightHistoryWidget: View {
    @ObservedObject var viewModel: ProfileViewModel
    @Binding var weightString: String
    @FocusState.Binding var focusedField: SidebarView.Field?
    
    @State private var isChartExpanded: Bool = false
    @State private var customWeightInput: String = ""
    @State private var customDateSelection: Date = Date()
    @State private var selectedPeriod: Int = 1
    
    private var filteredHistory: [WeightRecord] {
        let calendar = Calendar.current
        let now = Date()
        
        switch selectedPeriod {
        case 0: // Неделя
            return viewModel.weightHistory.filter {
                if let diff = calendar.dateComponents([.day], from: $0.fullDate, to: now).day { return diff <= 7 }
                return false
            }
        case 1: // Месяц
            return viewModel.weightHistory.filter {
                if let diff = calendar.dateComponents([.day], from: $0.fullDate, to: now).day { return diff <= 30 }
                return false
            }
        case 2: // Год
            return viewModel.weightHistory.filter {
                if let diff = calendar.dateComponents([.day], from: $0.fullDate, to: now).day { return diff <= 365 }
                return false
            }
        default: // Всё время
            return viewModel.weightHistory
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center) {
                HStack(spacing: 4) {
                    Image(systemName: "chart.xyaxis.line")
                        .foregroundColor(.purple)
                        .font(.system(size: 11))
                    Text("ИЗМЕНЕНИЕ ВЕСА")
                        .font(.system(size: 9, weight: .black))
                        .foregroundColor(.white.opacity(0.35))
                        .tracking(1.5)
                }
                
                Spacer()
                
                Picker("", selection: $selectedPeriod) {
                    Text("Н").tag(0)
                    Text("М").tag(1)
                    Text("Г").tag(2)
                    Text("Всё").tag(3)
                }
                .pickerStyle(.segmented)
                .frame(width: 140)
                .scaleEffect(0.85)
                .onTapGesture { }
            }
            
            LineChartView(history: filteredHistory)
                .padding(.top, 6)
            
            if isChartExpanded {
                ExpandedWeightPanelView(
                    viewModel: viewModel,
                    weightString: $weightString,
                    customWeightInput: $customWeightInput,
                    customDateSelection: $customDateSelection,
                    focusedField: $focusedField
                )
                .transition(.opacity.combined(with: .move(edge: .top)))
                .onTapGesture {}
            }
        }
        .padding(14)
        .background(Color.white.opacity(0.02))
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Color.white.opacity(0.04), lineWidth: 0.8))
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                isChartExpanded.toggle()
            }
        }
    }
}
// MARK: - ИНТЕРАКТИВНЫЙ ЛИНЕЙНЫЙ ГРАФИК APPLE STYLE

struct LineChartView: View {
    let history: [WeightRecord]
    @State private var selectedRecord: WeightRecord? = nil
    
    // УМНОЕ ФОРМАТИРОВАНИЕ ДАТЫ: Добавляет год, только если он НЕ текущий
    private func formatAxisDate(_ date: Date) -> String {
        let calendar = Calendar.current
        let currentYear = calendar.component(.year, from: Date())
        let recordYear = calendar.component(.year, from: date)
        
        let formatter = DateFormatter()
        if currentYear == recordYear {
            formatter.dateFormat = "dd.MM"
        } else {
            formatter.dateFormat = "dd.MM.yy"
        }
        return formatter.string(from: date)
    }
    
    var body: some View {
        if history.isEmpty {
            VStack {
                Spacer()
                Text("Нет записей за период")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.25))
                Spacer()
            }
            .frame(height: 110)
            .frame(maxWidth: .infinity)
        } else {
            VStack(spacing: 8) {
                // ВЕРХНЯЯ ПАНЕЛЬ: Вес крупно и сочно
                HStack {
                    if let selected = selectedRecord {
                        Text("\(String(format: "%.1f", selected.value)) кг")
                            .font(.system(size: 14, weight: .black, design: .rounded))
                            .foregroundColor(.purple)
                    } else {
                        Text("Проведите по графику")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.white.opacity(0.2))
                    }
                    Spacer()
                }
                .padding(.horizontal, 6)
                .frame(height: 16)
                
                Chart {
                    ForEach(history) { record in
                        // ⚡️ ИСПРАВЛЕНО: Заменили метод сглаживания линии на .linear, чтобы убрать моргание!
                        LineMark(
                            x: .value("Дата", record.fullDate),
                            y: .value("Вес", record.value)
                        )
                        .interpolationMethod(.linear)
                        .foregroundStyle(LinearGradient(colors: [.purple, Color(red: 0.8, green: 0.3, blue: 1.0)], startPoint: .leading, endPoint: .trailing))
                        .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
                        
                        PointMark(
                            x: .value("Дата", record.fullDate),
                            y: .value("Вес", record.value)
                        )
                        .foregroundStyle(selectedRecord?.id == record.id ? .purple : .white)
                        .symbolSize(selectedRecord?.id == record.id ? 60 : 30)
                    }
                }
                .chartYScale(domain: minWeight...maxWeight)
                .chartXAxis {
                    let axisValues = [selectedRecord?.fullDate].compactMap { $0 }
                    AxisMarks(values: axisValues) { _ in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5)).foregroundStyle(.white.opacity(0.05))
                        if let selectedDate = selectedRecord?.fullDate {
                            AxisValueLabel(formatAxisDate(selectedDate))
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .foregroundStyle(.purple)
                        }
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading) { _ in
                        AxisValueLabel()
                            .font(.system(size: 9, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.25))
                    }
                }
                .chartOverlay { proxy in
                    GeometryReader { geo in
                        Rectangle()
                            .fill(.clear)
                            .contentShape(Rectangle())
                            .gesture(
                                DragGesture(minimumDistance: 0)
                                    .onChanged { value in
                                        let location = value.location
                                        if let dateSelected: Date = proxy.value(atX: location.x),
                                           let closest = history.min(by: { abs($0.fullDate.timeIntervalSince(dateSelected)) < abs($1.fullDate.timeIntervalSince(dateSelected)) }) {
                                            // ⚡️ ИСПРАВЛЕНО: Убрали тяжелую анимацию смены точек, теперь переключение мгновенное и жесткое
                                            selectedRecord = closest
                                        }
                                    }
                            )
                    }
                }
                .frame(height: 110)
                .padding(.horizontal, 4)
            }
        }
    }
    
    private var minWeight: Double {
        let values = history.map { $0.value }
        return (values.min() ?? 50.0) - 3.0
    }
    
    private var maxWeight: Double {
        let values = history.map { $0.value }
        return (values.max() ?? 100.0) + 3.0
    }
}
// MARK: - ВЫДВИЖНАЯ ПАНЕЛЬ ФИКСАЦИИ И РУЧНОГО ВВОДА ВЕСА

struct ExpandedWeightPanelView: View {
    @ObservedObject var viewModel: ProfileViewModel
    @Binding var weightString: String
    @Binding var customWeightInput: String
    @Binding var customDateSelection: Date
    @FocusState.Binding var focusedField: SidebarView.Field?
    
    @State private var showCalendarSheet: Bool = false
    
    private var dayNumberString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: customDateSelection)
    }
    
    private var isNotToday: Bool {
        !Calendar.current.isDateInToday(customDateSelection)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Divider()
                .background(Color.white.opacity(0.06))
                .padding(.vertical, 4)
            
            // Быстрая кнопка записи текущего веса
            Button(action: {
                viewModel.addWeightRecord()
                weightString = String(format: "%.1f", viewModel.weight)
            }) {
                HStack {
                    Image(systemName: "plus.circle.fill").foregroundColor(.purple)
                    Text("Зафиксировать текущий вес: \(String(format: "%.1f", viewModel.weight)) кг")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                    Spacer()
                }
                .padding(10)
                .background(Color.purple.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(PlainButtonStyle())
            
            // Форма ручного ввода
            VStack(alignment: .leading, spacing: 8) {
                Text("ДОБАВИТЬ ДРУГУЮ ЗАПИСЬ")
                    .font(.system(size: 8, weight: .black)).foregroundColor(.white.opacity(0.25)).tracking(0.5)
                
                HStack(spacing: 8) {
                    TextField("Вес", text: $customWeightInput)
                        .keyboardType(.decimalPad)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .padding(10).background(Color.white.opacity(0.04)).clipShape(RoundedRectangle(cornerRadius: 8))
                        .focused($focusedField, equals: .customWeight)
                        .foregroundColor(.white)
                    
                    HStack(spacing: 6) {
                        if isNotToday {
                            Button(action: {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    customDateSelection = Date()
                                }
                            }) {
                                Image(systemName: "arrow.uturn.backward.circle.fill")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.purple.opacity(0.8))
                            }
                            .buttonStyle(PlainButtonStyle())
                            .transition(.scale.combined(with: .opacity))
                        }
                        
                        Button(action: {
                            focusedField = nil
                            showCalendarSheet = true
                        }) {
                            Text(dayNumberString)
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                                .foregroundColor(isNotToday ? .purple : .white)
                                .frame(width: 38, height: 38)
                                .background(isNotToday ? Color.purple.opacity(0.12) : Color.white.opacity(0.06))
                                .clipShape(Circle())
                                .overlay(Circle().stroke(isNotToday ? Color.purple.opacity(0.4) : Color.white.opacity(0.1), lineWidth: 0.8))
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .sheet(isPresented: $showCalendarSheet) {
                        VStack(spacing: 20) {
                            DatePicker("Выберите дату", selection: $customDateSelection, displayedComponents: [.date])
                                .datePickerStyle(.graphical)
                                .environment(\.locale, Locale(identifier: "ru_RU"))
                                .padding()
                            
                            Button("Готово") {
                                showCalendarSheet = false
                            }
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.purple)
                            .padding(.bottom, 10)
                        }
                        .presentationDetents([.medium])
                        .presentationDragIndicator(.visible)
                    }
                    
                    Button(action: handleAddCustomWeight) {
                        Text("Добавить")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 16).padding(.vertical, 11)
                            .background(Color.purple)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
    }
    
    private func handleAddCustomWeight() {
        let cleanInput = customWeightInput.replacingOccurrences(of: ",", with: ".")
        if let val = Double(cleanInput) {
            viewModel.addWeightRecord(customValue: val, customDate: customDateSelection)
            weightString = String(format: "%.1f", viewModel.weight)
            customWeightInput = ""
            focusedField = nil
        }
    }
}

extension View {
    @ViewBuilder
    func overflowScrollIfNeeded() -> some View {
        ScrollView(.vertical, showsIndicators: true) { self }
    }
}
