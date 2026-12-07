#!/bin/bash
# 快速新建 —— 安装脚本
# 安装内容：
#   ~/Library/Application Support/QuickNewFile/templates/   空白模板
#   ~/Applications/快速新建.app                             主程序
#   ~/Library/Services/快速新建文件.workflow                 快速操作（右键菜单 / 快捷键）
set -euo pipefail

H="${DEST_HOME:-$HOME}"
SRC="$(cd "$(dirname "$0")" && pwd)"
SUPPORT="$H/Library/Application Support/QuickNewFile"
TPL="$SUPPORT/templates"
APP="$H/Applications/快速新建.app"
WF="$H/Library/Services/快速新建文件.workflow"

echo "==> 生成空白模板"
mkdir -p "$TPL"
: > "$TPL/blank.txt"
: > "$TPL/blank.md"
printf '\xEF\xBB\xBF' > "$TPL/blank.csv"   # 带 BOM，Excel 打开中文不乱码

BUILD="$(mktemp -d)"
trap 'rm -rf "$BUILD"' EXIT

# ---------- docx ----------
D="$BUILD/docx"; mkdir -p "$D/_rels" "$D/word"
cat > "$D/[Content_Types].xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/></Types>
EOF
cat > "$D/_rels/.rels" <<'EOF'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/></Relationships>
EOF
cat > "$D/word/document.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body><w:p/><w:sectPr><w:pgSz w:w="11906" w:h="16838"/><w:pgMar w:top="1440" w:right="1800" w:bottom="1440" w:left="1800" w:header="851" w:footer="992" w:gutter="0"/></w:sectPr></w:body></w:document>
EOF
rm -f "$TPL/blank.docx"
(cd "$D" && zip -qXD -r "$TPL/blank.docx" "[Content_Types].xml" _rels word)

# ---------- xlsx ----------
X="$BUILD/xlsx"; mkdir -p "$X/_rels" "$X/xl/_rels" "$X/xl/worksheets"
cat > "$X/[Content_Types].xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/></Types>
EOF
cat > "$X/_rels/.rels" <<'EOF'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/></Relationships>
EOF
cat > "$X/xl/workbook.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets><sheet name="Sheet1" sheetId="1" r:id="rId1"/></sheets></workbook>
EOF
cat > "$X/xl/_rels/workbook.xml.rels" <<'EOF'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/></Relationships>
EOF
cat > "$X/xl/worksheets/sheet1.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetData/></worksheet>
EOF
rm -f "$TPL/blank.xlsx"
(cd "$X" && zip -qXD -r "$TPL/blank.xlsx" "[Content_Types].xml" _rels xl)

# ---------- pptx（16:9，一页标题幻灯片）----------
P="$BUILD/pptx"
mkdir -p "$P/_rels" "$P/ppt/_rels" "$P/ppt/slides/_rels" "$P/ppt/slideLayouts/_rels" "$P/ppt/slideMasters/_rels" "$P/ppt/theme"
NS='xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main"'
REL='http://schemas.openxmlformats.org/officeDocument/2006/relationships'
CT='application/vnd.openxmlformats-officedocument'
GRP='<p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr><p:grpSpPr/>'
XMLHDR='<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'

