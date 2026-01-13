import SwiftUI

struct LevelCard: View {
    let level: LevelData
    var body: some View {
        VStack {
            // Preview thu nhỏ của level (vẽ bằng canvas nhỏ)
            Canvas { context, size in
                let w = size.width / CGFloat(level.gridWidth)
                let h = size.width / CGFloat(level.gridHeight)
                for pixel in level.pixels {
                    let rect = CGRect(x: CGFloat(pixel.x)*w, y: CGFloat(pixel.y)*h, width: w, height: h)
                    context.fill(Path(rect), with: .color(pixel.rawColor.toSwiftUIColor))
                }
            }
            .frame(height: 150)
            .cornerRadius(8)
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.gray.opacity(0.3)))
            
            Text(level.name)
                .font(.caption)
                .foregroundColor(.primary)
        }
        .shadow(radius: 2)
    }
}

//#Preview {
//    LevelCard(level: LevelData.mockHeart)
//        .frame(width: 180)
//        .padding()
//}
