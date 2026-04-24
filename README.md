# docx-to-pdf (Claude Code Skill)

Microsoft Word for Mac を使って `.docx` を `.pdf` に変換する Claude Code のカスタム skill。

## 機能

- `.docx` → `.pdf` を Word 経由で変換（レイアウト維持）
- **CloudStorage (Dropbox / iCloud 等) 配下での silent failure を自動回避**
  - 保存先が `/CloudStorage/` を含む場合、一度 Desktop に保存 → `mv` で目的地へ移動
- 保存後のファイル存在検証（silent failure を明示的にエラー化）
- 複数ファイル対応（1ファイルずつ安全に処理）

## 前提条件

- macOS
- Microsoft Word がインストール済み
- Claude Code （terminal / CLI 版）

## インストール手順

1. zip を解凍して `docx-to-pdf/` フォルダを取得
2. 以下の場所に配置：

   ```bash
   mkdir -p ~/.claude/skills
   mv docx-to-pdf ~/.claude/skills/
   ```

3. Claude Code を再起動（もしくはセッション再作成）

## 初回実行時の許可

初めて実行すると、以下のダイアログが表示される場合があります：

- **「osascript」が「Microsoft Word」を制御するアクセスを要求しています** → **OK** をクリック
- （必要に応じて）システム設定 > プライバシーとセキュリティ > オートメーション で確認

## 使い方

### Claude Code 内（推奨）

```
/docx-to-pdf /path/to/file.docx
```

複数ファイル：
```
/docx-to-pdf /path/to/file1.docx /path/to/file2.docx
```

### シェル直接（skill 登録不要な人向け）

```bash
osascript ~/.claude/skills/docx-to-pdf/docx_to_pdf.applescript /path/to/file.docx
```

## 出力

各ファイルについて以下のいずれかが返ります：

```
OK: /path/to/file.pdf
FAIL: /path/to/file.docx — <理由>
```

出力 PDF は元の `.docx` と同じディレクトリ・同じベース名で生成されます（例：`report.docx` → `report.pdf`）。

## 既知の制限

- **Microsoft Word for Mac が必要**（LibreOffice/Pages は未対応）
- 初回は Word が自動起動するため、数秒の遅延あり
- Word が別ファイルを編集中でも処理は進むが、念のため関係ない文書は閉じておくと安全

## トラブルシューティング

| 症状 | 対処 |
|---|---|
| `silent failure` エラー | パスに特殊文字が含まれていないか確認。対象を Desktop 等シンプルな場所に移して再試行 |
| `save as` エラー | Word を一度 `Cmd+Q` で完全終了してから再試行 |
| オートメーション許可が出ない | システム設定 > プライバシーとセキュリティ > オートメーション で osascript の Word 項目を ON |

## ファイル構成

```
docx-to-pdf/
├── SKILL.md                    # Claude Code skill 定義
├── docx_to_pdf.applescript     # Word を操作する本体スクリプト
└── README.md                   # このファイル
```
