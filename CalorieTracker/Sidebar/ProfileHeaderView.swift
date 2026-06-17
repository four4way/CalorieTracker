import SwiftUI
import PhotosUI

struct ProfileHeaderView: View {
    @ObservedObject var viewModel: ProfileViewModel
    @State private var selectedItem: PhotosPickerItem? = nil
    @FocusState.Binding var focusedField: SidebarView.Field?
    
    var body: some View {
        HStack(spacing: 16) {
            PhotosPicker(selection: $selectedItem, matching: .images) {
                if let uiImage = viewModel.profileImage {
                    Image(uiImage: uiImage).resizable().scaledToFill()
                } else {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 52))
                        .foregroundColor(.blue.opacity(0.8))
                }
            }
            .frame(width: 52, height: 52).clipShape(Circle())
            .onChange(of: selectedItem) { _, newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                       let uiImage = UIImage(data: data) {
                        await MainActor.run { viewModel.saveImage(uiImage) }
                    }
                }
            }
            
            TextField("Ваше имя", text: $viewModel.userName)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .focused($focusedField, equals: .name)
                .fixedSize(horizontal: true, vertical: false)
            
            Button(action: {
                if focusedField != nil {
                    focusedField = nil
                } else {
                    NotificationCenter.default.post(name: NSNotification.Name("CloseSidebar"), object: nil)
                }
            }) {
                Color.black.opacity(0.0001)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .frame(height: 52)
        .padding(.top, 20)
    }
}
