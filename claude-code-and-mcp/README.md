# Claude CodeベストプラクティスとMCP基盤の調査

調査日 2026-11-29（日本時間）

[shanraisshan/claude-code-best-practice](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/README.md)の主要機能、開発ワークフロー、掲載プロジェクト、84件のTipsを調べた。添付画像に登場したCloudflare MCP PortalとExecutorも、両社の資料とMCP仕様に沿って調べた。調査元のコミットは[`4105629`](https://github.com/shanraisshan/claude-code-best-practice/commit/4105629a71ea9e2c6e6b110a6274c021e0e783a5)。機能の説明は確認日時点の資料に基づき、サーバーへの接続やClaude Codeでの実行は未実施。

| 読みたい内容 | 資料 |
| --- | --- |
| CLAUDE.md、Skill、Subagent、Hook、MCP、実験機能と天気デモの構造 | [01 Claude Codeの機能](01-claude-code.md) |
| Superpowers、Spec Kit、OpenSpec、ECCなど。開発手法、複数モデル連携、Skill・Agent集の違い | [02 ワークフローと関連プロジェクト](02-workflows.md) |
| CloudflareとExecutorの構成、OAuth、ツール制御、承認、料金、接続条件 | [03 MCPゲートウェイ比較](03-mcp-gateways.md) |
| 元READMEの84件のTipsと技術レポートの要点 | [04 Tipsと技術レポート](04-tips-and-reports.md) |

## 調査で分かったこと

- **Claude Codeの設定は役割で決める。** チームの共通ルールは`CLAUDE.md`、繰り返し使う作業手順はSkill、別コンテキストで行う調査やレビューはSubagent、イベントに連動して確実に起動する処理はHook、外部APIはMCPが担当する。既存の`.claude/commands/`は引き続き使え、新規の手順はSkillにまとめられる。[機能の公式比較](https://code.claude.com/docs/en/features-overview) · [Skills](https://code.claude.com/docs/en/skills)
- **Cloudflare MCP Portalは既存MCPサーバーを束ねる。** 2026-09-24に一般提供。Accessのポリシー、ツールの公開範囲、ユーザーごとの上流OAuth、ログを入口で扱える。[GA告知](https://developers.cloudflare.com/changelog/post/2026-09-24-mcp-portals-ga/) · [公式ガイド](https://developers.cloudflare.com/cloudflare-one/access-controls/ai-controls/mcp-portals/)
- **Executorは外部サービス用のツールも作れる。** TypeScriptのappに外部アカウントを結び付け、OpenAPIやMCPなどを取り込める。複数サービスをまたぐ処理や、ツール入力に応じた承認をappに定義できる。Hosted、Local、Self-hostの選択肢がある。[Executorの概要](https://executor.sh/docs) · [データソースの取り込み](https://executor.sh/docs/build/import)

添付画像は表示対象の特定に用いた。製品の仕様や接続条件は公式資料を参照した。
