import SwiftUI
import Foundation
import UIKit
import Photos
import CoreImage
import CoreImage.CIFilterBuiltins

// MARK: - 格式化

enum Fmt {
    static func bytes(_ n: Int) -> String {
        let units = ["B", "KB", "MB", "GB"]
        var v = Double(n)
        var i = 0
        while v >= 1024 && i < units.count - 1 {
            v /= 1024
            i += 1
        }
        let text = v < 10 ? String(format: "%.2f", v) : String(format: "%.1f", v)
        return text + " " + units[i]
    }

    static func dateTime(_ d: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return f.string(from: d)
    }
}

// MARK: - 剪贴板

enum Clip {
    static func copy(_ s: String) {
        UIPasteboard.general.string = s
    }
}

// MARK: - 相册

enum Album {
    static func save(_ image: UIImage, completion: @escaping (Bool) -> Void) {
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            guard status == .authorized || status == .limited else {
                DispatchQueue.main.async { completion(false) }
                return
            }
            PHPhotoLibrary.shared().performChanges({
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            }) { ok, _ in
                DispatchQueue.main.async { completion(ok) }
            }
        }
    }
}

// MARK: - 图片处理

extension UIImage {
    /// 等比缩放到最大边不超过 maxEdge
    func resized(maxEdge: CGFloat) -> UIImage {
        let w = size.width
        let h = size.height
        guard maxEdge > 0, max(w, h) > maxEdge, w > 0, h > 0 else { return self }
        let scale = maxEdge / max(w, h)
        let newSize = CGSize(width: floor(w * scale), height: floor(h * scale))
        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in
            draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
}

// MARK: - 二维码

enum QR {
    static func make(text: String, level: String, size: CGFloat, dark: Color, light: Color) -> UIImage? {
        guard !text.isEmpty else { return nil }

        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(text.utf8)
        filter.correctionLevel = level
        guard let output = filter.outputImage else { return nil }

        let coreWidth = output.extent.width
        guard coreWidth > 0 else { return nil }
        let scale = max(1, size / coreWidth)
        let scaled = output.transformed(by: CGAffineTransform(scaleX: scale, y: scale))

        let colored = scaled.applyingFilter("CIFalseColor", parameters: [
            "inputColor0": CIColor(color: UIColor(dark)),
            "inputColor1": CIColor(color: UIColor(light))
        ])

        let context = CIContext(options: nil)
        guard let cg = context.createCGImage(colored, from: colored.extent) else { return nil }
        let code = UIImage(cgImage: cg)

        // 补足静默区，保证扫码率
        let padding = max(8, size * 0.06)
        let total = size + padding * 2
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: total, height: total))
        return renderer.image { ctx in
            UIColor(light).setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: total, height: total))
            code.draw(in: CGRect(x: padding, y: padding, width: size, height: size))
        }
    }
}

// MARK: - 提示

struct ToastModifier: ViewModifier {
    @Binding var message: String?

    func body(content: Content) -> some View {
        content.alert("提示", isPresented: Binding(
            get: { message != nil },
            set: { if !$0 { message = nil } }
        )) {
            Button("好", role: .cancel) { message = nil }
        } message: {
            Text(message ?? "")
        }
    }
}

extension View {
    func toast(_ message: Binding<String?>) -> some View {
        modifier(ToastModifier(message: message))
    }
}
