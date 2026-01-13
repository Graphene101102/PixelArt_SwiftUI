import SwiftUI

struct LevelCompletedView: View {
    let level: LevelData
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.9).ignoresSafeArea()
            
            VStack(spacing: 30) {
                Text("HOÀN THÀNH!")
                    .font(.system(size: 40, weight: .heavy))
                    .foregroundColor(.yellow)
                    .shadow(color: .orange, radius: 10)
                    .scaleEffect(1.1)
                
                // Vẽ lại bức tranh hoàn chỉnh
                Canvas { context, size in
                    let w = size.width / CGFloat(level.gridWidth)
                    let h = size.height / CGFloat(level.gridHeight)
                    
                    for pixel in level.pixels {
                        if pixel.number > 0 {
                            let rect = CGRect(x: CGFloat(pixel.x)*w, y: CGFloat(pixel.y)*h, width: w, height: h)
                            context.fill(Path(rect), with: .color(pixel.rawColor.toSwiftUIColor))
                        }
                    }
                }
                .frame(width: 300, height: 300)
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: .white.opacity(0.5), radius: 20)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.yellow, lineWidth: 4)
                )
                
                Text(level.name)
                    .font(.title2)
                    .foregroundColor(.white)
                    .padding(.top)
                
                Button(action: {
                    dismiss() 
                }) {
                    Text("Tiếp tục")
                        .font(.headline)
                        .foregroundColor(.black)
                        .padding()
                        .frame(maxWidth: 200)
                        .background(Color.yellow)
                        .cornerRadius(25)
                }
            }
            .padding()
        }
    }
}
#Preview {
    // 1. Tạo dữ liệu giả lập (Mock Data) tại chỗ
        // Tạo một level hình trái tim nhỏ 5x5
        let red = ColorModel(r: 1, g: 0.2, b: 0.2) // Màu đỏ
        let palette = [red]
        
        var pixels: [PixelData] = []
        
        // Vẽ hình trái tim 5x5
        // . X . X . (Hàng 0)
        // X X X X X (Hàng 1)
        // X X X X X (Hàng 2)
        // . X X X . (Hàng 3)
        // . . X . . (Hàng 4)
        let heartPattern: [(Int, Int)] = [
            (1,0), (3,0),
            (0,1), (1,1), (2,1), (3,1), (4,1),
            (0,2), (1,2), (2,2), (3,2), (4,2),
            (1,3), (2,3), (3,3),
            (2,4)
        ]
        
        // Tạo grid 5x5
        for y in 0..<5 {
            for x in 0..<5 {
                // Kiểm tra xem tọa độ này có trong mẫu trái tim không
                if heartPattern.contains(where: { $0.0 == x && $0.1 == y }) {
                    pixels.append(PixelData(
                        x: x, y: y,
                        rawColor: red,
                        isColored: true, // Giả vờ là đã tô xong
                        number: 1
                    ))
                } else {
                    // Nền trắng
                    pixels.append(PixelData(
                        x: x, y: y,
                        rawColor: ColorModel(r: 1, g: 1, b: 1),
                        isColored: true,
                        number: 0
                    ))
                }
            }
        }
        
        let mockLevel = LevelData(
            name: "Trái Tim Demo",
            gridWidth: 5,
            gridHeight: 5,
            pixels: pixels,
            paletteModels: palette
        )

        // 2. Trả về View cần xem
        return LevelCompletedView(level: mockLevel)
}
