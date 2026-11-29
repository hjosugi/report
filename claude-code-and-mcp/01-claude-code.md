# Claude Codeの機能

[調査トップ](README.md) · [元リポジトリのREADME](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/README.md) · [Anthropicの機能比較](https://code.claude.com/docs/en/features-overview)

## 基本機能と設定

| 機能 | 適した用途と注意点 | 資料 |
| --- | --- | --- |
| Subagents | 別コンテキストで探索・レビューを行い、結果を親へ返す。プロジェクト定義は`.claude/agents/<name>.md`。使えるツールは公式の`tools`と`disallowedTools`で指定する。 | [公式](https://code.claude.com/docs/en/sub-agents) · [元の実装](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/implementation/claude-subagents-implementation.md) |
| Custom commands | `.claude/commands/<name>.md`は互換性がある。現在はCustom commandsとSkillsが統合され、既存コマンドもClaudeから自動起動し得る。明示実行だけにする設定は`disable-model-invocation: true`。 | [公式](https://code.claude.com/docs/en/skills) · [組み込みコマンド一覧](https://code.claude.com/docs/en/commands) |
| Skills | `.claude/skills/<name>/SKILL.md`と補助ファイルで作業手順を共有する。説明には発火条件を書き、詳細資料は必要時に読ませる。`user-invocable: false`はメニューから隠す設定。`context: fork`は別コンテキストが必要なときに使う。 | [公式](https://code.claude.com/docs/en/skills) |
| Workflows | 公式のCommon workflowsは既存コード理解、計画、デバッグなどの手順集。元リポジトリの天気デモはMarkdownの手順をつなぐ。複数SubagentをJavaScriptで制御するDynamic Workflowsも別途提供される。 | [Common workflows](https://code.claude.com/docs/en/common-workflows) · [Dynamic Workflows](https://code.claude.com/docs/en/workflows) |
| Hooks | ツールの利用前後や停止時に処理を起動する。たとえば`PreToolUse`で許否を判定し、`PostToolUse`で整形する。コマンドを定義したHookは実行環境の権限で動くため、共有設定の差分もレビューする。 | [公式](https://code.claude.com/docs/en/hooks) · [作者のHooks集](https://github.com/shanraisshan/claude-code-hooks) |
| MCP | ローカルプロセスやリモートHTTPサーバーのツールを利用する。共有のプロジェクト設定は`.mcp.json`。元のデモはPlaywright、Context7、DeepWikiをstdioで起動する例。利用前にパッケージの提供元と必要な権限を確認する。 | [公式](https://code.claude.com/docs/en/mcp) · [元の設定](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/.mcp.json) |
| Plugins | Skills、Subagents、Hooks、MCP、LSPなどを配布する単位。個人の設定を試す段階から、複数リポジトリで同じ設定を配布する段階に進むときに役立つ。 | [公式](https://code.claude.com/docs/en/plugins/overview) |
| Settings・Permissions | `.claude/settings.json`はチーム共有、`.claude/settings.local.json`はプロジェクト内の個人設定、`~/.claude/settings.json`は利用者全体の設定。組織のManaged settingsも確認する。ファイル・ネットワーク制約をかけるSandboxはツール権限と併用する。 | [Settings](https://code.claude.com/docs/en/settings) · [Permissions](https://code.claude.com/docs/en/permissions) · [Sandbox](https://code.claude.com/docs/en/sandboxing) |
| Status Line | 現在のディレクトリ、モデル、コンテキストの使用状況などを表示する。設定先は`statusLine`。登録するスクリプトにはセッションのJSONが渡るため、表示とログの取り扱いを確認する。 | [公式](https://code.claude.com/docs/en/statusline) · [作者の実装](https://github.com/shanraisshan/claude-code-status-line) |
| Memory | `CLAUDE.md`は人が管理するプロジェクト指示。`.claude/rules/`の`paths`で対象を限定できる。Auto MemoryはClaudeがローカルに蓄積する。Subagentの`memory`には独自の保存スコープがある。 | [公式](https://code.claude.com/docs/en/memory) · [Subagent Memory](https://code.claude.com/docs/en/sub-agents) |
| Checkpointing | 会話とClaudeの編集を`/rewind`で戻せる。Bash経由のファイル変更や外部サービスへの書き込みを戻す場合は別途復旧が必要。 | [公式](https://code.claude.com/docs/en/checkpointing) |
| Sessions | `claude --continue`で直近の作業、`claude --resume`で特定のセッションへ戻る。`/branch`で会話を分岐できる。 | [公式](https://code.claude.com/docs/en/sessions) |
| Context Window | `/context`で消費内訳、`/compact`で残す観点を指定して要約、`/clear`で新しい話題に切り替える。失敗した試行が多ければ、再開メモと別セッションも選べる。 | [公式](https://code.claude.com/docs/en/context-window) |
| CLI flags | `claude -p`は非対話実行。`--output-format`は機械処理用、`--worktree`は作業ディレクトリ分離に使える。利用前に対象端末のバージョンと`claude --help`を確認する。 | [公式](https://code.claude.com/docs/en/cli-reference) |
| AI Terms・Best Practices・Prompt Library | 用語集はコミュニティ資料。公式の実践ガイドでは、検証手段を明示する、探索と実装の段階を切り分ける、作業に必要な背景を渡すといった基本を扱う。Prompt Libraryはプロンプト例を探す入口。 | [用語集](https://github.com/shanraisshan/claude-code-codex-cursor-gemini/blob/main/reports/ai-terms.md) · [Best practices](https://code.claude.com/docs/en/best-practices) · [Prompt Library](https://code.claude.com/docs/en/prompt-library) |

## 元READMEのHot掲載機能

提供対象や最低バージョンは変わるため、各公式リンクにあるAvailabilityを確認する。

| 機能 | 何に使うか | 資料 |
| --- | --- | --- |
| Ultrareview | クラウドの深いレビューで修正ブランチや差分を確認する。待ち時間と利用枠を見込んで使う。 | [公式](https://code.claude.com/docs/en/ultrareview) |
| Devcontainers | 開発ツールと依存関係をコンテナに揃える。マウントやトークンの範囲はコンテナ構成で決まる。 | [公式](https://code.claude.com/docs/en/devcontainer) |
| Channels | DiscordやTelegramなどから起動済みのセッションにイベントを届ける研究プレビュー。組織での有効化や認証方式に条件がある。 | [公式](https://code.claude.com/docs/en/channels) |
| No Flicker Mode | `/tui fullscreen`で全画面レンダラーに切り替える研究プレビュー。`/tui default`で従来表示に戻る。 | [公式](https://code.claude.com/docs/en/fullscreen) |
| Auto Mode | 分類器がツール操作を評価して許可判断を行う。管理者設定、明示的な権限、利用条件をあわせて確認する。 | [公式](https://code.claude.com/docs/en/permission-modes#eliminate-prompts-with-auto-mode) |
| Power-ups | `/powerup`でClaude Codeの機能を短いインタラクティブレッスンで学ぶ。 | [元資料](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/best-practice/claude-power-ups.md) · [公式コマンド一覧](https://code.claude.com/docs/en/commands) |
| Fast Mode | 対応モデルで`/fast`を切り替える。対応状況、価格、利用枠はモデルと契約で変わる。 | [公式](https://code.claude.com/docs/en/fast-mode) |
| Advisor | 作業中のモデルから難しい判断だけを上位モデルに相談。実験機能で対象の提供経路に条件がある。 | [公式](https://code.claude.com/docs/en/advisor) |
| Code Mode | ツール呼び出しをコードにまとめる実験機能。クライアント側の機能で、CloudflareやExecutorによるサーバー側のツール実行とは実行環境が異なる。 | [公式](https://code.claude.com/docs/en/code-mode) |
| Computer Use | CLIからデスクトップ画面を操作する。CLI版の公式案内ではmacOS向け研究プレビューで、プランと対話セッションに条件がある。 | [公式](https://code.claude.com/docs/en/computer-use) |
| Agent SDK | PythonやTypeScriptからエージェントを組み込む。ツール、権限、イベント、出力の検証をアプリ側で扱う。 | [公式](https://code.claude.com/docs/en/agent-sdk/overview) |
| Ralph Wiggum Loop | 完了条件を満たすまで再評価する反復パターン。実験では終了条件と回数上限、評価方法を先に決める。 | [Anthropicの実装](https://github.com/anthropics/claude-code/tree/main/plugins/ralph-wiggum) · [作者の実験](https://github.com/shanraisshan/ralph-wiggum-self-evolving-loop) |
| Chrome | Chrome拡張を通じてブラウザの状態を観察したり画面を操作したりする。反復テストには専用のテストコードが使える。 | [公式](https://code.claude.com/docs/en/chrome) |
| Claude Code Web | クラウド側の作業環境でタスクを動かす。設定ファイル、環境変数、ネットワーク、接続リポジトリの取り扱いを確認する。 | [公式](https://code.claude.com/docs/en/claude-code-on-the-web) |
| Projects | Claude Codeのクラウド機能で継続的なプロジェクト作業を調整する。利用可否はアカウントの提供条件に従う。 | [公式](https://code.claude.com/docs/en/claude-projects) |
| Artifacts | セッションから生成した資料やデモを表示・共有する。共有範囲を確認してから使う。 | [公式](https://code.claude.com/docs/en/artifacts) |
| Slack | 元READMEは`@Claude`を掲載。現行公式ガイドは旧Claude Code in Slackの後継としてTeam・Enterprise向けClaude Tagを案内し、個人プラン向けにはProjectsまたはクラウドセッションを案内する。 | [公式](https://code.claude.com/docs/en/slack) |
| Code Review | GitHub PRに対するマネージドレビュー。ローカルの`/code-review`もあり、対象差分と実行場所に応じて選ぶ。 | [マネージド](https://code.claude.com/docs/en/code-review) · [ローカル](https://code.claude.com/docs/en/code-review-local) |
| GitHub Actions | CIイベントでClaudeを使う。使うイベント、Secrets、ワークフローの権限、PR由来入力の扱いを定義する。 | [公式](https://code.claude.com/docs/en/github-actions) |
| Remote Control | 手元で動くセッションを別端末から続ける。作業環境とファイルは元のマシンにある。 | [公式](https://code.claude.com/docs/en/remote-control) |
| Deep Links | リポジトリとプロンプトを指定したリンクからCLIセッションを開く。チームで再現用の入口を用意できる。 | [公式](https://code.claude.com/docs/en/deep-links) |
| Dynamic Workflows | JavaScriptでSubagentの並列処理や段階実行を組む。失敗した項目や中断した項目を識別できる出力にする。 | [公式](https://code.claude.com/docs/en/workflows) |
| Agent Teams | 独立したセッション同士でメッセージとタスク一覧を使って作業する。実験機能で既定はオフ。実装するファイルの担当を分ける。 | [公式](https://code.claude.com/docs/en/agent-teams) |
| Agent View | バックグラウンドを含む複数セッションの状態、入力待ち、進捗を一覧で見る。 | [公式](https://code.claude.com/docs/en/agent-view) |
| Cross-Session Messaging | 別のローカルセッションを見つけて連絡する。OS、CLIバージョン、利用するモデル提供経路の条件がある。 | [公式](https://code.claude.com/docs/en/cross-session-messaging) |
| Scheduled Tasks | `/loop`はローカルセッション内で反復。公式ではv2.1.330以降の反復タスクは作成から30日で期限切れ。耐久性が必要な場合はクラウドまたはDesktopのスケジュールを選ぶ。 | [公式](https://code.claude.com/docs/en/scheduled-tasks) |
| Routines | ローカル端末が停止していても動くクラウドのスケジュールなど。実行元と終了条件を確認する。 | [公式](https://code.claude.com/docs/en/routines) |
| Tasks | セッションやチームで作業項目と依存関係を記録する。利用できるタスク用ツールはセッションの種類で変わる。 | [元のレポート](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/reports/claude-global-vs-project-settings.md#tasks-system) · [公式のチームタスク](https://code.claude.com/docs/en/agent-teams) |
| Goal | `/goal`に完了条件を渡して継続作業する。テスト結果や出力差分など、判定できる条件を書く。 | [公式](https://code.claude.com/docs/en/goal) |
| Voice Dictation | `/voice`で音声をプロンプトへ入力する。OSと音声入力の設定を確認する。 | [公式](https://code.claude.com/docs/en/voice-dictation) |
| Bundled Skills | `/code-review`や`/batch`など、Claude Codeに同梱される手順を使う。 | [公式](https://code.claude.com/docs/en/skills#bundled-skills) |
| Git Worktrees | `--worktree`で並行タスク用の作業ディレクトリを分離する。共有DB、ポート、外部アカウントは個別に管理する。 | [公式](https://code.claude.com/docs/en/worktrees) |

## 天気デモを実ファイルから読む

`/weather-orchestrator`が摂氏・華氏を確認し、`weather-agent`に渡す。Agentの`skills:`で読み込む`weather-fetcher`にはOpen-Meteoから取得する値と単位が書かれている。親側が戻り値を`weather-svg-creator`に渡し、SkillがSVGと結果のMarkdownを出力する。読み込み済みのSkillと、必要な段階で呼ぶSkillの使い分けが見える。[構成図と実装](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/orchestration-workflow/orchestration-workflow.md) · [コマンド](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/.claude/commands/weather-orchestrator.md) · [Agent](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/.claude/agents/weather-agent.md) · [見本の出力](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/orchestration-workflow/output.md)

実装ファイルの`allowedTools`やHookの設定は、移植時に現行のSubagentリファレンスと照合する。プロジェクトのコードレビューへ応用するときは、親が対象差分と検証コマンドを指定し、読み取り専用のSubagentがファイル・問題・再現条件を返す構成から始められる。[Subagentの公式リファレンス](https://code.claude.com/docs/en/sub-agents)
