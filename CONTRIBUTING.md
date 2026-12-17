# 開発規約

開発作業、改善点、不具合は [GitHub Issues](https://github.com/ashymonk/dotfiles/issues) で管理する。
Issue と開発文書は日本語、ラベルとコミットメッセージは英語で記載する。

## Issue の作成

登録前に、同じ対象と現象を扱う Issue を検索する。独立して完了を判定できる作業を1件の Issue にまとめる。

- タイトルは `[対象] 何をするか` とする。対象にはパッケージ名や `install`、`ci`、`docs` などを使う。
- 本文は [Issue テンプレート](.github/ISSUE_TEMPLATE/issue.md) に従う。CLI や AI エージェントから登録する場合も同じ見出しを使う。
- 不具合には再現条件と現象を書く。実装方法に制約がある場合は、対応内容に理由を添える。
- 完了条件には、入力・操作と期待結果を対にして書く。調査の場合は、何を明らかにすれば完了かを書く。

公開 Issue に認証情報、個人情報、端末固有の秘密情報を含めない。ログや設定例を添える前に該当箇所を伏せる。

## ラベル

`type:`、`area:`、`priority:` からそれぞれ1つを選ぶ。複数の候補がある場合は、完了条件から主な作業と対象を判断する。

### 作業種別

| ラベル | 選択基準 |
| --- | --- |
| `type:bug` | 期待した動作と実際の動作の違いを修正する |
| `type:feature` | 新しい機能を追加する |
| `type:improvement` | 既存機能の操作性、性能、互換性などを改善する |
| `type:maintenance` | 内部構造の整理、依存関係の更新、テストの整備を行う |
| `type:documentation` | 文書の作成・修正を主目的とする |
| `type:research` | 原因調査、技術調査、方式選定の結果をまとめる |

### 対象領域

| ラベル | 対象 |
| --- | --- |
| `area:installation` | 導入・解除、GNU Stow、フック、依存コマンドの確認、導入状態の診断 |
| `area:environment` | ツール間で共有する環境変数、XDG、PATH、ローカル設定、OS 間の差異 |
| `area:shell` | sh、Bash、Readline、補完、プロンプト、シェル用コマンド |
| `area:desktop` | X11、i3、urxvt、フォント、壁紙、ファイルマネージャー |
| `area:tools` | Git、Vim、tmux、VS Code、ctags、gtags、AI ツール |
| `area:repository` | 開発規約、文書体系、テスト基盤、CI、Issue 運用 |

例えば、Vim 固有の設定変更は `area:tools`、複数のツールが参照する XDG 環境変数の変更は `area:environment` とする。

### 優先度

| ラベル | 対応時期 |
| --- | --- |
| `priority:P0` | 進行中の作業に優先して直ちに対応する |
| `priority:P1` | 次の開発作業で優先して対応する |
| `priority:P2` | 通常の開発作業で対応する |
| `priority:P3` | 将来の対応候補として残す |

### 追加ラベル

該当するものをすべて付ける。セキュリティ上の問題の優先度は、影響範囲と発生可能性から判断する。

| ラベル | 選択基準 |
| --- | --- |
| `security` | 認証情報の扱い、画面ロックなど、セキュリティに関係する |
| `breaking-change` | 既存の操作方法や設定との互換性が失われる |

## Issue の記載例

**[X11] startxephyr の未使用 DISPLAY の判定を修正する**

`type:bug` `area:desktop` `priority:P1`

> ### 背景・目的
>
> `:0` と `:10` だけが使用中のとき、`startxephyr` が空いている `:1` を飛ばして `:2` を選ぶ。
>
> ### 対応内容
>
> DISPLAY 番号を完全一致で判定し、空いている最小の番号を選ぶ。
>
> ### 完了条件
>
> - [ ] `:0` と `:10` だけが使用中のとき、`:1` を選ぶ。
> - [ ] `:0` と `:1` だけが使用中のとき、`:2` を選ぶ。

## コミット

1コミットに1つの論理的な変更をまとめる。件名は `[scope] Summary` とし、対象に続けて英語の命令形で変更内容を書く。
変更理由や設計判断を残す場合は、空行を挟んで本文に記載する。関連 Issue がある場合は、末尾に `Refs: #番号` を付ける。

以下の番号は記載例である。

```text
[X11] Match display numbers exactly in startxephyr

Avoid treating display 1 as occupied when only display 10 matches
the same prefix.

Refs: #12
```
