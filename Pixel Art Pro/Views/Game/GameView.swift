import SwiftUI

// 1. EXTENSION XỬ LÝ GESTURE (Theo yêu cầu của bạn)
extension View {
    @ViewBuilder
    func applyGameGesture(
        isPanMode: Bool,
        panGesture: some Gesture,
        drawGesture: some Gesture
    ) -> some View {
        if isPanMode {
            // Khi ở chế độ Pan: Chỉ gắn gesture Pan/Zoom
            self.gesture(panGesture)
        } else {
            // Khi ở chế độ Vẽ: Chỉ gắn gesture Vẽ
            self.gesture(drawGesture)
        }
    }
}

// 2. MAIN VIEW
struct GameView: View {
    @StateObject var viewModel: GameViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 0) {
            VStack {
                // --- HEADER ---
                HStack {
                    Text(viewModel.level.name)
                        .font(.headline)
                        .lineLimit(1)
                    Spacer()
                    Text("\(Int(progress * 100))%")
                        .bold()
                        .monospacedDigit()
                        .padding(8)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(8)
                }
                .padding()
                .background(Color.white)
                .shadow(radius: 1)
                
                // --- THANH CÔNG CỤ (CHUYỂN CHẾ ĐỘ) ---
                HStack {
                    Spacer()
                    Picker("Chế độ", selection: $viewModel.isPanMode) {
                        Image(systemName: "pencil.tip").tag(false)      // Vẽ
                        Image(systemName: "hand.draw.fill").tag(true)   // Di chuyển
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 150)
                    .padding(.vertical, 8)
                    .padding(.trailing)
                }
                .background(Color.white)
            }
            .zIndex(100)
            
            // --- CANVAS ---
            GeometryReader { geometry in
                let size = geometry.size
                
                ZStack {
                    Color(UIColor.systemGroupedBackground).ignoresSafeArea()
                    
                    // Canvas hiển thị
                    Canvas { context, canvasSize in
                        drawLevel(context: context, size: canvasSize, containerSize: size)
                    }
                    .scaleEffect(viewModel.scale)
                    .offset(viewModel.offset)
                    // --- ÁP DỤNG EXTENSION TẠI ĐÂY ---
                    .applyGameGesture(
                        isPanMode: viewModel.isPanMode,
                        panGesture: panAndZoomGesture,
                        drawGesture: drawGesture(size: size)
                    )
                    // Tap gesture (vẫn cần thiết để chấm điểm lẻ)
                    .onTapGesture(coordinateSpace: .local) { location in
                        if !viewModel.isPanMode {
                            viewModel.handleTap(at: location, canvasSize: size)
                        }
                    }
                }
            }
            .clipped()
            // --- PALETTE (CHỌN MÀU) ---
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(0..<viewModel.level.palette.count, id: \.self) { index in
                        ColorButton(
                            color: viewModel.level.palette[index],
                            number: index + 1,
                            isSelected: viewModel.selectedColorIndex == index
                        ) {
                            viewModel.selectedColorIndex = index
                        }
                    }
                }
                .padding()
            }
            .background(Color.white)
            .shadow(radius: 5, y: -5)
        }
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $viewModel.iscomplete) {
            LevelCompletedView(level: viewModel.level)
        }
    }
    
    // --- CÁC GESTURE ĐƯỢC ĐỊNH NGHĨA RIÊNG ---
    
    // 1. Gesture cho chế độ Pan (Bao gồm cả Zoom)
    var panAndZoomGesture: some Gesture {
        SimultaneousGesture(
            MagnificationGesture()
                .onChanged { val in viewModel.onZoomChanged(value: val) }
                .onEnded { _ in viewModel.onZoomEnded() },
            DragGesture()
                .onChanged { val in viewModel.onDragChanged(translation: val.translation) }
                .onEnded { _ in viewModel.onDragEnded() }
        )
    }
    
    // 2. Gesture cho chế độ Vẽ (Kéo để tô màu)
    // Lưu ý: Vẫn giữ Zoom ở đây để người dùng có thể zoom bằng 2 ngón khi đang vẽ
    func drawGesture(size: CGSize) -> some Gesture {
        SimultaneousGesture(
            MagnificationGesture()
                .onChanged { val in viewModel.onZoomChanged(value: val) }
                .onEnded { _ in viewModel.onZoomEnded() },
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    // Logic tô màu
                    viewModel.handleDrag(at: value.location, canvasSize: size)
                }
                .onEnded { _ in
                    viewModel.endDrag()
                }
        )
    }
    
    // --- LOGIC VẼ (Tách hàm để code gọn) ---
    private func drawLevel(context: GraphicsContext, size: CGSize, containerSize: CGSize) {
        let gridW = CGFloat(viewModel.level.gridWidth)
        let gridH = CGFloat(viewModel.level.gridHeight)
        
        // Dùng containerSize để tính toán tỷ lệ chính xác so với khung màn hình
        let pixelSize = min(containerSize.width / gridW, containerSize.height / gridH)
        
        let xOffset = (containerSize.width - (pixelSize * gridW)) / 2
        let yOffset = (containerSize.height - (pixelSize * gridH)) / 2
        
        let currentNum = viewModel.currentNumber
        let currentScale = viewModel.scale
        let fontSize = pixelSize * 0.6
        let font = Font.system(size: fontSize, weight: .bold)
        
        for pixel in viewModel.level.pixels {
            let rect = CGRect(
                x: xOffset + CGFloat(pixel.x) * pixelSize,
                y: yOffset + CGFloat(pixel.y) * pixelSize,
                width: pixelSize,
                height: pixelSize
            )
            
            if pixel.isColored {
                context.fill(Path(rect), with: .color(pixel.rawColor.toSwiftUIColor))
            } else if pixel.number == currentNum {
                context.fill(Path(rect), with: .color(Color.gray.opacity(0.6)))
            } else {
                context.fill(Path(rect), with: .color(.white))
            }
            
            var shouldDrawText = false
            if currentScale > 3.0 { shouldDrawText = true }
            else if currentScale > 1.2 && pixel.number == currentNum && !pixel.isColored { shouldDrawText = true }
            
            if shouldDrawText && pixel.number > 0 {
                let textColor: Color = (pixel.number == currentNum && !pixel.isColored) ? .white : .gray.opacity(0.5)
                context.draw(Text("\(pixel.number)").font(font).foregroundColor(textColor), at: CGPoint(x: rect.midX, y: rect.midY))
            }
        }
    }
    
    var progress: Double {
        let totalPixels = viewModel.level.pixels.filter { $0.number > 0 }.count
        if totalPixels == 0 { return 0 }
        let coloredPixels = viewModel.level.pixels.filter { $0.isColored && $0.number > 0 }.count
        return Double(coloredPixels) / Double(totalPixels)
    }
}
