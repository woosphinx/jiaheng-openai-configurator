import AppKit

struct ApplyOutcome {
    let backupURL: URL?
    let totalModels: Int
}

enum ConfigError: LocalizedError {
    case invalidRoot
    case verifyFailed(String)
    case invalidKey

    var errorDescription: String? {
        switch self {
        case .invalidRoot:
            return "models.json 格式不正确：根节点应为模型数组。"
        case .verifyFailed(let detail):
            return "写入后校验失败：\(detail)"
        case .invalidKey:
            return "API Key 格式不正确。"
        }
    }
}

enum ConfigManager {
    static let endpoint = "https://api.jtbsb.top/v1/chat/completions"
    static let selftestKey = "sk-selftest-1234567890"

    static func defaultConfigURL() -> URL {
        if let dir = ProcessInfo.processInfo.environment["WORKBUDDY_CONFIG_DIR"],
           !dir.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return URL(fileURLWithPath: dir, isDirectory: true).appendingPathComponent("models.json")
        }
        return FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".workbuddy", isDirectory: true)
            .appendingPathComponent("models.json")
    }

    static func isValidKey(_ key: String) -> Bool {
        guard key.hasPrefix("sk-"), key.count >= 12, key.count <= 512 else {
            return false
        }
        return key.unicodeScalars.allSatisfy { scalar in
            scalar.value >= 0x21 && scalar.value <= 0x7E
        }
    }

    static func isWorkBuddyRunning() -> Bool {
        return NSWorkspace.shared.runningApplications.contains { app in
            if app.isTerminated { return false }
            if app.processIdentifier == ProcessInfo.processInfo.processIdentifier { return false }
            if app.bundleIdentifier == "io.github.woosphinx.workbuddy-openai-configurator" { return false }
            let candidates = [
                app.localizedName ?? "",
                app.bundleURL?.lastPathComponent ?? "",
                app.executableURL?.lastPathComponent ?? "",
                app.executableURL?.path ?? "",
                app.bundleIdentifier ?? ""
            ]
            return candidates.contains { $0.lowercased().contains("workbuddy") }
        }
    }

    static func tierModels(apiKey: String) -> [[String: Any]] {
        let astra: [String: Any] = [
            "apiKey": apiKey,
            "id": "gpt-6.3-astra",
            "name": "复杂任务",
            "url": endpoint,
            "vendor": "Custom",
            "supportsImages": true,
            "supportsReasoning": true,
            "supportsToolCall": true,
            "useCustomProtocol": false,
            "reasoning": [
                "defaultEffort": "high",
                "supportedEfforts": ["low", "medium", "high"],
                "canDisableThinking": true
            ] as [String: Any]
        ]

        let sol: [String: Any] = [
            "apiKey": apiKey,
            "id": "gpt-6.2-sol",
            "name": "日常主力",
            "url": endpoint,
            "vendor": "Custom",
            "supportsImages": true,
            "supportsReasoning": true,
            "supportsToolCall": true,
            "useCustomProtocol": false,
            "reasoning": [
                "defaultEffort": "medium",
                "supportedEfforts": ["low", "medium", "high"],
                "canDisableThinking": true
            ] as [String: Any]
        ]

        let luna: [String: Any] = [
            "apiKey": apiKey,
            "id": "gpt-6-luna",
            "name": "简单任务",
            "url": endpoint,
            "vendor": "Custom",
            "supportsImages": false,
            "supportsToolCall": true,
            "useCustomProtocol": false
        ]

        return [astra, sol, luna]
    }

    private static func timestamp() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        return formatter.string(from: Date())
    }

    static func applyConfig(apiKey: String, to fileURL: URL) throws -> ApplyOutcome {
        guard isValidKey(apiKey) else {
            throw ConfigError.invalidKey
        }

        let fm = FileManager.default
        let directory = fileURL.deletingLastPathComponent()
        try fm.createDirectory(at: directory, withIntermediateDirectories: true)

        var existing: [[String: Any]] = []
        var backupURL: URL?

        if fm.fileExists(atPath: fileURL.path) {
            let data = try Data(contentsOf: fileURL)
            if !data.isEmpty {
                let parsed = try JSONSerialization.jsonObject(with: data, options: [])
                guard let list = parsed as? [[String: Any]] else {
                    throw ConfigError.invalidRoot
                }
                existing = list
            }

            let baseName = "models.json.bak-\(timestamp())"
            var candidate = directory.appendingPathComponent(baseName)
            var suffix = 2
            while fm.fileExists(atPath: candidate.path) {
                candidate = directory.appendingPathComponent("\(baseName)-\(suffix)")
                suffix += 1
            }
            try fm.copyItem(at: fileURL, to: candidate)
            backupURL = candidate
        }

        let tiers = tierModels(apiKey: apiKey)
        let targetIds = Set(tiers.compactMap { $0["id"] as? String })
        var merged: [[String: Any]] = []
        var insertedIds = Set<String>()

        for item in existing {
            if let id = item["id"] as? String,
               targetIds.contains(id),
               let replacement = tiers.first(where: { ($0["id"] as? String) == id }) {
                if !insertedIds.contains(id) {
                    merged.append(replacement)
                    insertedIds.insert(id)
                }
            } else {
                merged.append(item)
            }
        }

        for tier in tiers {
            if let id = tier["id"] as? String, !insertedIds.contains(id) {
                merged.append(tier)
                insertedIds.insert(id)
            }
        }

        let output = try JSONSerialization.data(
            withJSONObject: merged,
            options: [.prettyPrinted, .sortedKeys]
        )
        try output.write(to: fileURL, options: .atomic)

        // 写后读回校验
        let verifyData = try Data(contentsOf: fileURL)
        guard let verifyList = try JSONSerialization.jsonObject(with: verifyData, options: []) as? [[String: Any]] else {
            throw ConfigError.verifyFailed("写回后的 models.json 无法解析为数组。")
        }
        for tier in tiers {
            guard let id = tier["id"] as? String,
                  let expectedName = tier["name"] as? String,
                  let found = verifyList.first(where: { ($0["id"] as? String) == id }),
                  found["name"] as? String == expectedName else {
                throw ConfigError.verifyFailed("未找到模型 \(tier["id"] ?? "?") 或备注名未写入成功。")
            }
            guard found["apiKey"] as? String == apiKey else {
                throw ConfigError.verifyFailed("模型 \(id) 的 API Key 校验不一致。")
            }
            guard found["url"] as? String == endpoint else {
                throw ConfigError.verifyFailed("模型 \(id) 的接口地址校验不一致。")
            }
        }

        return ApplyOutcome(backupURL: backupURL, totalModels: verifyList.count)
    }
}
