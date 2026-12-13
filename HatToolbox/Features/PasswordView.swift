import SwiftUI
import Foundation

struct PasswordView: View {
    @State private var length: Double = 16
    @State private var useUpper = true
    @State private var useLower = true
    @State private var useDigit = true
    @State private var useSymbol = true
    @State private var avoidAmbiguous = false
    @State private var count: Int = 5
    @State private var list: [String] = []
    @State private var toast: String?

    private let upper = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    private let lower = "abcdefghijklmnopqrstuvwxyz"
    private let digit = "0123456789"
    private let symbol = "!@#$%^&*()-_=+[]{}<>?.,:;"
    private let ambiguous = "0O1lI|`'\""

    var body: some View {
        NavigationStack {
            Form {
                Section("规则") {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("密码长度")
                            Spacer()
                            Text("\(Int(length)) 位")
                                .foregroundStyle(.secondary)
                        }
                        Slider(value: $length, in: 4...64, step: 1)
                    }

                    Toggle("大写 A-Z", isOn: $useUpper)
                    Toggle("小写 a-z", isOn: $useLower)
                    Toggle("数字 0-9", isOn: $useDigit)
                    Toggle("符号 !@#$", isOn: $useSymbol)
                    Toggle("排除易混淆 (0O1lI)", isOn: $avoidAmbiguous)

                    Stepper("生成数量：\(count) 条", value: $count, in: 1...20)

                    Button("重新生成") { generate() }
                        .disabled(pool.isEmpty)
                }

                Section("结果") {
                    if list.isEmpty {
                        Text("请至少选择一种字符集")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(Array(list.enumerated()), id: \.offset) { _, pwd in
                            Button {
                                Clip.copy(pwd)
                                toast = "已复制到剪贴板"
                            } label: {
                                HStack {
                                    Text(pwd)
                                        .font(.system(.body, design: .monospaced))
                                        .foregroundStyle(.primary)
                                    Spacer()
                                    Image(systemName: "doc.on.doc")
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }

                        Button("复制全部") {
                            Clip.copy(list.joined(separator: "\n"))
                            toast = "已复制 \(list.count) 条"
                        }
                    }
                }

                Section {
                    Text("强度：\(strengthText) · 熵值约 \(entropy) bit · 字符池 \(pool.count) 个")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("随机密码")
            .onAppear { if list.isEmpty { generate() } }
            .onChange(of: length) { _ in generate() }
            .onChange(of: useUpper) { _ in generate() }
            .onChange(of: useLower) { _ in generate() }
            .onChange(of: useDigit) { _ in generate() }
            .onChange(of: useSymbol) { _ in generate() }
            .onChange(of: avoidAmbiguous) { _ in generate() }
            .onChange(of: count) { _ in generate() }
            .toast($toast)
        }
    }

    // MARK: - 生成

    private var pool: String {
        var s = ""
        if useUpper { s += upper }
        if useLower { s += lower }
        if useDigit { s += digit }
        if useSymbol { s += symbol }
        if avoidAmbiguous {
            s = String(s.filter { !ambiguous.contains($0) })
        }
        return s
    }

    private var entropy: Int {
        guard pool.count > 1 else { return 0 }
        return Int((Double(Int(length)) * log2(Double(pool.count))).rounded())
    }

    private var strengthText: String {
        switch entropy {
        case 0..<40: return "弱"
        case 40..<60: return "中等"
        case 60..<90: return "强"
        default: return "极强"
        }
    }

    private func generate() {
        let p = pool
        guard !p.isEmpty else {
            list = []
            return
        }

        var required: [String] = []
        if useUpper { required.append(upper) }
        if useLower { required.append(lower) }
        if useDigit { required.append(digit) }
        if useSymbol { required.append(symbol) }

        let n = max(1, Int(length))
        var result: [String] = []

        for _ in 0..<count {
            var chars: [Character] = []

            if n >= required.count {
                for set in required {
                    let filtered = avoidAmbiguous
                        ? String(set.filter { !ambiguous.contains($0) })
                        : set
                    let source = filtered.isEmpty ? set : filtered
                    if let c = source.randomElement() { chars.append(c) }
                }
                while chars.count < n, let c = p.randomElement() {
                    chars.append(c)
                }
                chars.shuffle()
            } else {
                while chars.count < n, let c = p.randomElement() {
                    chars.append(c)
                }
            }

            result.append(String(chars))
        }

        list = result
    }
}
