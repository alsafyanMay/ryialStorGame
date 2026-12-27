import SwiftUI
import PhotosUI
import Combine
import Vision

// MARK: - الشخصيات (أسماء الصور في Assets)
enum AvatarCharacter: String, CaseIterable, Identifiable {
    case boy = "boy_half"
    case girl = "girl_half"

    var id: String { rawValue }
    var title: String { self == .boy ? "ولد" : "بنت" }
}

// MARK: - حفظ صورة اليوزر داخل الجهاز
final class AvatarStore: ObservableObject {
    static let shared = AvatarStore()   // نسخة وحدة لكل التطبيق

    @Published private(set) var photo: UIImage?

    private let url = URL.documentsDirectory.appending(path: "avatar.jpg")

    init() {
        photo = UIImage(contentsOfFile: url.path)
    }

    @Published var showFaceError = false

    /// يقص مربع حول الوجه، ويرجع nil إذا ما فيه وجه واحد بالضبط
    private func cropFace(_ image: UIImage) -> UIImage? {
        // إعادة رسم الصورة عشان يتعدل اتجاهها
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let upright = UIGraphicsImageRenderer(size: image.size, format: format).image { _ in
            image.draw(at: .zero)
        }
        guard let cg = upright.cgImage else { return nil }

        let request = VNDetectFaceRectanglesRequest()
        try? VNImageRequestHandler(cgImage: cg).perform([request])
        guard let faces = request.results, faces.count == 1 else { return nil }

        // إحداثيات Vision من 0 إلى 1 وتبدأ من تحت
        let w = CGFloat(cg.width), h = CGFloat(cg.height)
        let box = faces[0].boundingBox
        let side = min(max(box.width * w, box.height * h) * 1.5, w, h)
        let x = min(max(box.midX * w - side / 2, 0), w - side)
        let y = min(max((1 - box.midY) * h - side / 2, 0), h - side)

        return cg.cropping(to: CGRect(x: x, y: y, width: side, height: side))
            .map { UIImage(cgImage: $0) }
    }

    func save(_ original: UIImage) {
        guard let image = cropFace(original) else {
            showFaceError = true
            return
        }
        // تصغير الصورة (أقصى ضلع 800) عشان ما تاخذ ذاكرة
        let scale = min(1, 800 / max(image.size.width, image.size.height))
        let size = CGSize(width: image.size.width * scale,
                          height: image.size.height * scale)
        let small = image.preparingThumbnail(of: size) ?? image
        photo = small
        try? small.jpegData(compressionQuality: 0.85)?.write(to: url, options: .atomic)
    }

    func remove() {
        photo = nil
        try? FileManager.default.removeItem(at: url)
    }
}

// MARK: - الشخصية مع الوجه (استخدمها في أي مكان باللعبة)
struct AvatarView: View {
    let character: AvatarCharacter
    let photo: UIImage?

    var body: some View {
        Image(character.rawValue)
            .resizable()
            .aspectRatio(1000 / 1280, contentMode: .fit)
            .background {
                GeometryReader { geo in
                    let d = geo.size.width * 0.448   // قطر الفتحة
                    face
                        .frame(width: d, height: d)
                        .clipShape(Circle())
                        .position(x: geo.size.width * 0.5,
                                  y: geo.size.height * 0.3625)
                }
            }
    }

    @ViewBuilder
    private var face: some View {
        if let photo {
            Image(uiImage: photo).resizable().scaledToFill()
        } else {
            // الوجه الافتراضي
            ZStack {
                Color(red: 0.95, green: 0.74, blue: 0.58)
                Text("◕ ‿ ◕")
                    .font(.system(size: 100))
                    .minimumScaleFactor(0.1)
                    .lineLimit(1)
                    .foregroundStyle(.black)
                    .padding(8)
            }
        }
    }
}

// MARK: - ملف اللاعب (الاسم + الجنس + الصورة)
struct PlayerProfileView: View {
    @Binding var name: String
    @Binding var gender: String
    let genders: [String]

    @ObservedObject private var store = AvatarStore.shared
    @Environment(\.dismiss) private var dismiss
    private var character: AvatarCharacter { gender == "بنت" ? .girl : .boy }
    @State private var pickedItem: PhotosPickerItem?
    @State private var showCamera = false

    var body: some View {
        VStack(spacing: 20) {
            AvatarView(character: character, photo: store.photo)
                .frame(maxWidth: 260)

            TextField("الاسم", text: $name)
                .textFieldStyle(.roundedBorder)
                .frame(maxWidth: 350)

            Picker("الجنس", selection: $gender) {
                ForEach(genders, id: \.self) { Text($0) }
            }
            .pickerStyle(.segmented)
            .frame(maxWidth: 350)

            if UIImagePickerController.isSourceTypeAvailable(.camera) {
                Button("صوّر صورة", systemImage: "camera.fill") { showCamera = true }
                    .buttonStyle(.borderedProminent)
            }

            PhotosPicker(selection: $pickedItem, matching: .images) {
                Label("اختر من صورك", systemImage: "photo.on.rectangle")
            }
            .buttonStyle(.bordered)

            if store.photo != nil {
                Button("رجّع الوجه الافتراضي", role: .destructive) { store.remove() }
            }

            Button("تم") { dismiss() }
                .buttonStyle(.borderedProminent)
        }
        .controlSize(.large)
        .padding()
        .environment(\.layoutDirection, .rightToLeft)
        .onChange(of: pickedItem) { _, item in
            guard let item else { return }
            Task { @MainActor in
                if let data = try? await item.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    store.save(image)
                }
                pickedItem = nil
            }
        }
        .alert("ما لقينا وجه واضح", isPresented: $store.showFaceError) {
            Button("طيب", role: .cancel) {}
        } message: {
            Text("اختر صورة فيها وجه واحد بس وواضح.")
        }
        .fullScreenCover(isPresented: $showCamera) {
            CameraPicker { store.save($0) }
                .ignoresSafeArea()
        }
    }
}

// MARK: - الكاميرا
struct CameraPicker: UIViewControllerRepresentable {
    let onImage: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        if UIImagePickerController.isCameraDeviceAvailable(.front) {
            picker.cameraDevice = .front
        }
        picker.allowsEditing = true   // قص مربع حول الوجه
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraPicker
        init(_ parent: CameraPicker) { self.parent = parent }

        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = (info[.editedImage] ?? info[.originalImage]) as? UIImage {
                parent.onImage(image)
            }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

#Preview {
    PlayerProfileView(name: .constant("سارة"),
                      gender: .constant("بنت"),
                      genders: ["ولد", "بنت"])
}
