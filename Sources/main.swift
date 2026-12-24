import Cocoa
import Darwin

// 命令行自检：--selftest <models.json 路径>
// 只使用假 Key 写入指定路径，供构建脚本 / CI 验证配置逻辑。
if CommandLine.arguments.count >= 3 && CommandLine.arguments[1] == "--selftest" {
    let target = URL(fileURLWithPath: CommandLine.arguments[2])
    do {
        let outcome = try ConfigManager.applyConfig(apiKey: ConfigManager.selftestKey, to: target)
        let data = try Data(contentsOf: target)
        let list = (try JSONSerialization.jsonObject(with: data, options: []) as? [[String: Any]]) ?? []
        if list.count >= 3 && outcome.totalModels >= 3 {
            exit(0)
        }
        FileHandle.standardError.write(Data("selftest: 写入后的模型数量不足\n".utf8))
        exit(2)
    } catch {
        FileHandle.standardError.write(Data("selftest failed: \(error.localizedDescription)\n".utf8))
        exit(1)
    }
}

let application = NSApplication.shared
let appDelegate = AppDelegate()
application.delegate = appDelegate
_ = application.setActivationPolicy(.regular)
application.run()
