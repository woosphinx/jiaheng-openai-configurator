import AppKit

enum Palette {
    static let navy = NSColor(srgbRed: 15.0 / 255.0, green: 23.0 / 255.0, blue: 42.0 / 255.0, alpha: 1)
    static let accent = NSColor(srgbRed: 37.0 / 255.0, green: 99.0 / 255.0, blue: 235.0 / 255.0, alpha: 1)
    static let accentDark = NSColor(srgbRed: 29.0 / 255.0, green: 78.0 / 255.0, blue: 216.0 / 255.0, alpha: 1)
    static let muted = NSColor(srgbRed: 100.0 / 255.0, green: 116.0 / 255.0, blue: 139.0 / 255.0, alpha: 1)
    static let bodyText = NSColor(srgbRed: 51.0 / 255.0, green: 65.0 / 255.0, blue: 85.0 / 255.0, alpha: 1)
    static let lightBG = NSColor(srgbRed: 248.0 / 255.0, green: 250.0 / 255.0, blue: 252.0 / 255.0, alpha: 1)
    static let lineColor = NSColor(srgbRed: 226.0 / 255.0, green: 232.0 / 255.0, blue: 240.0 / 255.0, alpha: 1)
    static let green = NSColor(srgbRed: 22.0 / 255.0, green: 163.0 / 255.0, blue: 74.0 / 255.0, alpha: 1)
    static let warnBG = NSColor(srgbRed: 254.0 / 255.0, green: 242.0 / 255.0, blue: 242.0 / 255.0, alpha: 1)
    static let warnTitle = NSColor(srgbRed: 185.0 / 255.0, green: 28.0 / 255.0, blue: 28.0 / 255.0, alpha: 1)
    static let warnText = NSColor(srgbRed: 153.0 / 255.0, green: 27.0 / 255.0, blue: 27.0 / 255.0, alpha: 1)
    static let headerBadgeBG = NSColor(srgbRed: 30.0 / 255.0, green: 58.0 / 255.0, blue: 95.0 / 255.0, alpha: 1)
    static let headerBadgeText = NSColor(srgbRed: 191.0 / 255.0, green: 219.0 / 255.0, blue: 254.0 / 255.0, alpha: 1)
    static let headerSubtitle = NSColor(srgbRed: 203.0 / 255.0, green: 213.0 / 255.0, blue: 225.0 / 255.0, alpha: 1)
    static let disabledFill = NSColor(srgbRed: 203.0 / 255.0, green: 213.0 / 255.0, blue: 225.0 / 255.0, alpha: 1)
    static let disabledText = NSColor(srgbRed: 100.0 / 255.0, green: 116.0 / 255.0, blue: 139.0 / 255.0, alpha: 1)
}

class FlippedView: NSView {
    override var isFlipped: Bool { true }
}

final class ColorBoxView: FlippedView {
    private let fillColor: NSColor

    init(frame: NSRect, color: NSColor) {
        self.fillColor = color
        super.init(frame: frame)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func draw(_ dirtyRect: NSRect) {
        fillColor.setFill()
        dirtyRect.fill()
    }
}

enum ActionButtonStyle {
    case primary
    case secondary
}

final class ActionButton: NSButton {
    private let buttonStyle: ActionButtonStyle

