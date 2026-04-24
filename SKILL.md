---
name: docx-to-pdf
description: Microsoft Word for Mac を使って .docx ファイルを .pdf に変換する。CloudStorage（Dropbox/iCloud等）配下での silent failure を自動検知して Desktop 経由で迂回し、保存後の存在検証も行う。
argument-hint: "<file1.docx> [<file2.docx> ...]"
allowed-tools: Bash(osascript *), Bash(ls *), Bash(test *)
---

以下の .docx ファイルを .pdf に変換する：

$ARGUMENTS

## 手順

1. 引数で渡された各 .docx ファイルを、同じディレクトリ・同じベース名の .pdf に変換する
2. 下記コマンドを実行する（引数はそのまま渡される）：

```bash
osascript ~/.claude/skills/docx-to-pdf/docx_to_pdf.applescript $ARGUMENTS
```

3. スクリプトは各ファイルについて `OK: <path>` または `FAIL: <path> — <理由>` を出力する
4. 全て OK なら成功を報告。FAIL が含まれていたら、失敗理由をそのままユーザーに伝える

## 実装メモ

- AppleScript 本体は `~/.claude/skills/docx-to-pdf/docx_to_pdf.applescript`
- Word for Mac の `save as` は CloudStorage 配下で silent failure する既知事象があるため、パスに `/CloudStorage/` を含む場合は自動で Desktop に一度保存→`mv` で目的地に移動する
- 保存後は `test -s` でファイルサイズ0超を検証、失敗時は明示的にエラー化
- 複数ファイルを連続処理する際、一部の環境で2件目以降が silent failure するケースを考慮し、**スクリプト側で1ファイルずつ処理**している（delay と close every document を挟む）

## 前提条件

- macOS
- Microsoft Word がインストールされていること
- 初回実行時に、以下のどちらか設定が必要：
  - システム設定 > プライバシーとセキュリティ > オートメーション で `osascript` → `Microsoft Word` を許可
  - （CloudStorage配下に直接保存したい場合）Word のフルディスクアクセス有効化
  - ただし CloudStorage はDesktop迂回が入るので、通常はオートメーション許可のみでOK
