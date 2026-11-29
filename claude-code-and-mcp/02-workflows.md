# ワークフローと関連プロジェクト

[調査トップ](README.md) · [元リポジトリ](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/README.md)

## 共通の進め方

既存実装とテストを調べ、受け入れ条件を先に書き、変更を小さく実装する。レビューではPRの差分、実行したテスト、残った課題を確認する。どの仕組みでも、計画から実装へ引き継ぐ成果物と、レビューで何を合格とするかを決めておくと比較しやすい。[AnthropicのBest practices](https://code.claude.com/docs/en/best-practices)

| 手順 | 成果物 | Spring Batchでの例 |
| --- | --- | --- |
| 調査 | 現行仕様、対象ファイル、既存テスト | 再実行パラメータと重複防止の箇所を特定 |
| 計画 | 受け入れ条件、実装単位、確認方法 | 中断したStepからの再開、二重起動、正常終了を個別の条件にする |
| 実装 | 小さい差分と実行したテスト | 一つのStepから既存ジョブと差分比較を始める |
| レビュー | 指摘箇所、再現条件、確認済み項目 | 並行実行と途中失敗のテスト結果を別セッションで確認 |
| 取り込み | PRの説明、CI結果、必要なら切り戻し方法 | 設定とデータの互換性、ステージング実行結果を添付 |

## Development Workflowsに掲載された12プロジェクト

| プロジェクト | 特徴 | 向く場面・確認点 |
| --- | --- | --- |
| [Matt Pocock Skills](https://github.com/mattpocock/skills) | 対話で曖昧な要求を詰め、仕様・チケット・TDD・レビューへ進むSkills。 | 要求の曖昧さが主なボトルネック。まず仕様確認だけ使い、プロジェクトの課題管理と用語を整える。 |
| [Superpowers](https://github.com/obra/superpowers) | ブレインストーミング、計画、worktree、TDD、Subagentレビュー、ブランチの仕上げを通す。 | 既存テストがあり変更を段階的に進めたい。小さな修正では全手順のコストを見積もる。 |
| [ECC（Everything Claude Code）](https://github.com/affaan-m/ECC) | Skills、Agents、Hooks、ルールなどをまとめたハーネス。元READMEの旧リポジトリ名は現行のECCに読み替える。 | 多数の機能を横断して整備したい。既存の権限設定やHookとの重複を調べる。 |
| [GitHub Spec Kit](https://github.com/github/spec-kit) | 仕様から計画・実装に至る成果物を揃える。機能開発やバグ修正の進め方をCLIで用意する。 | チームで要求・計画・タスクを履歴として共有したい。対象クライアントの構文を確認する。 |
| [gstack](https://github.com/garrytan/gstack) | プロダクト、設計、実装レビュー、ブラウザQA、リリースの役割別Skillsを揃える。 | UIや事業判断を含む変更。利用中のホストでブラウザとリリース機能が使えるか確認する。 |
| [Addy Osmaniのagent-skills](https://github.com/addyosmani/agent-skills) | 仕様、計画、実装、テスト、レビューなどをSkillとして利用できる。 | 欲しい工程だけ採用しやすい。単体インストール時はリポジトリ共通の補助資料が付くか確認する。 |
| [OpenSpec](https://github.com/Fission-AI/OpenSpec) | 既存仕様に対する変更提案と差分を文書化し、実装後にアーカイブする。 | 既存製品に変更を積み重ねたい。維持する仕様や承認手順を決めてから導入する。 |
| [GSD Core](https://github.com/open-gsd/gsd-core) | 長い作業を小さな単位へ分けて進める。元READMEが示す旧リポジトリはアーカイブ済みで、現行はGSD Core。 | 長めの開発で進捗と引き継ぎが必要。[移転告知](https://github.com/gsd-build/get-shit-done)から現行版を確認する。 |
| [BMad Method](https://github.com/bmad-code-org/BMAD-METHOD) | 分析、プロダクト、設計、実装の役割と成果物を持つ開発手法。 | 新規機能で意思決定の記録を残したい。READMEは安定系列とプレビューを案内している。 |
| [oh-my-claudecode](https://github.com/Yeachan-Heo/oh-my-claudecode) | マルチエージェントを組み合わせて計画・実装・検証を進める。 | 独立できる作業が多い。並列数、担当ファイル、停止条件、利用量を確認する。 |
| [Compound Engineering](https://github.com/EveryInc/compound-engineering-plugin) | 計画・実装・レビューを進め、得た知識や判断を次回使える形で残す。 | 同じ失敗やレビュー指摘が繰り返されるチーム。検索可能な検証手順を知識として残す。 |
| [HumanLayer](https://github.com/humanlayer/humanlayer) | 元READMEはResearch・Plan・Implement系の実践を紹介。現行リポジトリに加え、RPIの背景は公式ブログを読むと分かりやすい。 | 大規模な既存コードを先に調べたい。[Advanced Context Engineering](https://www.humanlayer.dev/blog/advanced-context-engineering) |

### RPIと掲載されている個人の実践

| 項目 | 調査結果 |
| --- | --- |
| RPI | 調査結果、計画、実装を独立した成果物にする。調査時に実装可能性を確認し、各実装段階に検証を置く。[元のRPIデモ](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/development-workflows/rpi/rpi-workflow.md) |
| Ralph Wiggum Loop | 完了条件に達するまで反復する。元の自己改善デモでは、評価条件を途中で緩めると見かけ上の成功が起き得る。実務で使うならループ回数と評価セットを固定する。[作者の実験](https://github.com/shanraisshan/ralph-wiggum-self-evolving-loop) |
| Andrej Karpathy | 元READMEは本人の投稿を紹介する。エージェントを実際の開発ループに組み込む個人の経験として読む。[投稿](https://x.com/karpathy/status/2015883857489522876) |
| Peter Steinberger | 元READMEは本人が開発フローを語った動画へ案内する。実行の速さを重視する個人例として、チームの承認やテスト要件とは別に評価する。[動画](https://youtu.be/8lF7HmQ_RgY?t=2582) |
| Boris Cherny / Thariq Shihipar | Claude Codeチームの実践例。検証、セッション運用、Skill設計、レビューが中心。個人の設定や当時のモデル条件は資料の日付も確認する。[元READMEのTips](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/README.md#tips-prompting) |

## 複数モデルを使う4つのプロジェクト

元のクロスモデル例では、Claude Codeで調査・計画し、Codexでコードベースと照合する。Claude Codeで実装した後、別セッションのCodexが計画・差分・テスト結果を検証する。受け渡しには同じMarkdown計画とGit差分を使える。[元のクロスモデル手順](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/development-workflows/cross-model-workflow/cross-model-workflow.md)

| プロジェクト | 何をつなぐか | 確認点 |
| --- | --- | --- |
| [Claude Code Router](https://github.com/musistudio/claude-code-router) | Claude Codeなどのリクエストをモデル提供元へ振り分けるルーター。 | API互換性、ツール呼び出しの形式、データの送信先。 |
| [CLIProxyAPI](https://github.com/router-for-me/CLIProxyAPI) | 対応するモデルサービスを互換API経由で利用するプロキシ。 | 上流サービスの認証・利用規約、鍵の管理、障害時の扱い。 |
| [OpenAI Codex Plugin for Claude Code](https://github.com/openai/codex-plugin-cc) | Claude CodeからCodexレビューなどを呼ぶ公式プラグイン。 | Codex側の認証と送信する差分・リポジトリの範囲。 |
| [PAL MCP Server](https://github.com/BeehiveInnovations/pal-mcp-server) | MCP経由で複数モデルにレビューや比較を依頼する。 | 提供元別の料金、鍵、送信データ、戻り値を確認する。 |

## Skill Collectionsの10プロジェクト

| プロジェクト | 内容と選び方 |
| --- | --- |
| [Matt Pocock Skills](https://github.com/mattpocock/skills) | 要求の深掘り、TDD、リファクタリングなど。最初に自分の課題管理とプロジェクト用語を設定する。 |
| [Anthropic Skills](https://github.com/anthropics/skills) | Anthropicの公式サンプル集。Skillのフォルダ構造や管理方法を学べる。利用時は対象Skillのライセンスも見る。 |
| [Understand Anything](https://github.com/Egonex-AI/Understand-Anything) | 構造・依存・業務ロジックをグラフで探索する。新規参加時のコード調査に使い、結果を実ファイルで確認する。 |
| [Scientific Agent Skills](https://github.com/K-Dense-AI/scientific-agent-skills) | 研究データの解析・可視化など向けのSkill集。扱うデータと依存パッケージに適したSkillを選ぶ。 |
| [wshobson/agents](https://github.com/wshobson/agents) | 複数ハーネス向けのPlugin・Agent・Skill集。対象のホストで使える組み合わせを確認する。 |
| [Awesome Agent Skills](https://github.com/VoltAgent/awesome-agent-skills) | 外部Skillを集めた索引。導入前に各配布元のコード、ライセンス、更新状況を確認する。 |
| [Impeccable](https://github.com/pbakaus/impeccable) | UI設計、配色、アクセシビリティ、品質評価を扱う。生成結果は実ブラウザとテストで確かめる。 |
| [Addy Osmaniのagent-skills](https://github.com/addyosmani/agent-skills) | ソフトウェア開発工程向け。単体導入時は共有チェックリストへの参照が解決できるか確認する。 |
| [alirezarezvani/claude-skills](https://github.com/alirezarezvani/claude-skills) | エンジニアリングやプロダクト運用などの役割別Skill集。必要なカテゴリを選べる。 |
| [draw-json-architecture-skill](https://github.com/shanraisshan/draw-json-architecture-skill) | 構成や画面を図にする作者の単一Skill。設計図の要素や依存方向は元の設計資料と照合する。 |

## Agent Collectionsの2プロジェクト

| プロジェクト | 内容と選び方 |
| --- | --- |
| [Agency Agents](https://github.com/msitarzewski/agency-agents) | 分野別の専門家をAgent定義で配布。責務と出力形式が必要な作業を一つ選んで比較する。 |
| [Awesome Claude Code Subagents](https://github.com/VoltAgent/awesome-claude-code-subagents) | 分野別のSubagentカタログ。利用する設定のツール権限、モデル、参照ファイルを確認する。 |

元READMEのCommunity、動画・Podcast、企業・スポンサー、Star Historyは供給元や経緯をたどるための索引として元資料にリンクした。表の機能は各プロジェクトの公開資料に基づく。インストールや性能測定は未実施で、Star数は比較指標に含めていない。[元README](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/README.md)