    init(title: String, style: ActionButtonStyle, target: AnyObject?, action: Selector) {
        self.buttonStyle = style
        super.init(frame: .zero)
        self.title = title
        self.target = target
        self.action = action
        self.isBordered = false
        self.setButtonType(.momentaryChange)
        self.focusRingType = .none
        self.font = NSFont.systemFont(ofSize: 13, weight: style == .primary ? .semibold : .regular)
        self.needsDisplay = true
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setEnabledState(_ enabled: Bool) {
        isEnabled = enabled
        needsDisplay = true
    }

    override func draw(_ dirtyRect: NSRect) {
        let rect = bounds
        let path = NSBezierPath(roundedRect: rect, xRadius: 5, yRadius: 5)

        let textColor: NSColor
        if buttonStyle == .primary {
            (isEnabled ? Palette.accent : Palette.disabledFill).setFill()
            path.fill()
            textColor = isEnabled ? NSColor.white : Palette.disabledText
        } else {
            NSColor.white.setFill()
            path.fill()
            Palette.lineColor.setStroke()
            path.lineWidth = 1
            path.stroke()
            textColor = isEnabled ? Palette.navy : Palette.disabledText
        }

        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .center
        let attrs: [NSAttributedString.Key: Any] = [
            .font: font ?? NSFont.systemFont(ofSize: 13),
            .foregroundColor: textColor,
            .paragraphStyle: paragraph
        ]
        let attributed = NSAttributedString(string: title, attributes: attrs)
        let textHeight = attributed.size().height
        attributed.draw(in: NSRect(x: 0, y: (rect.height - textHeight) / 2.0, width: rect.width, height: textHeight))
    }
}

func makeLabel(
    _ text: String,
    font: NSFont,
    color: NSColor,
    frame: NSRect,
    alignment: NSTextAlignment = .left,
    singleLine: Bool = false,
    lineSpacing: CGFloat = 2.0
) -> NSTextField {
    let field = NSTextField(frame: frame)
    field.isEditable = false
    field.isSelectable = false
    field.isBordered = false
    field.drawsBackground = false
    field.focusRingType = .none

    let paragraph = NSMutableParagraphStyle()
    paragraph.alignment = alignment
    paragraph.lineBreakMode = singleLine ? .byTruncatingTail : .byWordWrapping
    paragraph.lineSpacing = lineSpacing

    let attrs: [NSAttributedString.Key: Any] = [
        .font: font,
        .foregroundColor: color,
        .paragraphStyle: paragraph
    ]
    field.attributedStringValue = NSAttributedString(string: text, attributes: attrs)
    field.maximumNumberOfLines = singleLine ? 1 : 0
    field.cell?.wraps = !singleLine
    field.cell?.isScrollable = false
    field.cell?.usesSingleLineMode = singleLine
    return field
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let appTitle = "WorkBuddy Open AI 配置器"
    private let windowWidth: CGFloat = 940
    private let windowHeight: CGFloat = 780
    private let headerHeight: CGFloat = 92

    private enum Page {
        case welcome
        case key
        case result
    }

    private var window: NSWindow!
    private var rootView: FlippedView!
    private var welcomeView: FlippedView!
    private var keyView: FlippedView!
    private var resultView: FlippedView!

    private var confirmed = false
    private var backupExisted = false
    private var currentPage: Page = .welcome

    private var confirmCheckbox: NSButton!
    private var nextButton: ActionButton!

    private var keyField: NSTextField!
    private var showKeyCheckbox: NSButton!
    private var startButton: ActionButton!
    private var backButton: ActionButton!
    private var statusLabel: NSTextField!

    private var resultHintLabel: NSTextField!

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupMenu()
        setupWindow()
        showPage(.welcome)
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }

    // MARK: - Menu

    private func setupMenu() {
        let mainMenu = NSMenu()

        let appItem = NSMenuItem()
        mainMenu.addItem(appItem)
        let appMenu = NSMenu()
        appMenu.addItem(NSMenuItem(
            title: "退出 \(appTitle)",
            action: Selector(("terminate:")),
            keyEquivalent: "q"
        ))
        appItem.submenu = appMenu

        let editItem = NSMenuItem()
        mainMenu.addItem(editItem)
        let editMenu = NSMenu(title: "编辑")
        editMenu.addItem(NSMenuItem(title: "撤销", action: Selector(("undo:")), keyEquivalent: "z"))
        editMenu.addItem(NSMenuItem.separator())
        editMenu.addItem(NSMenuItem(title: "剪切", action: Selector(("cut:")), keyEquivalent: "x"))
        editMenu.addItem(NSMenuItem(title: "复制", action: Selector(("copy:")), keyEquivalent: "c"))
        editMenu.addItem(NSMenuItem(title: "粘贴", action: Selector(("paste:")), keyEquivalent: "v"))
        editMenu.addItem(NSMenuItem(title: "全选", action: Selector(("selectAll:")), keyEquivalent: "a"))
        editItem.submenu = editMenu

        NSApp.mainMenu = mainMenu
    }

    // MARK: - Window & Pages

    private func setupWindow() {
        window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: windowWidth, height: windowHeight),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = appTitle
        window.center()
        window.isReleasedWhenClosed = false
        window.backgroundColor = .white

        rootView = FlippedView(frame: NSRect(x: 0, y: 0, width: windowWidth, height: windowHeight))
        window.contentView = rootView

        buildHeader()
        buildWelcomePage()
        buildKeyPage()
        buildResultPage()
    }

