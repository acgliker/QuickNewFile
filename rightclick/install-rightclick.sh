#!/bin/bash
# 编译并安装访达右键扩展「新建文件」（模板由 ../install.sh 生成到临时目录，自带在扩展里）
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)"
APP="$HOME/Applications/快速新建右键.app"
APPID="local.quicknewfile.host"
EXTID="local.quicknewfile.host.findersync"
EXT="$APP/Contents/PlugIns/QuickNewFileExt.appex"
MINOS="13.0"
ARCH="$(uname -m)"

BUILD="$(mktemp -d)"; trap 'rm -rf "$BUILD"' EXIT

echo "==> 生成模板"
DEST_HOME="$BUILD/home" "$SRC/../install.sh" >/dev/null 2>&1
TPL="$BUILD/home/Library/Application Support/QuickNewFile/templates"
[ -f "$TPL/blank.pptx" ] || { echo "模板生成失败"; exit 1; }

echo "==> 编译"
# 宿主 App：只用来装扩展，打开时什么也不做
echo 'import Foundation' > "$BUILD/main.swift"
swiftc -O -target "$ARCH-apple-macos$MINOS" "$BUILD/main.swift" -o "$BUILD/host"
# 扩展
swiftc -O -target "$ARCH-apple-macos$MINOS" -module-name QuickNewFileExt -application-extension \
  -framework Cocoa -framework FinderSync \
  -Xlinker -e -Xlinker _NSExtensionMain \
  "$SRC/FinderSync.swift" -o "$BUILD/ext"

echo "==> 组装"
pluginkit -r "$EXT" >/dev/null 2>&1 || true
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$EXT/Contents/MacOS" "$EXT/Contents/Resources"
cp "$BUILD/host" "$APP/Contents/MacOS/QuickNewFileHost"
cp "$BUILD/ext"  "$EXT/Contents/MacOS/QuickNewFileExt"
cp "$TPL"/blank.{txt,docx,xlsx,pptx,md} "$EXT/Contents/Resources/"

cat > "$APP/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
	<key>CFBundleIdentifier</key><string>$APPID</string>
	<key>CFBundleName</key><string>快速新建右键</string>
	<key>CFBundleExecutable</key><string>QuickNewFileHost</string>
	<key>CFBundlePackageType</key><string>APPL</string>
	<key>CFBundleVersion</key><string>1</string>
	<key>CFBundleShortVersionString</key><string>1.0</string>
	<key>LSMinimumSystemVersion</key><string>$MINOS</string>
	<key>LSUIElement</key><true/>
</dict></plist>
EOF

cat > "$EXT/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
	<key>CFBundleIdentifier</key><string>$EXTID</string>
	<key>CFBundleName</key><string>新建文件</string>
	<key>CFBundleDisplayName</key><string>新建文件</string>
	<key>CFBundleExecutable</key><string>QuickNewFileExt</string>
	<key>CFBundlePackageType</key><string>XPC!</string>
	<key>CFBundleVersion</key><string>1</string>
	<key>CFBundleShortVersionString</key><string>1.0</string>
	<key>CFBundleSupportedPlatforms</key><array><string>MacOSX</string></array>
	<key>LSMinimumSystemVersion</key><string>$MINOS</string>
	<key>NSExtension</key><dict>
		<key>NSExtensionAttributes</key><dict/>
		<key>NSExtensionPointIdentifier</key><string>com.apple.FinderSync</string>
		<key>NSExtensionPrincipalClass</key><string>FinderSync</string>
	</dict>
</dict></plist>
EOF

cat > "$BUILD/ext.entitlements" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
	<key>com.apple.security.app-sandbox</key><true/>
	<key>com.apple.security.temporary-exception.files.home-relative-path.read-write</key><array><string>/</string></array>
	<key>com.apple.security.temporary-exception.files.absolute-path.read-write</key><array><string>/Volumes/</string></array>
</dict></plist>
EOF

echo "==> 签名（本机自签名）"
codesign --force --sign - --entitlements "$BUILD/ext.entitlements" "$EXT"
codesign --force --sign - "$APP"

echo "==> 注册并启用扩展"
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f -R "$APP"
pluginkit -a "$EXT"
for i in 1 2 3 4 5 6 7 8 9 10; do
  pluginkit -m -i "$EXTID" | grep -q "$EXTID" && break
  sleep 1
done
pluginkit -e use -i "$EXTID"

echo
echo "✅ 完成。在桌面或 Finder 窗口空白处右键 → 新建文件"
echo "   如果菜单没出现：系统设置 → 通用 → 登录项与扩展 → 访达（Finder）扩展，勾选「新建文件」"
