-- 快速新建：在当前 Finder 位置（桌面或前台窗口）新建文件
property tplDir : ""

on run
	set tplDir to (POSIX path of (path to home folder)) & "Library/Application Support/QuickNewFile/templates/"

	-- 1. 目标文件夹：Finder 的“插入位置”（桌面被选中时就是桌面）
	set targetPath to ""
	try
		tell application "Finder" to set targetPath to POSIX path of ((insertion location) as alias)
	end try
	if targetPath is "" then set targetPath to POSIX path of (path to desktop folder)

	-- 2. 选择类型
	set typeLabels to {"文本文档 (.txt)", "Word 文档 (.docx)", "Excel 表格 (.xlsx)", "PPT 演示文稿 (.pptx)", "Markdown (.md)", "CSV (.csv)"}
	set typeExts to {"txt", "docx", "xlsx", "pptx", "md", "csv"}
	set typeNames to {"新建文本文档", "新建 Word 文档", "新建 Excel 表格", "新建 PPT 演示文稿", "新建 Markdown", "新建 CSV"}

	activate
	set picked to choose from list typeLabels with title "快速新建" with prompt "新建到：" & targetPath default items {item 1 of typeLabels} OK button name "下一步" cancel button name "取消"
	if picked is false then return
	set idx to 1
	repeat with i from 1 to count of typeLabels
		if item i of typeLabels is (item 1 of picked) then set idx to i
	end repeat
	set ext to item idx of typeExts

	-- 3. 输入文件名
	set dlg to display dialog "文件名：" default answer (item idx of typeNames) with title "快速新建" buttons {"取消", "创建", "创建并打开"} default button "创建" cancel button "取消"
	set baseName to text returned of dlg
	if baseName is "" then set baseName to item idx of typeNames
	if baseName ends with ("." & ext) then set baseName to text 1 thru -((length of ext) + 2) of baseName
	set openAfter to (button returned of dlg is "创建并打开")

	-- 4. 避免重名：名字 → 名字 2 → 名字 3 ...
	set newPath to targetPath & baseName & "." & ext
	set n to 2
	repeat while my fileExists(newPath)
		set newPath to targetPath & baseName & " " & n & "." & ext
		set n to n + 1
	end repeat

	-- 5. 复制模板
	do shell script "cp " & quoted form of (tplDir & "blank." & ext) & " " & quoted form of newPath

	if openAfter then
		do shell script "open " & quoted form of newPath
	else
		tell application "Finder"
			try
				select (POSIX file newPath as alias)
			end try
		end tell
	end if
end run

on fileExists(p)
	try
		do shell script "test -e " & quoted form of p
		return true
	on error
		return false
	end try
end fileExists