    private func buildHeader() {
        let header = ColorBoxView(frame: NSRect(x: 0, y: 0, width: windowWidth, height: headerHeight), color: Palette.navy)
        rootView.addSubview(header)

        let title = makeLabel(
            appTitle,
            font: NSFont.systemFont(ofSize: 22, weight: .bold),
            color: .white,
            frame: NSRect(x: 32, y: 14, width: 700, height: 32),
            singleLine: true
        )
        header.addSubview(title)

        let subtitle = makeLabel(
            "WorkBuddy 专用 · 自定义模型一键配置",
            font: NSFont.systemFont(ofSize: 11, weight: .regular),
            color: Palette.headerSubtitle,
            frame: NSRect(x: 35, y: 50, width: 700, height: 20),
            singleLine: true
        )
        header.addSubview(subtitle)

        let badge = ColorBoxView(frame: NSRect(x: 722, y: 30, width: 184, height: 30), color: Palette.headerBadgeBG)
        header.addSubview(badge)
        let badgeLabel = makeLabel(
            "仅配合 WorkBuddy 使用",
            font: NSFont.systemFont(ofSize: 10, weight: .semibold),
            color: Palette.headerBadgeText,
            frame: NSRect(x: 0, y: 6, width: 184, height: 18),
            alignment: .center,
            singleLine: true
        )
        badge.addSubview(badgeLabel)
    }

    private func pageFrame() -> NSRect {
        return NSRect(x: 0, y: headerHeight, width: windowWidth, height: windowHeight - headerHeight)
    }

