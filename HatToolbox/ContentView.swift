import SwiftUI

@main
struct HatToolboxApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    var body: some View {
        TabView {
            QRView()
                .tabItem { Label("二维码", systemImage: "qrcode") }

            PasswordView()
                .tabItem { Label("密码", systemImage: "key.fill") }

            ImageCompressView()
                .tabItem { Label("图片", systemImage: "photo.on.rectangle.angled") }

            ToolsView()
                .tabItem { Label("工具", systemImage: "wrench.and.screwdriver.fill") }
        }
    }
}