cat > "$P/[Content_Types].xml" <<EOF
$XMLHDR
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/ppt/presentation.xml" ContentType="$CT.presentationml.presentation.main+xml"/><Override PartName="/ppt/slideMasters/slideMaster1.xml" ContentType="$CT.presentationml.slideMaster+xml"/><Override PartName="/ppt/slideLayouts/slideLayout1.xml" ContentType="$CT.presentationml.slideLayout+xml"/><Override PartName="/ppt/slides/slide1.xml" ContentType="$CT.presentationml.slide+xml"/><Override PartName="/ppt/theme/theme1.xml" ContentType="$CT.theme+xml"/></Types>
EOF
cat > "$P/_rels/.rels" <<EOF
$XMLHDR
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="$REL/officeDocument" Target="ppt/presentation.xml"/></Relationships>
EOF
cat > "$P/ppt/presentation.xml" <<EOF
$XMLHDR
<p:presentation $NS saveSubsetFonts="1"><p:sldMasterIdLst><p:sldMasterId id="2147483648" r:id="rId1"/></p:sldMasterIdLst><p:sldIdLst><p:sldId id="256" r:id="rId2"/></p:sldIdLst><p:sldSz cx="12192000" cy="6858000"/><p:notesSz cx="6858000" cy="9144000"/></p:presentation>
EOF
cat > "$P/ppt/_rels/presentation.xml.rels" <<EOF
$XMLHDR
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="$REL/slideMaster" Target="slideMasters/slideMaster1.xml"/><Relationship Id="rId2" Type="$REL/slide" Target="slides/slide1.xml"/><Relationship Id="rId3" Type="$REL/theme" Target="theme/theme1.xml"/></Relationships>
EOF
cat > "$P/ppt/slideMasters/slideMaster1.xml" <<EOF
$XMLHDR
<p:sldMaster $NS><p:cSld><p:bg><p:bgRef idx="1001"><a:schemeClr val="bg1"/></p:bgRef></p:bg><p:spTree>$GRP</p:spTree></p:cSld><p:clrMap bg1="lt1" tx1="dk1" bg2="lt2" tx2="dk2" accent1="accent1" accent2="accent2" accent3="accent3" accent4="accent4" accent5="accent5" accent6="accent6" hlink="hlink" folHlink="folHlink"/><p:sldLayoutIdLst><p:sldLayoutId id="2147483649" r:id="rId1"/></p:sldLayoutIdLst></p:sldMaster>
EOF
cat > "$P/ppt/slideMasters/_rels/slideMaster1.xml.rels" <<EOF
$XMLHDR
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="$REL/slideLayout" Target="../slideLayouts/slideLayout1.xml"/><Relationship Id="rId2" Type="$REL/theme" Target="../theme/theme1.xml"/></Relationships>
EOF
cat > "$P/ppt/slideLayouts/slideLayout1.xml" <<EOF
$XMLHDR
<p:sldLayout $NS type="title" preserve="1"><p:cSld name="Title Slide"><p:spTree>$GRP<p:sp><p:nvSpPr><p:cNvPr id="2" name="Title 1"/><p:cNvSpPr><a:spLocks noGrp="1"/></p:cNvSpPr><p:nvPr><p:ph type="ctrTitle"/></p:nvPr></p:nvSpPr><p:spPr><a:xfrm><a:off x="1524000" y="1122363"/><a:ext cx="9144000" cy="2387600"/></a:xfrm></p:spPr><p:txBody><a:bodyPr anchor="b"/><a:lstStyle><a:lvl1pPr algn="ctr"><a:defRPr sz="5400"/></a:lvl1pPr></a:lstStyle><a:p><a:r><a:rPr lang="zh-CN"/><a:t>单击此处添加标题</a:t></a:r></a:p></p:txBody></p:sp><p:sp><p:nvSpPr><p:cNvPr id="3" name="Subtitle 2"/><p:cNvSpPr><a:spLocks noGrp="1"/></p:cNvSpPr><p:nvPr><p:ph type="subTitle" idx="1"/></p:nvPr></p:nvSpPr><p:spPr><a:xfrm><a:off x="1524000" y="3602038"/><a:ext cx="9144000" cy="1655762"/></a:xfrm></p:spPr><p:txBody><a:bodyPr/><a:lstStyle><a:lvl1pPr algn="ctr"><a:defRPr sz="2400"/></a:lvl1pPr></a:lstStyle><a:p><a:r><a:rPr lang="zh-CN"/><a:t>单击此处添加副标题</a:t></a:r></a:p></p:txBody></p:sp></p:spTree></p:cSld><p:clrMapOvr><a:masterClrMapping/></p:clrMapOvr></p:sldLayout>
EOF
cat > "$P/ppt/slideLayouts/_rels/slideLayout1.xml.rels" <<EOF
$XMLHDR
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="$REL/slideMaster" Target="../slideMasters/slideMaster1.xml"/></Relationships>
EOF
cat > "$P/ppt/slides/slide1.xml" <<EOF
$XMLHDR
<p:sld $NS><p:cSld><p:spTree>$GRP<p:sp><p:nvSpPr><p:cNvPr id="2" name="Title 1"/><p:cNvSpPr><a:spLocks noGrp="1"/></p:cNvSpPr><p:nvPr><p:ph type="ctrTitle"/></p:nvPr></p:nvSpPr><p:spPr/><p:txBody><a:bodyPr/><a:lstStyle/><a:p><a:endParaRPr lang="zh-CN"/></a:p></p:txBody></p:sp><p:sp><p:nvSpPr><p:cNvPr id="3" name="Subtitle 2"/><p:cNvSpPr><a:spLocks noGrp="1"/></p:cNvSpPr><p:nvPr><p:ph type="subTitle" idx="1"/></p:nvPr></p:nvSpPr><p:spPr/><p:txBody><a:bodyPr/><a:lstStyle/><a:p><a:endParaRPr lang="zh-CN"/></a:p></p:txBody></p:sp></p:spTree></p:cSld><p:clrMapOvr><a:masterClrMapping/></p:clrMapOvr></p:sld>
EOF
cat > "$P/ppt/slides/_rels/slide1.xml.rels" <<EOF
$XMLHDR
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="$REL/slideLayout" Target="../slideLayouts/slideLayout1.xml"/></Relationships>
EOF
FILL='<a:solidFill><a:schemeClr val="phClr"/></a:solidFill>'
LN="<a:ln w=\"6350\">$FILL</a:ln>"
EFF='<a:effectStyle><a:effectLst/></a:effectStyle>'
cat > "$P/ppt/theme/theme1.xml" <<EOF
$XMLHDR
<a:theme xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" name="Office Theme"><a:themeElements><a:clrScheme name="Office"><a:dk1><a:sysClr val="windowText" lastClr="000000"/></a:dk1><a:lt1><a:sysClr val="window" lastClr="FFFFFF"/></a:lt1><a:dk2><a:srgbClr val="44546A"/></a:dk2><a:lt2><a:srgbClr val="E7E6E6"/></a:lt2><a:accent1><a:srgbClr val="4472C4"/></a:accent1><a:accent2><a:srgbClr val="ED7D31"/></a:accent2><a:accent3><a:srgbClr val="A5A5A5"/></a:accent3><a:accent4><a:srgbClr val="FFC000"/></a:accent4><a:accent5><a:srgbClr val="5B9BD5"/></a:accent5><a:accent6><a:srgbClr val="70AD47"/></a:accent6><a:hlink><a:srgbClr val="0563C1"/></a:hlink><a:folHlink><a:srgbClr val="954F72"/></a:folHlink></a:clrScheme><a:fontScheme name="Office"><a:majorFont><a:latin typeface="Calibri Light"/><a:ea typeface=""/><a:cs typeface=""/></a:majorFont><a:minorFont><a:latin typeface="Calibri"/><a:ea typeface=""/><a:cs typeface=""/></a:minorFont></a:fontScheme><a:fmtScheme name="Office"><a:fillStyleLst>$FILL$FILL$FILL</a:fillStyleLst><a:lnStyleLst>$LN$LN$LN</a:lnStyleLst><a:effectStyleLst>$EFF$EFF$EFF</a:effectStyleLst><a:bgFillStyleLst>$FILL$FILL$FILL</a:bgFillStyleLst></a:fmtScheme></a:themeElements></a:theme>
EOF
rm -f "$TPL/blank.pptx"
(cd "$P" && zip -qXD -r "$TPL/blank.pptx" "[Content_Types].xml" _rels ppt)

