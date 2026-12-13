import SwiftUI
import PhotosUI

struct ImageCompressView: View {
    @State private var pickerItem: PhotosPickerItem?
    @State private var original: UIImage?
    @State private var originalData: Data?
    @State private var result: Data?
    @State private var quality: Double = 0.7
    @State private var maxEdge: Double = 1920
    @State private var toast: String?
    @State private var isLoading = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    PhotosPicker(selection: $pickerItem, matching: .images, photoLibrary: .shared()) {
                        Label(original == nil ? "选择图片" : "换一张图片", systemImage: "photo")
                    }
                }

                Section("参数") {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("压缩质量")
                            Spacer()
                            Text("\(Int(quality * 100))%")
                                .foregroundStyle(.secondary)
                        }
                        Slider(value: $quality, in: 0.2...1.0, step: 0.05)
                    }

                    Picker("最大边长", selection: $maxEdge) {
                        Text("不缩放").tag(Double(0))
                        Text("1280 px").tag(Double(1280))
                        Text("1920 px").tag(Double(1920))
                        Text("2560 px").tag(Double(2560))
                        Text("3840 px").tag(Double(3840))
                    }

                    Button("开始压缩") { compress() }
                        .disabled(original == nil)
                }

                if isLoading {
                    Section {
                        HStack {
                            ProgressView()
                            Text("正在读取图片…")
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                if let original, let result, let compressed = UIImage(data: result) {
                    Section("结果") {
                        HStack {
                            Spacer()
                            Image(uiImage: compressed)
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 200)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            Spacer()
                        }
                        .padding(.vertical, 4)

                        LabeledContent("原始尺寸", value: "\(Int(original.size.width)) × \(Int(original.size.height))")
                        LabeledContent("原始大小", value: Fmt.bytes(originalData?.count ?? 0))
                        LabeledContent("压缩后", value: Fmt.bytes(result.count))
                        LabeledContent("压缩后尺寸", value: "\(Int(compressed.size.width)) × \(Int(compressed.size.height))")

                        if let before = originalData?.count, before > 0 {
                            let pct = Int(((1 - Double(result.count) / Double(before)) * 100).rounded())
                            LabeledContent("体积变化", value: pct >= 0 ? "减少 \(pct)%" : "增加 \(-pct)%")
                        }
                    }

                    Section {
                        Button {
                            Album.save(compressed) { ok in
                                toast = ok ? "已保存到相册" : "保存失败，请检查相册权限"
                            }
                        } label: {
                            Label("保存到相册", systemImage: "square.and.arrow.down")
                        }

                        ShareLink(
                            item: Image(uiImage: compressed),
                            preview: SharePreview("压缩后的图片", image: Image(uiImage: compressed))
                        ) {
                            Label("分享", systemImage: "square.and.arrow.up")
                        }
                    }
                }
            }
            .navigationTitle("图片压缩")
            .onChange(of: pickerItem) { item in
                load(item)
            }
            .toast($toast)
        }
    }

    private func load(_ item: PhotosPickerItem?) {
        guard let item else { return }
        isLoading = true
        Task {
            let data = try? await item.loadTransferable(type: Data.self)
            await MainActor.run {
                isLoading = false
                guard let data, let img = UIImage(data: data) else {
                    toast = "无法读取这张图片"
                    return
                }
                originalData = data
                original = img
                result = nil
                compress()
            }
        }
    }

    private func compress() {
        guard let original else { return }
        let target = maxEdge > 0 ? original.resized(maxEdge: CGFloat(maxEdge)) : original
        result = target.jpegData(compressionQuality: quality)
    }
}
