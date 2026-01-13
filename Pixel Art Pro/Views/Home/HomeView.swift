import SwiftUI
import PhotosUI

struct HomeView: View {
    // Dữ liệu
    @State private var levels: [LevelData] = []
    
    // State Upload
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var pendingImage: UIImage? = nil
    @State private var showNameDialog = false
    @State private var newLevelName = ""
    @State private var isProcessing = false
    
    let columns = [GridItem(.flexible()), GridItem(.flexible())]
    
    var body: some View {
        NavigationView {
            ZStack {
                ScrollView {
                    VStack(spacing: 20) {
                        HStack {
                            Image(systemName: "gearshape")
                                    .font(.title)
                                    .foregroundColor(.gray)
                                
                                Spacer()
                            
                            Button {
                                ()
                            } label: {
                                Text("Thư viện")
                                    .font(.system(size: 20, weight: .bold))
                                    .frame(width: 100)
                                    .foregroundColor(.black)
                                    .padding(12)
                                    .background(Color.white)
                                    .overlay(
                                        Rectangle()
                                            .stroke(Color.black, lineWidth: 3)
                                        )
                                }
                            }
                        .padding(20)
                        // Nút thêm ảnh
                        PhotosPicker(selection: $selectedItem, matching: .images) {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title)
                                Text("Tải ảnh lên")
                                    .fontWeight(.bold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                            .shadow(radius: 3)
                        }
                        .padding(.horizontal)
                        .onChange(of: selectedItem) { _, newItem in
                            prepareImage(item: newItem)
                        }
                        
                        Divider()
                        
                        // Grid Level
                        if levels.isEmpty && !isProcessing {
                            VStack {
                                Image(systemName: "paintpalette")
                                    .font(.largeTitle)
                                    .foregroundColor(.gray)
                                Text("Chưa có level nào. Hãy tạo mới!")
                                    .foregroundColor(.gray)
                            }
                            .padding(.top, 50)
                        } else {
                            LazyVGrid(columns: columns, spacing: 16) {
                                ForEach(levels) { level in
                                    NavigationLink(destination: GameView(viewModel: GameViewModel(level: level))) {
                                        LevelCard(level: level)
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    .padding(.top)
                }
                
                // LOADING OVERLAY
                if isProcessing {
                    Color.black.opacity(0.5).ignoresSafeArea()
                    VStack(spacing: 20) {
                        ProgressView()
                            .scaleEffect(1.5)
                            .tint(.white)
                        Text("Đang tạo Pixel Art & Upload...")
                            .foregroundColor(.white)
                            .bold()
                    }
                    .padding(30)
                    .background(Material.ultraThin)
                    .cornerRadius(20)
                }
            }
            .onAppear(perform: loadLevels)
            
            // ALERT NHẬP TÊN
            .alert("Đặt tên tác phẩm", isPresented: $showNameDialog) {
                TextField("Tên tác phẩm (VD: Nấm Mario)", text: $newLevelName)
                Button("Hủy", role: .cancel) {
                    cleanupUpload()
                }
                Button("Tạo & Upload") {
                    startProcessing()
                }
                .disabled(newLevelName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
    }
    
    // --- LOGIC ---
    
    // 1. Chuẩn bị ảnh
    func prepareImage(item: PhotosPickerItem?) {
        guard let item = item else { return }
        item.loadTransferable(type: Data.self) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let data):
                    if let data = data, let img = UIImage(data: data) {
                        self.pendingImage = img
                        self.newLevelName = ""
                        self.showNameDialog = true // Mở hộp thoại nhập tên
                    }
                case .failure(let err):
                    print("Lỗi chọn ảnh: \(err.localizedDescription)")
                }
            }
        }
    }
    
    // 2. Xử lý & Upload
    func startProcessing() {
        guard let img = pendingImage else { return }
        isProcessing = true
        let name = newLevelName
        
        // Chạy ngầm
        DispatchQueue.global(qos: .userInitiated).async {
            if var newLevel = ImageProcessor.shared.processImage(image: img, targetDimension: 32) {
                newLevel.name = name
                
                // Upload Firebase
                FirebaseManager.shared.uploadLevel(level: newLevel) { success in
                    DispatchQueue.main.async {
                        if success {
                            print("Upload xong!")
                            loadLevels() // Tải lại list
                        } else {
                            print("Lỗi upload")
                        }
                        cleanupUpload()
                    }
                }
            } else {
                DispatchQueue.main.async {
                    print("Lỗi xử lý ảnh")
                    cleanupUpload()
                }
            }
        }
    }
    
    // 3. Tải list từ Cloud
    func loadLevels() {
        FirebaseManager.shared.fetchLevels { fetched in
            DispatchQueue.main.async {
                withAnimation {
                    self.levels = fetched
                }
            }
        }
    }
    
    func cleanupUpload() {
        isProcessing = false
        selectedItem = nil
        pendingImage = nil
        newLevelName = ""
    }
}
