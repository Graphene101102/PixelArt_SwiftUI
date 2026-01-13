//import SwiftUI
//
//extension LevelData {
//    static var mockHeart: LevelData {
//        let size = 11 // Grid 11x11
//        var pixels: [PixelData] = []
//        let palette: [Color] = [.white, .red, .black] // 1: Trắng (nền), 2: Đỏ (tim), 3: Đen (viền)
//        
//        // Vẽ hình trái tim đơn giản trên ma trận
//        // 0: Nền, 1: Tim
//        let heartPattern: [Int] = [
//            0,0,0,0,0,0,0,0,0,0,0,
//            0,0,1,1,0,0,0,1,1,0,0,
//            0,1,1,1,1,0,1,1,1,1,0,
//            0,1,1,1,1,1,1,1,1,1,0,
//            0,1,1,1,1,1,1,1,1,1,0,
//            0,0,1,1,1,1,1,1,1,0,0,
//            0,0,0,1,1,1,1,1,0,0,0,
//            0,0,0,0,1,1,1,0,0,0,0,
//            0,0,0,0,0,1,0,0,0,0,0,
//            0,0,0,0,0,0,0,0,0,0,0,
//            0,0,0,0,0,0,0,0,0,0,0
//        ]
//        
//        for y in 0..<size {
//            for x in 0..<size {
//                let index = y * size + x
//                let value = index < heartPattern.count ? heartPattern[index] : 0
//                
//                // Logic giả: Nếu là tim (1) -> Màu đỏ (Index 1 trong palette, số hiển thị là 2)
//                // Nếu là nền (0) -> Màu trắng (Index 0 trong palette, số hiển thị là 1)
//                let colorIndex = value == 1 ? 1 : 0
//                let number = colorIndex + 1
//                let color = palette[colorIndex]
//                
//                // Để test visual: Tự động tô sẵn một vài ô để xem hiệu ứng đã tô
//                let isColoredPre = (x % 3 == 0) // Giả vờ tô vài ô ngẫu nhiên
//                
//                pixels.append(PixelData(x: x, y: y, targetColor: color, isColored: isColoredPre, number: number))
//            }
//        }
//        
//        return LevelData(name: "Heart Preview", gridSize: size, pixels: pixels, palette: palette)
//    }
//}
