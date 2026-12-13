# Hat 工具箱 · iOS 版

电脑版 Hat 工具箱（单文件 `.hta`）的 iOS 版本。界面**全部是 Apple 原生控件**（`Form` / `Section` / `NavigationStack` / `TabView` / 标准 `Button`），没有 WebView、没有第三方依赖、没有自绘的装饰层 —— 液态玻璃由 iOS 26 SDK 自动渲染。

## 功能

| 页面 | 说明 | 用到的系统能力 |
|---|---|---|
| 二维码 | 内容、容错级别 L/M/Q/H、256–1024 px、前景/背景色，保存到相册或分享 | CoreImage `CIQRCodeGenerator` |
| 随机密码 | 4–64 位、四类字符集、排除易混淆、批量 1–20 条、熵值强度提示、逐条复制 | SwiftUI + UIPasteboard |
| 图片压缩 | 相册选图、质量 20–100%、最大边长、前后体积对比、保存/分享 | PhotosUI + UIGraphicsImageRenderer |
| 工具 | Base64 编解码、JSON 格式化、时间戳转换、UUID v4 / MD5 | CryptoKit、JSONSerialization |

**为什么没有音视频格式转换**：iOS 沙盒下无法打包 ffmpeg（体积、许可证、JIT 限制），系统也不开放通用转码接口，只有 AVFoundation 的有限封装能力。这块请在电脑版里做。

## 用 GitHub Actions 构建

仓库根目录就是本目录（`project.yml`、`HatToolbox/`、`.github/` 同级）。

1. 在 GitHub 上新建一个仓库（建议 **Private**）；
2. 把本目录内容推到仓库根目录；
3. 打开 **Actions → Build iOS IPA → Run workflow**（runner 为 `macos-26`，默认 Xcode 26.6 / iOS 26.5 SDK）；
4. 跑完后在 **Artifacts** 里下载 `HatToolbox-unsigned-ipa`，得到 `HatToolbox-unsigned.ipa`。

工程文件（`.xcodeproj`）由 [XcodeGen](https://github.com/yonaskolb/XcodeGen) 在 CI 里根据 `project.yml` 现场生成，所以不用把 `.xcodeproj` 提交上去，也不会有 pbxproj 冲突。

### 关于签名（重要）

CI 产出的是**未签名** IPA，不能直接双击装进 iPhone。两条路：

**A. 侧载（免费，个人自用）**
用 [Sideloadly](https://sideloadly.io/) 或 AltStore，把 `HatToolbox-unsigned.ipa` 用你自己的 Apple ID 重签名后安装。免费账号签的 App **7 天后过期**，需要重新签一次。

**B. 签名构建（需要 Apple Developer Program，￥688/年）**
在仓库 **Settings → Secrets and variables → Actions** 里添加：

| Secret | 内容 |
|---|---|
| `BUILD_CERTIFICATE_BASE64` | `.p12` 开发证书的 base64（`base64 -i cert.p12 \| pbcopy`） |
| `P12_PASSWORD` | 导出 p12 时设置的密码 |
| `PROVISIONING_PROFILE_BASE64` | `.mobileprovision` 的 base64 |
| `KEYCHAIN_PASSWORD` | 随便一串临时密码 |
| `TEAM_ID` | 开发者团队 ID |

然后在 `build.yml` 里加一步导入证书 + 用 `-exportArchive` 导出，就能得到可直接安装（或用 TestFlight 分发）的 IPA。需要的话我可以把这一段补上。

## 本地开发

```bash
brew install xcodegen
xcodegen generate
open HatToolbox.xcodeproj
```

要求：**Xcode 26+ / iOS 26.0+**。构建目标是 iOS 26，用 iOS 26 SDK 编译，系统会自动为导航栏、标签栏、按钮、表单套上液态玻璃效果；没有 `UIDesignRequiresCompatibility` 之类的兼容开关。

## 目录结构

```
project.yml                     # XcodeGen 工程定义
HatToolbox/
  ContentView.swift             # @main + TabView 四个页签
  Features/
    QRView.swift
    PasswordView.swift
    ImageCompressView.swift
    ToolsView.swift             # Base64 / JSON / 时间戳 / UUID+MD5
  Support/
    Helpers.swift               # 字节格式化、剪贴板、相册写入、缩放、二维码、Toast
.github/workflows/build.yml     # macOS runner 构建未签名 IPA
```
