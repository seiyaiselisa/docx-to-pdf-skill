-- docx_to_pdf.applescript
-- Microsoft Word for Mac 経由で .docx を .pdf に変換する
-- CloudStorage 配下への silent failure を自動回避（Desktop 経由で保存 → mv）
-- 保存後にファイル存在を検証し、失敗時は明示的にエラーを発報

-- 使い方:
--   osascript ~/Library/Scripts/docx_to_pdf.applescript <docx1> [<docx2> ...]
-- 出力: 各 .docx と同じパスの .pdf

on run argv
	if (count of argv) = 0 then
		return "Usage: osascript ~/Library/Scripts/docx_to_pdf.applescript <file1.docx> [<file2.docx> ...]"
	end if

	set resultLines to {}
	repeat with i from 1 to count of argv
		set docxPath to item i of argv
		set pdfPath to my replaceSuffix(docxPath, ".docx", ".pdf")
		try
			set outPath to my saveAsPDF(docxPath, pdfPath)
			set end of resultLines to "OK: " & outPath
		on error eMsg
			set end of resultLines to "FAIL: " & docxPath & " — " & eMsg
		end try
	end repeat

	set AppleScript's text item delimiters to linefeed
	set out to resultLines as text
	set AppleScript's text item delimiters to ""
	return out
end run

on saveAsPDF(docxPOSIX, pdfPOSIX)
	-- 入力ファイルの存在チェック
	try
		do shell script "test -f " & quoted form of docxPOSIX
	on error
		error "入力の.docxが見つかりません: " & docxPOSIX
	end try

	-- 保存先が CloudStorage 配下なら Desktop 経由に迂回
	set finalPath to pdfPOSIX
	set viaDesktop to false
	if pdfPOSIX contains "/CloudStorage/" then
		set baseName to do shell script "basename " & quoted form of pdfPOSIX
		set desktopPath to (POSIX path of (path to desktop folder)) & baseName
		set pdfPOSIX to desktopPath
		set viaDesktop to true
	end if

	-- 既存ファイルを削除（保存検証を確実にするため）
	try
		do shell script "rm -f " & quoted form of pdfPOSIX
	end try

	set docxHFS to (POSIX file docxPOSIX) as text
	set pdfHFS to (POSIX file pdfPOSIX) as text

	tell application "Microsoft Word"
		activate
		delay 1
		close every document without saving
		open docxHFS
		delay 2
		try
			save as document 1 file name pdfHFS file format (format PDF)
		on error eMsg number eNum
			try
				close every document without saving
			end try
			error "Word save as エラー: " & eMsg & " (" & eNum & ")"
		end try
		delay 1
		close every document without saving
	end tell

	-- 保存後のファイル存在・サイズ検証
	try
		do shell script "test -s " & quoted form of pdfPOSIX
	on error
		error "PDF保存が silent failure しました。保存先: " & pdfPOSIX & return & "（CloudStorage直接保存はmacOS Sequoia以降で抑制される既知事象）"
	end try

	-- CloudStorage 迂回時は最終パスへ移動
	if viaDesktop then
		try
			do shell script "mv " & quoted form of pdfPOSIX & " " & quoted form of finalPath
		on error eMsg
			error "Desktop から最終パスへの移動に失敗: " & finalPath & " — " & eMsg
		end try
		try
			do shell script "test -s " & quoted form of finalPath
		on error
			error "移動後のファイル検証に失敗: " & finalPath
		end try
	end if

	return finalPath
end saveAsPDF

on replaceSuffix(pathStr, oldSuffix, newSuffix)
	if pathStr ends with oldSuffix then
		set baseLen to (count of pathStr) - (count of oldSuffix)
		return (text 1 thru baseLen of pathStr) & newSuffix
	else
		return pathStr & newSuffix
	end if
end replaceSuffix
