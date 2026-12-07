// 访达扩展：右键空白处 → 新建文件 → txt / Word / Excel / PPT / Markdown
import Cocoa
import FinderSync

@objc(FinderSync)
class FinderSync: FIFinderSync {
    struct Kind { let title: String; let ext: String; let base: String }

    let kinds: [Kind] = [
        Kind(title: "文本文档 (.txt)",      ext: "txt",  base: "新建文本文档"),
        Kind(title: "Word 文档 (.docx)",    ext: "docx", base: "新建 Word 文档"),
        Kind(title: "Excel 表格 (.xlsx)",   ext: "xlsx", base: "新建 Excel 表格"),
        Kind(title: "PPT 演示文稿 (.pptx)", ext: "pptx", base: "新建 PPT 演示文稿"),
        Kind(title: "Markdown (.md)",       ext: "md",   base: "新建 Markdown"),
    ]

    override init() {
        super.init()
        // 监视整个磁盘，这样桌面和任意文件夹都会出现菜单
        FIFinderSyncController.default().directoryURLs = [URL(fileURLWithPath: "/")]
    }

    override func menu(for menuKind: FIMenuKind) -> NSMenu? {
        guard menuKind == .contextualMenuForContainer else { return nil }
        let sub = NSMenu(title: "新建文件")
        for (i, k) in kinds.enumerated() {
            let item = NSMenuItem(title: k.title, action: #selector(createFile(_:)), keyEquivalent: "")
            item.tag = i
            sub.addItem(item)
        }
        let top = NSMenuItem(title: "新建文件", action: nil, keyEquivalent: "")
        top.submenu = sub
        let menu = NSMenu(title: "")
        menu.addItem(top)
        return menu
    }

    @objc func createFile(_ sender: NSMenuItem) {
        guard sender.tag >= 0, sender.tag < kinds.count,
              let dir = FIFinderSyncController.default().targetedURL() else { return }
        let k = kinds[sender.tag]
        guard let tpl = Bundle(for: FinderSync.self).url(forResource: "blank", withExtension: k.ext) else { return }

        // 默认名：不重名的「新建xx」「新建xx 2」…
        let fm = FileManager.default
        var suggested = k.base
        var n = 2
        while fm.fileExists(atPath: dir.appendingPathComponent("\(suggested).\(k.ext)").path) {
            suggested = "\(k.base) \(n)"
            n += 1
        }

        var message = "保存到：\(dir.path)"
        while true {
            guard let input = askName(title: "新建\(k.title)", message: message, defaultName: suggested) else { return }
            var name = input.trimmingCharacters(in: .whitespacesAndNewlines)
            if name.isEmpty { name = suggested }
            if name.lowercased().hasSuffix(".\(k.ext)") { name = String(name.dropLast(k.ext.count + 1)) }
            if name.contains("/") || name.contains(":") || name.hasPrefix(".") {
                message = "文件名不能包含 / 或 :，也不能以 . 开头"
                suggested = name
                continue
            }
            let dest = dir.appendingPathComponent("\(name).\(k.ext)")
            if fm.fileExists(atPath: dest.path) {
                message = "「\(name).\(k.ext)」已存在，请换个名字"
                suggested = name
                continue
            }
            do {
                try fm.copyItem(at: tpl, to: dest)
            } catch {
                NSLog("QuickNewFile: create failed: \(error)")
                let err = NSAlert()
                err.messageText = "新建失败"
                err.informativeText = error.localizedDescription
                err.runModal()
            }
            return
        }
    }

    /// 弹出命名框，返回输入的名字；取消返回 nil
    private func askName(title: String, message: String, defaultName: String) -> String? {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.addButton(withTitle: "创建")
        alert.addButton(withTitle: "取消")

        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 280, height: 24))
        field.stringValue = defaultName
        alert.accessoryView = field
        alert.window.initialFirstResponder = field
        alert.window.level = .floating

        NSApp.activate(ignoringOtherApps: true)
        DispatchQueue.main.async { field.selectText(nil) }
        return alert.runModal() == .alertFirstButtonReturn ? field.stringValue : nil
    }
}
