# QuickNewFile · macOS 右键快速新建文件

在 macOS 的桌面或任意 Finder 窗口空白处 **右键 → 新建文件**，一键创建：

- 文本文档 `.txt`
- Word 文档 `.docx`
- Excel 表格 `.xlsx`
- PPT 演示文稿 `.pptx`
- Markdown `.md`

选择类型后会弹出命名框（默认名已选中，直接输入即可，不用写扩展名），回车即创建。重名或含非法字符会提示重新输入。

Office 文件使用最小化的标准 OOXML 空白模板，Word / Excel / PowerPoint / Pages / Numbers / Keynote 均可打开。

## 安装

需要 macOS 13+ 和 Xcode 命令行工具（`xcode-select --install`），**不需要完整的 Xcode**。

```bash
git clone https://github.com/acgliker/QuickNewFile.git
cd QuickNewFile
./rightclick/install-rightclick.sh
```

脚本会：生成空白模板 → 用 `swiftc` 编译访达扩展（Finder Sync）→ 本机自签名 → 安装到 `~/Applications/快速新建右键.app` 并启用。

如果右键菜单没出现：**系统设置 → 通用 → 登录项与扩展 → 访达扩展**，勾选「新建文件」。

## 卸载

```bash
./rightclick/uninstall-rightclick.sh
```

## 另一种用法：服务菜单 + 快捷键（可选）

不想装访达扩展的话，可以用 AppleScript 版本，通过「服务」菜单或自定义快捷键调用，额外支持 `.csv`：

```bash
./install.sh      # 安装
./uninstall.sh    # 卸载
```

安装后到 **系统设置 → 键盘 → 键盘快捷键 → 服务 → 通用**，给「快速新建文件」设置快捷键。

## 文件说明

| 文件 | 作用 |
|---|---|
| `rightclick/FinderSync.swift` | 访达右键扩展源码 |
| `rightclick/install-rightclick.sh` | 编译、签名、安装并启用右键扩展 |
| `rightclick/uninstall-rightclick.sh` | 卸载右键扩展 |
| `install.sh` | 生成空白模板；安装 AppleScript 版（服务菜单） |
| `newfile.applescript` | AppleScript 版源码 |
| `uninstall.sh` | 卸载 AppleScript 版 |

## 说明

- 扩展使用本机自签名（ad-hoc），只在编译它的这台 Mac 上运行；换电脑请重新运行安装脚本。
- 扩展运行在沙盒里，只被授予读写用户主目录和 `/Volumes/` 下文件的权限。
