import SwiftUI
import Combine

// ViewModel xử lý logic Game
class GameViewModel: ObservableObject {
    @Published var level: LevelData
    @Published var selectedColorIndex: Int = 0
    @Published var scale: CGFloat = 1.0
    @Published private var lastScale: CGFloat = 1.0
    @Published var offset: CGSize = .zero
    @Published private var lastOffset: CGSize = .zero
    
    @Published var iscomplete: Bool = false
    
    private var lastPaintedIndex: Int? = nil
    
    @Published var isPanMode: Bool = false
    
    
    // Số đang chọn (Index + 1)
    var currentNumber: Int { selectedColorIndex + 1 }
    
    init(level: LevelData) {
        self.level = level
    }
    
    // Hàm xử lý chạm tay
    func handleTap(at location: CGPoint, canvasSize: CGSize) {
        let gridW = CGFloat(level.gridWidth)
        let gridH = CGFloat(level.gridHeight)
        
        // 1. Tính kích thước 1 ô pixel
        let pixelSize = min(canvasSize.width / gridW, canvasSize.height / gridH)
        
        // 2. Tính phần thừa ra (để căn giữa)
        let totalContentWidth = pixelSize * gridW
        let totalContentHeight = pixelSize * gridH
        let startX = (canvasSize.width - totalContentWidth) / 2
        let startY = (canvasSize.height - totalContentHeight) / 2
        
        // 3. Tính tọa độ tương đối sau khi trừ Pan (offset) và Zoom (scale)
        // Công thức: (Tọa độ chạm - Offset hiện tại - Tâm màn hình) / Scale + Tâm màn hình
        let centerX = canvasSize.width / 2
        let centerY = canvasSize.height / 2
        
        let adjustedX = (location.x - offset.width - centerX) / scale + centerX
        let adjustedY = (location.y - offset.height - centerY) / scale + centerY
        
        // 4. Ra chỉ số cột/dòng
        let gridX = adjustedX - startX
        let gridY = adjustedY - startY
        
        let col = Int(gridX / pixelSize)
        let row = Int(gridY / pixelSize)
        
        // 6. Kiểm tra hợp lệ và tô màu
        if col >= 0 && col < level.gridWidth && row >= 0 && row < level.gridHeight {
            // Tìm pixel trong mảng
            if let index = level.pixels.firstIndex(where: { $0.x == col && $0.y == row }) {
                attemptToColor(pixelIndex: index)
            }
        }
    }
    
    //hàm xử lý kéo nhiều ô tô màu
    func handleDrag(at location: CGPoint, canvasSize: CGSize) {
            let gridW = CGFloat(level.gridWidth)
            let gridH = CGFloat(level.gridHeight)
            let pixelSize = min(canvasSize.width / gridW, canvasSize.height / gridH)
            
            let totalContentWidth = pixelSize * gridW
            let totalContentHeight = pixelSize * gridH
            let startX = (canvasSize.width - totalContentWidth) / 2
            let startY = (canvasSize.height - totalContentHeight) / 2
            
            let centerX = canvasSize.width / 2
            let centerY = canvasSize.height / 2
            
            let adjustedX = (location.x - offset.width - centerX) / scale + centerX
            let adjustedY = (location.y - offset.height - centerY) / scale + centerY
            
            let gridX = adjustedX - startX
            let gridY = adjustedY - startY
            
            let col = Int(gridX / pixelSize)
            let row = Int(gridY / pixelSize)
            
            if col >= 0 && col < level.gridWidth && row >= 0 && row < level.gridHeight {
                if let index = level.pixels.firstIndex(where: { $0.x == col && $0.y == row }) {
                    // Nếu ô này khác với ô vừa tô tức thì, thì mới tô tiếp
                    if index != lastPaintedIndex {
                        attemptToColor(pixelIndex: index)
                        lastPaintedIndex = index
                    }
                }
            }
        }
        
        // Gọi khi nhấc tay lên để reset
        func endDrag() {
            lastPaintedIndex = nil
        }

    
    func attemptToColor(pixelIndex: Int) {
        let pixel = level.pixels[pixelIndex]
        if pixel.isColored { return } // Đã tô rồi thì thôi
        
        if currentNumber == pixel.number {
            // Tô đúng -> Rung nhẹ
            level.pixels[pixelIndex].isColored = true
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
            
            checkComplete()
        } else {
            // Tô sai -> Rung báo lỗi
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.error)
        }
    }
    
    private func checkComplete () {
        
        let requiredPixels = level.pixels.filter{ $0.number > 0}
        
        let allColored = requiredPixels.allSatisfy{ $0.isColored }
        
        if allColored {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                self.iscomplete = true
            }
        }
    }
    
    // --- LOGIC GESTURE MỚI ---
        
        func onZoomChanged(value: CGFloat) {
            let nextScale = lastScale * value
            
            // Giới hạn Zoom (từ 0.5x đến 10x)
            if nextScale >= 0.5 && nextScale <= 10 {
                self.scale = nextScale
            }
        }
        
        func onZoomEnded() {
            self.lastScale = self.scale
        }
        
        func onDragChanged(translation: CGSize) {
            self.offset = CGSize(
                width: lastOffset.width + translation.width,
                height: lastOffset.height + translation.height
            )
        }
        
        func onDragEnded() {
            self.lastOffset = self.offset
        }
    
    
}
