import SwiftUI

struct BMIScaleView: View {
    @ObservedObject var viewModel: ProfileViewModel
    
    var body: some View {
        if viewModel.bmiValue > 0 {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.06), lineWidth: 4)
                    Circle()
                        .trim(from: 0.0, to: min(viewModel.bmiValue / 40.0, 1.0))
                        .stroke(viewModel.bmiColor, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .rotationEffect(Angle(degrees: -90))
                    
                    Text(String(format: "%.1f", viewModel.bmiValue))
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
                .frame(width: 42, height: 42)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("ИНДЕКС МАССЫ ТЕЛА (ИМТ)")
                        .font(.system(size: 8, weight: .black))
                        .foregroundColor(.white.opacity(0.35))
                        .tracking(0.5)
                    Text(viewModel.bmiStatus)
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(viewModel.bmiColor)
                }
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white.opacity(0.02))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.04), lineWidth: 0.8))
        }
    }
}