echo "==> 编译 快速新建.app"
mkdir -p "$H/Applications"
rm -rf "$APP"
osacompile -o "$APP" "$SRC/newfile.applescript"

echo "==> 安装快速操作（右键菜单 / 快捷键）"
mkdir -p "$WF/Contents"
rm -f "$WF/Contents/document.wflow" "$WF/Contents/Info.plist"
cat > "$WF/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>NSServices</key>
	<array>
		<dict>
			<key>NSMenuItem</key>
			<dict><key>default</key><string>快速新建文件</string></dict>
			<key>NSMessage</key>
			<string>runWorkflowAsService</string>
			<key>NSRequiredContext</key>
			<dict><key>NSApplicationIdentifier</key><string>com.apple.finder</string></dict>
		</dict>
	</array>
</dict>
</plist>
EOF
cat > "$WF/Contents/document.wflow" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>AMApplicationBuild</key><string>523</string>
	<key>AMApplicationVersion</key><string>2.10</string>
	<key>AMDocumentVersion</key><string>2</string>
	<key>actions</key>
	<array>
		<dict>
			<key>action</key>
			<dict>
				<key>AMAccepts</key>
				<dict>
					<key>Container</key><string>List</string>
					<key>Optional</key><true/>
					<key>Types</key><array><string>com.apple.cocoa.string</string></array>
				</dict>
				<key>AMActionVersion</key><string>2.0.3</string>
				<key>AMApplication</key><array><string>Automator</string></array>
				<key>AMParameterProperties</key>
				<dict>
					<key>COMMAND_STRING</key><dict/>
					<key>CheckedForUserDefaultShell</key><dict/>
					<key>inputMethod</key><dict/>
					<key>shell</key><dict/>
					<key>source</key><dict/>
				</dict>
				<key>AMProvides</key>
				<dict>
					<key>Container</key><string>List</string>
					<key>Types</key><array><string>com.apple.cocoa.string</string></array>
				</dict>
				<key>ActionBundlePath</key><string>/System/Library/Automator/Run Shell Script.action</string>
				<key>ActionName</key><string>Run Shell Script</string>
				<key>ActionParameters</key>
				<dict>
					<key>COMMAND_STRING</key><string>open -a "$HOME/Applications/快速新建.app"</string>
					<key>CheckedForUserDefaultShell</key><true/>
					<key>inputMethod</key><integer>0</integer>
					<key>shell</key><string>/bin/bash</string>
					<key>source</key><string></string>
				</dict>
				<key>BundleIdentifier</key><string>com.apple.RunShellScript</string>
				<key>CFBundleVersion</key><string>2.0.3</string>
				<key>CanShowSelectedItemsWhenRun</key><false/>
				<key>CanShowWhenRun</key><true/>
				<key>Category</key><array><string>AMCategoryUtilities</string></array>
				<key>Class Name</key><string>RunShellScriptAction</string>
				<key>InputUUID</key><string>6D1F3C1A-0F5B-4B7E-9C2A-1A2B3C4D5E01</string>
				<key>Keywords</key><array><string>Shell</string><string>Script</string></array>
				<key>OutputUUID</key><string>6D1F3C1A-0F5B-4B7E-9C2A-1A2B3C4D5E02</string>
				<key>UUID</key><string>6D1F3C1A-0F5B-4B7E-9C2A-1A2B3C4D5E03</string>
				<key>UnlocalizedApplications</key><array><string>Automator</string></array>
				<key>arguments</key><dict/>
				<key>isViewVisible</key><integer>1</integer>
				<key>location</key><string>309.000000:253.000000</string>
				<key>nibPath</key><string>/System/Library/Automator/Run Shell Script.action/Contents/Resources/Base.lproj/main.nib</string>
			</dict>
			<key>isViewVisible</key><integer>1</integer>
		</dict>
	</array>
	<key>connectors</key><dict/>
	<key>workflowMetaData</key>
	<dict>
		<key>applicationBundleIDsByPath</key><dict/>
		<key>applicationPaths</key><array/>
		<key>inputTypeIdentifier</key><string>com.apple.Automator.nothing</string>
		<key>outputTypeIdentifier</key><string>com.apple.Automator.nothing</string>
		<key>presentationMode</key><integer>15</integer>
		<key>processesInput</key><integer>0</integer>
		<key>serviceApplicationBundleID</key><string>com.apple.finder</string>
		<key>serviceApplicationPath</key><string>/System/Library/CoreServices/Finder.app</string>
		<key>serviceInputTypeIdentifier</key><string>com.apple.Automator.nothing</string>
		<key>serviceOutputTypeIdentifier</key><string>com.apple.Automator.nothing</string>
		<key>serviceProcessesInput</key><integer>0</integer>
		<key>systemImageName</key><string>NSActionTemplate</string>
		<key>useAutomaticInputType</key><integer>0</integer>
		<key>workflowTypeIdentifier</key><string>com.apple.Automator.servicesMenu</string>
	</dict>
</dict>
</plist>
EOF

# 刷新服务菜单
/System/Library/CoreServices/pbs -flush >/dev/null 2>&1 || true

cat <<'MSG'

✅ 安装完成！三种用法：
  1. 设置快捷键（推荐）：系统设置 → 键盘 → 键盘快捷键 → 服务 → 通用
     找到「快速新建文件」，双击右侧设置，例如 ⌃⌥N
  2. 右键菜单：在桌面或 Finder 窗口空白处右键 → 服务 → 快速新建文件
  3. 工具栏按钮：打开 ~/Applications，按住 ⌘ 把「快速新建.app」拖到 Finder 窗口顶部工具栏

首次运行会询问是否允许「快速新建」控制「访达」，请点「允许」。
MSG
