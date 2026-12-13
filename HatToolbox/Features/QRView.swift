import SwiftUI

struct QRView: View {
    @State private var text: String = "https://www.qq.com"
    @State private var level: Int = 1
    @State private var size: Double = 512
    @State private var darkColor: Color = .black
    @State private var lightColor: Color = .white
    @State private var image: UIImage?
    @State private var toast: String?

    private let levelNames = ["L", "M", "Q", "H"]

    var body: some View {
        NavigationStack {
            Form {
                Section("内容") {
                    TextEditor(text: $text)
                        .frame(minHeight: 96)
                        .font(.system(.body, design: .monospaced))
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                }

                Section("参数") {
                    Picker("容错级别", selection: $level) {
                        ForEach(0..<levelNames.count, id: \.self) { i in
                            Text(levelNames[i]).tag(i)
                        }
                    }
                    .pickerStyle(.segmented)

                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("导出尺寸")
                            Spacer()
                            Text("\(Int(size)) px")
                                .foregroundStyle(.secondary)
                        }
                        Slider(value: $size, in: 256...1024, step: 128)
                    }

                    ColorPicker("前景色", selection: $darkColor, supportsOpacity: false)
                    ColorPicker("背景色", selection: $lightColor, supportsOpacity: false)
                }

                if let image {
                    Section("预览") {
                        HStack {
                            Spacer()
                            Image(uiImage: image)
                                .interpolation(.none)
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 240)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            Spacer()
                        }
                        .padding(.vertical, 4)
                    }

                    Section {
                        Button {
                            Album.save(image) { ok in
                                toast = ok ? "已保存到相册" : "保存失败，请检查相册权限"
                            }
                        } label: {
                            Label("保存到相册", systemImage: "square.and.arrow.down")
                        }

                        ShareLink(
                            item: Image(uiImage: image),
                            preview: SharePreview("二维码", image: Image(uiImage: image))
                        ) {
                            Label("分享", systemImage: "square.and.arrow.up")
                        }
                    }
                } else if !text.isEmpty {
                    Section {
                        Text("内容过长或为空，无法生成二维码。")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("二维码生成器")
            .onAppear { regenerate() }
            .onChange(of: text) { _ in regenerate() }
            .onChange(of: level) { _ in regenerate() }
            .onChange(of: size) { _ in regenerate() }
            .onChange(of: darkColor) { _ in regenerate() }
            .onChange(of: lightColor) { _ in regenerate() }
            .toast($toast)
        }
    }

    private func regenerate() {
        let idx = min(max(level, 0), levelNames.count - 1)
        image = QR.make(
            text: text,
            level: levelNames[idx],
            size: CGFloat(size),
            dark: darkColor,
            light: lightColor
        )
    }
}
