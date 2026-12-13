import SwiftUI
import Foundation
import CryptoKit

struct ToolsView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("编码 / 格式化") {
                    NavigationLink("Base64 编解码") { Base64View() }
                    NavigationLink("JSON 格式化") { JSONView() }
                }

                Section("开发常用") {
                    NavigationLink("时间戳转换") { TimestampView() }
                    NavigationLink("UUID / MD5") { HashView() }
                }

                Section("关于格式转换") {
                    Text("iOS 版不含音视频格式转换：沙盒下无法打包 ffmpeg，系统也不开放通用转码接口。需要转码请在电脑版 Hat 工具箱里处理（同一套工具，单文件 .hta）。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("工具")
        }
    }
}

// MARK: - Base64

struct Base64View: View {
    @State private var raw = ""
    @State private var encoded = ""
    @State private var toast: String?

    var body: some View {
        Form {
            Section("原文") {
                TextEditor(text: $raw)
                    .frame(minHeight: 110)
                    .font(.system(.footnote, design: .monospaced))
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
            }

            Section("Base64") {
                TextEditor(text: $encoded)
                    .frame(minHeight: 110)
                    .font(.system(.footnote, design: .monospaced))
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
            }

            Section {
                Button("原文 → Base64") {
                    encoded = Data(raw.utf8).base64EncodedString()
                }

                Button("Base64 → 原文") {
                    let clean = String(encoded.filter { !$0.isWhitespace })
                    if let data = Data(base64Encoded: clean),
                       let text = String(data: data, encoding: .utf8) {
                        raw = text
                    } else {
                        toast = "不是合法的 Base64 内容"
                    }
                }

                Button("复制 Base64") {
                    Clip.copy(encoded)
                    toast = "已复制"
                }
            }
        }
        .navigationTitle("Base64")
        .toast($toast)
    }
}

// MARK: - JSON

struct JSONView: View {
    @State private var input = ""
    @State private var output = ""
    @State private var toast: String?

    var body: some View {
        Form {
            Section("输入") {
                TextEditor(text: $input)
                    .frame(minHeight: 150)
                    .font(.system(.footnote, design: .monospaced))
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
            }

            Section("结果") {
                TextEditor(text: $output)
                    .frame(minHeight: 150)
                    .font(.system(.footnote, design: .monospaced))
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
            }

            Section {
                Button("格式化") { format(pretty: true) }
                Button("压缩成一行") { format(pretty: false) }
                Button("复制结果") {
                    Clip.copy(output)
                    toast = "已复制"
                }
            }
        }
        .navigationTitle("JSON")
        .toast($toast)
    }

    private func format(pretty: Bool) {
        guard let data = input.data(using: .utf8), !input.isEmpty else {
            toast = "请输入 JSON 内容"
            return
        }
        do {
            let obj = try JSONSerialization.jsonObject(with: data)
            let opts: JSONSerialization.WritingOptions = pretty
                ? [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
                : []
            let out = try JSONSerialization.data(withJSONObject: obj, options: opts)
            output = String(data: out, encoding: .utf8) ?? ""
        } catch {
            output = ""
            toast = "解析失败：\(error.localizedDescription)"
        }
    }
}

// MARK: - 时间戳

struct TimestampView: View {
    @State private var now = Date()
    @State private var tsInput = ""
    @State private var dateInput = Fmt.dateTime(Date())
    @State private var tsResult = ""
    @State private var dateResult = ""
    @State private var toast: String?

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        Form {
            Section("当前时间") {
                LabeledContent("秒级时间戳", value: "\(Int(now.timeIntervalSince1970))")
                LabeledContent("毫秒时间戳", value: "\(Int(now.timeIntervalSince1970 * 1000))")
                LabeledContent("本地时间", value: Fmt.dateTime(now))
                Button("复制秒级时间戳") {
                    Clip.copy("\(Int(now.timeIntervalSince1970))")
                    toast = "已复制"
                }
            }

            Section("时间戳 → 时间") {
                TextField("例如 1765500000", text: $tsInput)
                    .keyboardType(.numberPad)
                Button("转换") { tsToDate() }
                if !tsResult.isEmpty {
                    Text(tsResult).font(.footnote)
                }
            }

            Section("时间 → 时间戳") {
                TextField("yyyy-MM-dd HH:mm:ss", text: $dateInput)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                Button("转换") { dateToTs() }
                if !dateResult.isEmpty {
                    Text(dateResult).font(.footnote)
                }
            }
        }
        .navigationTitle("时间戳")
        .onReceive(timer) { value in
            now = value
        }
        .toast($toast)
    }

    private func tsToDate() {
        let digits = tsInput.filter { $0.isNumber }
        guard let value = Double(digits), !digits.isEmpty else {
            tsResult = "请输入数字时间戳"
            return
        }
        let seconds = digits.count >= 13 ? value / 1000 : value
        let date = Date(timeIntervalSince1970: seconds)
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "en_US_POSIX")
        fmt.timeZone = TimeZone(identifier: "UTC")
        fmt.dateFormat = "yyyy-MM-dd HH:mm:ss"
        tsResult = "本地：\(Fmt.dateTime(date))\nUTC：\(fmt.string(from: date))"
    }

    private func dateToTs() {
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "zh_CN")
        fmt.dateFormat = "yyyy-MM-dd HH:mm:ss"
        guard let date = fmt.date(from: dateInput) else {
            dateResult = "格式不对，请用 2026-12-12 10:46:56"
            return
        }
        dateResult = "秒：\(Int(date.timeIntervalSince1970))\n毫秒：\(Int(date.timeIntervalSince1970 * 1000))"
    }
}

// MARK: - UUID / MD5

struct HashView: View {
    @State private var uuids: [String] = []
    @State private var count = 5
    @State private var md5Input = ""
    @State private var md5Result = ""
    @State private var toast: String?

    var body: some View {
        Form {
            Section("UUID v4") {
                Stepper("生成数量：\(count)", value: $count, in: 1...20)
                Button("生成") { uuids = (0..<count).map { _ in UUID().uuidString.lowercased() } }
                ForEach(uuids, id: \.self) { id in
                    Button {
                        Clip.copy(id)
                        toast = "已复制"
                    } label: {
                        HStack {
                            Text(id)
                                .font(.system(.footnote, design: .monospaced))
                                .foregroundStyle(.primary)
                            Spacer()
                            Image(systemName: "doc.on.doc")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                if !uuids.isEmpty {
                    Button("复制全部") {
                        Clip.copy(uuids.joined(separator: "\n"))
                        toast = "已复制"
                    }
                }
            }

            Section("MD5") {
                TextField("输入要计算的文本", text: $md5Input, axis: .vertical)
                    .lineLimit(1...4)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                Button("计算 MD5") {
                    let digest = Insecure.MD5.hash(data: Data(md5Input.utf8))
                    md5Result = digest.map { String(format: "%02x", $0) }.joined()
                }
                if !md5Result.isEmpty {
                    Button {
                        Clip.copy(md5Result)
                        toast = "已复制"
                    } label: {
                        HStack {
                            Text(md5Result)
                                .font(.system(.footnote, design: .monospaced))
                                .foregroundStyle(.primary)
                            Spacer()
                            Image(systemName: "doc.on.doc")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                Text("MD5 只适合做文件指纹、缓存键，不要用于密码存储。")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("UUID / MD5")
        .onAppear { if uuids.isEmpty { uuids = (0..<count).map { _ in UUID().uuidString.lowercased() } } }
        .toast($toast)
    }
}
