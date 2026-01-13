import SwiftUI

struct ColorButton: View {
    let color: Color
    let number: Int
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(color)
                    .frame(width: 40, height: 40)
                    .overlay(Circle().stroke(Color.gray, lineWidth: 1))
                
                Text("\(number)")
                    .foregroundColor(color.description.contains("white") ? .black : .white) // Logic đơn giản để tương phản
                    .font(.caption.bold())
                    .shadow(radius: 1)
                
                if isSelected {
                    Circle()
                        .stroke(Color.blue, lineWidth: 3)
                        .frame(width: 48, height: 48)
                }
            }
        }
    }
}

//#Preview("Color Buttons", traits: .sizeThatFitsLayout) {
//    HStack(spacing: 20) {
//        // Trạng thái được chọn
//        ColorButton(color: .red, number: 1, isSelected: true) {}
//        
//        // Trạng thái bình thường
//        ColorButton(color: .blue, number: 2, isSelected: false) {}
//    }
//    .padding()
//}