    private func buildWelcomePage() {
        welcomeView = FlippedView(frame: pageFrame())
        welcomeView.isHidden = true
        rootView.addSubview(welcomeView)

        let heading = makeLabel(
            "使用前请确认",
            font: NSFont.systemFont(ofSize: 20, weight: .bold),
            color: Palette.navy,
            frame: NSRect(x: 48, y: 25, width: 700, height: 32),
            singleLine: true
        )
        welcomeView.addSubview(heading)

        let subtitle = makeLabel(
            "本工具只能配合 WorkBuddy 使用，配置前请完成以下准备：",
            font: NSFont.systemFont(ofSize: 12, weight: .regular),
            color: Palette.muted,
            frame: NSRect(x: 50, y: 72, width: 860, height: 20),
            singleLine: true
        )
        welcomeView.addSubview(subtitle)

        let rows: [(String, String)] = [
            ("1", "请自行下载并安装 WorkBuddy，打开并登录你的账号，保持运行状态。"),
            ("2", "本工具仅写入 WorkBuddy 的自定义模型配置，自动生成 3 个模型档位。"),
            ("3", "API Key 只保存在本机 WorkBuddy 配置文件中；本工具不上传、不联网留存。"),
            ("4", "配置期间请不要关闭 WorkBuddy；保存后通常会自动同步，无需重启。")
        ]

        for (index, row) in rows.enumerated() {
            let y = 122.0 + CGFloat(index) * 50.0
            let rowBG = ColorBoxView(frame: NSRect(x: 48, y: y, width: 844, height: 42), color: Palette.lightBG)
            welcomeView.addSubview(rowBG)

            let bar = ColorBoxView(frame: NSRect(x: 0, y: 0, width: 4, height: 42), color: Palette.accent)
            rowBG.addSubview(bar)

            let number = makeLabel(
                row.0,
                font: NSFont.systemFont(ofSize: 12, weight: .bold),
                color: Palette.accent,
                frame: NSRect(x: 10, y: 11, width: 28, height: 20),
                alignment: .center,
                singleLine: true
            )
            rowBG.addSubview(number)

            let text = makeLabel(
                row.1,
                font: NSFont.systemFont(ofSize: 12, weight: .regular),
                color: Palette.bodyText,
                frame: NSRect(x: 48, y: 11, width: 780, height: 20),
                singleLine: true
            )
            rowBG.addSubview(text)
        }

        confirmCheckbox = NSButton(
            checkboxWithTitle: "我已确认：已安装并登录 WorkBuddy，并了解以上说明",
            target: self,
            action: #selector(toggleConfirm(_:))
        )
        confirmCheckbox.frame = NSRect(x: 48, y: 344, width: 680, height: 28)
        confirmCheckbox.font = NSFont.systemFont(ofSize: 12)
        confirmCheckbox.state = .off
        welcomeView.addSubview(confirmCheckbox)

        nextButton = ActionButton(title: "我已知悉，下一步", style: .primary, target: self, action: #selector(nextFromWelcome))
        nextButton.frame = NSRect(x: 48, y: 408, width: 260, height: 46)
        nextButton.setEnabledState(false)
        welcomeView.addSubview(nextButton)

        let hint = makeLabel(
            "提示：点击下一步时会自动检测 WorkBuddy 是否正在运行。",
            font: NSFont.systemFont(ofSize: 11, weight: .regular),
            color: Palette.muted,
            frame: NSRect(x: 50, y: 468, width: 840, height: 20),
            singleLine: true
        )
        welcomeView.addSubview(hint)
    }

    private func buildKeyPage() {
        keyView = FlippedView(frame: pageFrame())
        keyView.isHidden = true
        rootView.addSubview(keyView)

        let heading = makeLabel(
            "输入 API Key",
            font: NSFont.systemFont(ofSize: 20, weight: .bold),
            color: Palette.navy,
            frame: NSRect(x: 48, y: 25, width: 700, height: 32),
            singleLine: true
        )
        keyView.addSubview(heading)

        let subtitle = makeLabel(
            "请输入管理员分配的 sub2api API Key（以 sk- 开头），三个模型共用这一把 Key。",
            font: NSFont.systemFont(ofSize: 12, weight: .regular),
            color: Palette.muted,
            frame: NSRect(x: 50, y: 72, width: 840, height: 20),
            singleLine: true
        )
        keyView.addSubview(subtitle)

        let keyLabel = makeLabel(
            "API Key",
            font: NSFont.systemFont(ofSize: 12, weight: .semibold),
            color: Palette.navy,
            frame: NSRect(x: 50, y: 120, width: 200, height: 20),
            singleLine: true
        )
        keyView.addSubview(keyLabel)

        showKeyCheckbox = NSButton(
            checkboxWithTitle: "显示 API Key",
            target: self,
            action: #selector(toggleShowKey(_:))
        )
        showKeyCheckbox.frame = NSRect(x: 676, y: 146, width: 210, height: 28)
        showKeyCheckbox.font = NSFont.systemFont(ofSize: 12)
        showKeyCheckbox.state = .off
        keyView.addSubview(showKeyCheckbox)

        let endpointLabel = makeLabel(
            "接口地址：\(ConfigManager.endpoint)",
            font: NSFont.systemFont(ofSize: 11, weight: .regular),
            color: Palette.muted,
            frame: NSRect(x: 50, y: 199, width: 840, height: 20),
            singleLine: true
        )
        keyView.addSubview(endpointLabel)

        let previewBox = ColorBoxView(frame: NSRect(x: 48, y: 244, width: 844, height: 206), color: Palette.lightBG)
        keyView.addSubview(previewBox)

        let previewTitle = makeLabel(
            "配置完成后将自动写入以下 3 个档位",
            font: NSFont.systemFont(ofSize: 12, weight: .semibold),
            color: Palette.navy,
            frame: NSRect(x: 20, y: 10, width: 700, height: 24),
            singleLine: true
        )
        previewBox.addSubview(previewTitle)

        let tierRows: [(String, String, String)] = [
            ("复杂任务", "gpt-6.3-astra", "默认思考：高"),
            ("日常主力", "gpt-6.2-sol", "默认思考：中"),
            ("简单任务", "gpt-6-luna", "快速模式 · 无思考")
        ]
        for (index, tier) in tierRows.enumerated() {
            let y = 52.0 + CGFloat(index) * 48.0
            let name = makeLabel(
                tier.0,
                font: NSFont.systemFont(ofSize: 13, weight: .bold),
                color: Palette.navy,
                frame: NSRect(x: 20, y: y + 6, width: 150, height: 22),
                singleLine: true
            )
            previewBox.addSubview(name)

            let modelId = makeLabel(
                tier.1,
                font: NSFont.monospacedSystemFont(ofSize: 12, weight: .regular),
                color: Palette.accent,
                frame: NSRect(x: 180, y: y + 6, width: 240, height: 22),
                singleLine: true
            )
            previewBox.addSubview(modelId)

            let note = makeLabel(
                tier.2,
                font: NSFont.systemFont(ofSize: 12, weight: .regular),
                color: Palette.muted,
                frame: NSRect(x: 420, y: y + 6, width: 400, height: 22),
                singleLine: true
            )
            previewBox.addSubview(note)
        }

        startButton = ActionButton(title: "开始自动配置", style: .primary, target: self, action: #selector(startConfigure))
        startButton.frame = NSRect(x: 48, y: 484, width: 240, height: 46)
        keyView.addSubview(startButton)

        backButton = ActionButton(title: "返回上一步", style: .secondary, target: self, action: #selector(backToWelcome))
        backButton.frame = NSRect(x: 304, y: 484, width: 130, height: 46)
        keyView.addSubview(backButton)

        statusLabel = makeLabel(
            "配置通常 1 秒内完成，请保持 WorkBuddy 运行。",
            font: NSFont.systemFont(ofSize: 11, weight: .regular),
            color: Palette.muted,
            frame: NSRect(x: 50, y: 544, width: 840, height: 20),
            singleLine: true
        )
        keyView.addSubview(statusLabel)

        rebuildKeyField(showPlaintext: false, initialValue: "")
    }

    private func rebuildKeyField(showPlaintext: Bool, initialValue: String? = nil) {
        let preserved = initialValue ?? keyField?.stringValue ?? ""
        keyField?.removeFromSuperview()

        let frame = NSRect(x: 48, y: 152, width: 620, height: 36)
        let field: NSTextField
        if showPlaintext {
            field = NSTextField(frame: frame)
        } else {
            field = NSSecureTextField(frame: frame)
        }
        field.font = NSFont.monospacedSystemFont(ofSize: 13, weight: .regular)
        field.placeholderString = "请输入以 sk- 开头的 API Key"
        field.bezelStyle = .roundedBezel
        field.isBordered = true
        field.drawsBackground = true
        field.backgroundColor = .white
        field.textColor = Palette.navy
        field.focusRingType = .default
        field.cell?.usesSingleLineMode = true
        field.cell?.isScrollable = true
        field.stringValue = preserved

        if keyView != nil {
            keyView.addSubview(field)
        }
        keyField = field

        if currentPage == .key {
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.window.makeFirstResponder(self.keyField)
            }
        }
    }

    private func buildCard(
        superview: NSView,
        top: CGFloat,
        height: CGFloat,
        name: String,
        meta: String,
        summary: String,
        body: String
    ) {
        let card = ColorBoxView(frame: NSRect(x: 48, y: top, width: 844, height: height), color: Palette.lightBG)
        superview.addSubview(card)

        let bar = ColorBoxView(frame: NSRect(x: 0, y: 0, width: 5, height: height), color: Palette.accent)
        card.addSubview(bar)

        let nameLabel = makeLabel(
            name,
            font: NSFont.systemFont(ofSize: 16, weight: .bold),
            color: Palette.navy,
            frame: NSRect(x: 18, y: 4, width: 140, height: 26),
            singleLine: true
        )
        card.addSubview(nameLabel)

        let metaLabel = makeLabel(
            meta,
            font: NSFont.systemFont(ofSize: 11, weight: .semibold),
            color: Palette.accent,
            frame: NSRect(x: 160, y: 10, width: 660, height: 20),
            singleLine: true
        )
        card.addSubview(metaLabel)

        let summaryLabel = makeLabel(
            summary,
            font: NSFont.systemFont(ofSize: 12, weight: .semibold),
            color: Palette.accentDark,
            frame: NSRect(x: 18, y: 34, width: 808, height: 22),
            singleLine: true
        )
        card.addSubview(summaryLabel)

        let bodyLabel = makeLabel(
            body,
            font: NSFont.systemFont(ofSize: 11, weight: .regular),
            color: Palette.bodyText,
            frame: NSRect(x: 18, y: 60, width: 808, height: height - 63),
            lineSpacing: 2.0
        )
        card.addSubview(bodyLabel)
    }

    private func buildResultPage() {
        resultView = FlippedView(frame: pageFrame())
        resultView.isHidden = true
        rootView.addSubview(resultView)

        let heading = makeLabel(
            "✓ 配置完成",
            font: NSFont.systemFont(ofSize: 24, weight: .bold),
            color: Palette.green,
            frame: NSRect(x: 48, y: 2, width: 700, height: 38),
            singleLine: true
        )
        resultView.addSubview(heading)

        let subtitle = makeLabel(
            "已为 WorkBuddy 写入 3 个自定义模型，并自动保存了原配置备份。",
            font: NSFont.systemFont(ofSize: 11, weight: .regular),
            color: Palette.muted,
            frame: NSRect(x: 50, y: 40, width: 860, height: 20),
            singleLine: true
        )
        resultView.addSubview(subtitle)

        resultHintLabel = makeLabel(
            "",
            font: NSFont.systemFont(ofSize: 11, weight: .regular),
            color: Palette.muted,
            frame: NSRect(x: 50, y: 60, width: 860, height: 20),
            singleLine: true
        )
        resultView.addSubview(resultHintLabel)

        buildCard(
            superview: resultView,
            top: 88,
            height: 150,
            name: "复杂任务",
            meta: "gpt-6.3-astra  ·  默认思考中（高）",
            summary: "一句话总结：专攻大方案、重创意和关键提案，重要项目交给它。",
            body: "适合大型方案、复杂提案、复杂脚本等需要深度思考的任务。\n视频创意行业重点用途：品牌 TVC / 企业宣传片创意提案、大客户比稿方案、系列短剧与长视频脚本、分镜脚本与镜头设计、跨平台整合营销方案、创意策略与多版本审校、复杂 AI 视频提示词设计。\n默认高思考强度，逻辑更完整、结构更稳，建议把关键创意与重要提案交给这一档。"
        )

        buildCard(
            superview: resultView,
            top: 244,
            height: 118,
            name: "日常主力",
            meta: "gpt-6.2-sol  ·  默认思考中（中，可关闭）",
            summary: "一句话总结：日常写稿、改稿和常规处理都靠它，质量、速度与成本最均衡。",
            body: "适合日常文案、脚本初稿、分镜润色、口播稿、剪辑脚本、字幕与社媒文案、常规文档处理和问答。\n默认中等思考强度，兼顾质量、速度与成本；大多数日常生产任务用这一档即可。"
        )

        buildCard(
            superview: resultView,
            top: 368,
            height: 126,
            name: "简单任务",
            meta: "gpt-6-luna  ·  快速模式（不启用思考）",
            summary: "一句话总结：日常对话、查资料和琐碎重复的小活优先用它，快且省。",
            body: "适合日常对话、查资料，以及改写、摘要、提炼标题与标签、素材信息整理、格式化校对、简单翻译、基础分类和批量小文案。\n响应快、成本低，适合把琐碎重复的工作先交给它处理。"
        )

        let warnBox = ColorBoxView(frame: NSRect(x: 48, y: 500, width: 844, height: 88), color: Palette.warnBG)
        resultView.addSubview(warnBox)

        let warnBar = ColorBoxView(frame: NSRect(x: 0, y: 0, width: 5, height: 88), color: NSColor(srgbRed: 220.0 / 255.0, green: 38.0 / 255.0, blue: 38.0 / 255.0, alpha: 1))
        warnBox.addSubview(warnBar)

        let warnTitle = makeLabel(
            "重要提示",
            font: NSFont.systemFont(ofSize: 13, weight: .bold),
            color: Palette.warnTitle,
            frame: NSRect(x: 18, y: 4, width: 300, height: 22),
            singleLine: true
        )
        warnBox.addSubview(warnTitle)

        let warnBody = makeLabel(
            "· 试用期限内额度有限，请按需使用，避免无意义的批量调用。\n· 不得以任何方式泄露、转借或公开 API Key。\n· 后台有用量监控，异常用量将被停用。",
            font: NSFont.systemFont(ofSize: 11, weight: .regular),
            color: Palette.warnText,
            frame: NSRect(x: 18, y: 27, width: 808, height: 56),
            lineSpacing: 2.0
        )
        warnBox.addSubview(warnBody)

        let bottomBar = ColorBoxView(frame: NSRect(x: 0, y: 604, width: windowWidth, height: 84), color: .white)
        resultView.addSubview(bottomBar)

        let separator = ColorBoxView(frame: NSRect(x: 0, y: 0, width: windowWidth, height: 1), color: Palette.lineColor)
        bottomBar.addSubview(separator)

        let doneButton = ActionButton(title: "完成并关闭", style: .primary, target: self, action: #selector(finishAndClose))
        doneButton.frame = NSRect(x: 48, y: 20, width: 200, height: 44)
        bottomBar.addSubview(doneButton)

        let restartButton = ActionButton(title: "重新配置", style: .secondary, target: self, action: #selector(restartConfiguration))
        restartButton.frame = NSRect(x: 264, y: 20, width: 130, height: 44)
        bottomBar.addSubview(restartButton)
    }

    // MARK: - Navigation

    private func showPage(_ page: Page) {
        currentPage = page
        welcomeView.isHidden = page != .welcome
        keyView.isHidden = page != .key
        resultView.isHidden = page != .result

        if page == .key {
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.window.makeFirstResponder(self.keyField)
            }
        } else if page == .result {
            updateResultHint()
        }
    }

    private func updateResultHint() {
        if backupExisted {
            resultHintLabel.stringValue = "WorkBuddy 会自动同步；原配置已备份为 models.json.bak-时间戳 文件。"
        } else {
            resultHintLabel.stringValue = "WorkBuddy 会自动同步；如列表未刷新，请重开 WorkBuddy 或进入“设置 → 模型”查看。"
        }
    }

    private func showAlert(title: String, message: String, style: NSAlert.Style = .warning) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.alertStyle = style
        alert.addButton(withTitle: "好")
        alert.runModal()
    }

    // MARK: - Actions

    @objc private func toggleConfirm(_ sender: NSButton) {
        confirmed = sender.state == .on
        nextButton.setEnabledState(confirmed)
    }

    @objc private func nextFromWelcome() {
        guard confirmed else { return }
        guard ConfigManager.isWorkBuddyRunning() else {
            showAlert(
                title: "请先打开 WorkBuddy",
                message: "未检测到正在运行的 WorkBuddy。\n\n请先打开 WorkBuddy 并登录账号，保持运行后再点击“我已知悉，下一步”。"
            )
            return
        }
        resetStatus()
        showPage(.key)
    }

    @objc private func toggleShowKey(_ sender: NSButton) {
        rebuildKeyField(showPlaintext: sender.state == .on)
    }

    @objc private func backToWelcome() {
        showPage(.welcome)
        showKeyCheckbox.state = .off
        rebuildKeyField(showPlaintext: false)
        resetStatus()
    }

    @objc private func startConfigure() {
        let key = (keyField?.stringValue ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if key.isEmpty {
            showAlert(title: "提示", message: "请输入 API Key。")
            window.makeFirstResponder(keyField)
            return
        }
        guard ConfigManager.isValidKey(key) else {
            showAlert(
                title: "API Key 无效",
                message: "API Key 格式不正确。\n\n请确认：以 sk- 开头，只包含英文、数字和符号，且没有空格或换行。"
            )
            window.makeFirstResponder(keyField)
            return
        }
        guard ConfigManager.isWorkBuddyRunning() else {
            showAlert(
                title: "请先打开 WorkBuddy",
                message: "未检测到正在运行的 WorkBuddy。\n\n请先打开 WorkBuddy 并登录，再点击“开始自动配置”。"
            )
            return
        }

        statusLabel.stringValue = "正在写入 WorkBuddy 配置..."
        statusLabel.textColor = Palette.accent
        startButton.setEnabledState(false)
        backButton.setEnabledState(false)

        do {
            let outcome = try ConfigManager.applyConfig(apiKey: key, to: ConfigManager.defaultConfigURL())
            backupExisted = outcome.backupURL != nil
            resetStatus()
            showPage(.result)
            showKeyCheckbox.state = .off
            rebuildKeyField(showPlaintext: false, initialValue: "")
        } catch {
            statusLabel.stringValue = "配置未完成，请检查后重试。"
            statusLabel.textColor = Palette.warnTitle
            showAlert(
                title: "配置失败",
                message: "配置失败：\n\(error.localizedDescription)\n\n请确认 WorkBuddy 已登录，并检查本机 .workbuddy 目录是否可写。",
                style: .critical
            )
        }

        startButton.setEnabledState(true)
        backButton.setEnabledState(true)
    }

    private func resetStatus() {
        statusLabel.stringValue = "配置通常 1 秒内完成，请保持 WorkBuddy 运行。"
        statusLabel.textColor = Palette.muted
    }

    @objc private func finishAndClose() {
        NSApp.terminate(nil)
    }

    @objc private func restartConfiguration() {
        confirmed = false
        backupExisted = false
        confirmCheckbox.state = .off
        nextButton.setEnabledState(false)
        showKeyCheckbox.state = .off
        rebuildKeyField(showPlaintext: false, initialValue: "")
        resetStatus()
        showPage(.welcome)
    }
}
