import SwiftUI

@main
struct HatToolboxApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

enum HatTab: Hashable {
    case qr, password, image, tools
}

struct ContentView: View {
    @State private var selection: HatTab = .qr

    var body: some View {
        TabView(selection: $selection) {
            Tab("二维码", systemImage: "qrcode", value: HatTab.qr) {
                QRView()
            }
            Tab("密码", systemImage: "key.fill", value: HatTab.password) {
                PasswordView()
            }
            Tab("图片", systemImage: "photo.on.rectangle.angled", value: HatTab.image) {
                ImageCompressView()
            }
            Tab("工具", systemImage: "wrench.and.screwdriver.fill", value: HatTab.tools) {
                ToolsView()
            }
        }
    }
}
