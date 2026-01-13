import SwiftUI

struct LevelData: Identifiable {
    let id = UUID()
    var name: String
    
    let gridWidth: Int
    let gridHeight: Int
    
    var pixels: [PixelData]
    
    var paletteModels: [ColorModel]
    
    var palette: [Color] {
        return paletteModels.map { $0.toSwiftUIColor }
    }
    
    var maxDimension: Int {
        max(gridWidth, gridHeight)
    }
}

extension LevelData: Equatable {
    static func == (lhs: LevelData, rhs: LevelData) -> Bool {
        // So sánh các thuộc tính quan trọng để biết level có thay đổi không
        // Nếu LevelData là struct, Swift thường tự động làm điều này nếu bạn khai báo ': Equatable'
        // Nhưng ở đây ta viết rõ ra để chắc chắn.
        return lhs.gridWidth == rhs.gridWidth &&
               lhs.gridHeight == rhs.gridHeight &&
               lhs.pixels == rhs.pixels // Quan trọng: So sánh mảng pixel
    }
}
