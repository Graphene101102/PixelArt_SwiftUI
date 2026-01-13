import SwiftUI

struct PixelData: Identifiable, Hashable {
    let id = UUID()
    let x: Int
    let y: Int
    let rawColor: ColorModel
    var isColored: Bool = false
    var number: Int
    
    var displayColor: Color {
            return rawColor.toSwiftUIColor
        }
}

extension PixelData: Equatable {
    static func == (lhs: PixelData, rhs: PixelData) -> Bool {
        return lhs.x == rhs.x &&
               lhs.y == rhs.y &&
               lhs.number == rhs.number &&
               lhs.rawColor == rhs.rawColor &&
               lhs.isColored == rhs.isColored
    }
}
