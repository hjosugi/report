# Tipsと技術レポート

[調査トップ](README.md) · [Claude Code公式のBest practices](https://code.claude.com/docs/en/best-practices)

元READMEの84件を掲載順に調べ、適用例と条件を書いた。数値、料金、機能名には発言時点の条件が含まれる。経験則は比較の出発点とし、実際に使うモデル、プラン、CLIバージョンで確認する。

## Prompting（3件）

1. 修正を依頼したら、差分とテスト結果で動作を説明させる。理解を確認したいときは、変更点について質問を返してもらう。
2. 最初の修正が複雑になったら、判明した制約だけを渡し、再構成した差分と比較する。
3. 再現手順、期待値、実際の結果が揃っていれば、まず原因の調査から任せられる。

[元資料](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/README.md#tips-prompting) · [Anthropic公式](https://code.claude.com/docs/en/best-practices)

## Planning・Specs（7件）

4. 影響範囲が広い変更ではPlan Modeで設計と確認項目を先に整理する。小さい修正は既存の検証で十分な場合がある。
5. 要求が曖昧なら対話で条件を詰め、実装セッションには確定した仕様を渡す。
6. 計画の各段階に完了条件とテストを置く。ユニット、結合、E2Eは変更点に合わせて選ぶ。
7. DBからUIまで通る小さな機能単位で実装すると、層間の認識差を早く見つけやすい。
8. 実装しない別セッションや別モデルに、計画を現行コードと照合させる。
9. 曖昧な要求を減らすため、入力例、例外、受け入れ条件を記録する。
10. UIの方向性など文章だけで判断しづらい箇所は、比較できる試作を作る。試作数は未確定点と時間で決める。

[元資料](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/README.md#tips-planning) · [Common workflows](https://code.claude.com/docs/en/common-workflows)

## Context（5件）

11. 長大なコンテキストで精度が低下するという報告は、モデルとタスクに依存する観察。資料の300〜400kを共通の境界値として扱わない。
12. 30〜60%という運用例は個人の目安。テストの見落としや同じ調査の反復が出たら、使用量と会話の内容を見直す。
13. 失敗した編集や指示から再開するなら`/rewind`で分岐前に戻る。外部の変更は別に確認する。
14. `/compact`には残したい要件、判明した原因、次のテストを指定できる。
15. 調査ログを大量に読む作業はSubagentにまとめ、根拠と結論を返してもらう。

[元資料](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/README.md#tips-context) · [Context Window](https://code.claude.com/docs/en/context-window)

## Session Management（6件）

16. 次の作業との関係で、継続、巻き戻し、新規、要約、Subagentを選ぶ。
17. 独立した課題は新規セッション。同じ変更の文書化なら直前の文脈を使い回せる。
18. 巻き戻す前に分かったことと失敗理由を短い引き継ぎメモにする。
19. `/compact`では作業の流れが続く。`/clear`と手書きの要約を使うと引き継ぐ情報を明示できる。
20. 長時間作業の再開時はRecapで進捗を確認し、テストと差分の状態を照合する。
21. `/rename`で作業名を付け、`/resume`で該当セッションを探す。

[元資料](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/README.md#tips-session) · [Sessions](https://code.claude.com/docs/en/sessions)

## CLAUDE.mdとRules（8件）

22. 公式の目安は1ファイル200行未満。チームの重要なコマンドと規約を優先し、プロジェクトの規模に合わせる。
23. `.claude/rules/`に共通指示を置き、ファイルに依存する規約は`paths`で絞る。
24. 特定のタグで重要度を示す案はコミュニティの工夫。適用範囲の明示には公式のRulesを使える。
25. Monorepoでは共通の`CLAUDE.md`と領域固有の`CLAUDE.md`を階層に置ける。
26. 大きな指示は目的や適用範囲で分け、重複したルールを減らす。
27. 初参加の開発者がテストを再現できるように、セットアップと最短の検証コマンドを書く。
28. 移行中に新旧の実装が併存する場合、現行の採用箇所と移行対象を示す。
29. 権限やコミットのAttributionなど設定で制御できる項目は、対応フィールドで指定する。

[元資料](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/README.md#tips-claudemd) · [Memory](https://code.claude.com/docs/en/memory) · [Settings](https://code.claude.com/docs/en/settings)

## Agents（4件）

30. 汎用的な肩書より、対象機能、許可ツール、期待する出力をSubagentに書く。
31. 調査を切り出すと親のコンテキストを小さく保てる。依頼と戻り値の受け渡しコストも見込む。
32. Agent Teamsとworktreeで並行実装する場合、編集対象と共有リソースの競合を管理する。
33. 実装とレビューを分けて、レビュー側には差分、基準、テスト結果を渡す。同一モデルでも独立した確認ができる。

[元資料](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/README.md#tips-agents) · [Subagents](https://code.claude.com/docs/en/sub-agents) · [Agent Teams](https://code.claude.com/docs/en/agent-teams)

## Commands（3件）

34. 呼び出す作業の入口をカスタムコマンドやSkillで定義し、調査を分離したい部分にSubagentを使う。
35. 繰り返し使う操作はGitで管理できる。新規の手順には補助ファイルを追加できるSkillの形式が使用できる。
36. 定型の指示が繰り返し発生するならSkill化する。実行時にだけ必要な情報は引数で渡す。

[元資料](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/README.md#tips-commands) · [Skills](https://code.claude.com/docs/en/skills)

## Skills（9件）

37. `context: fork`は作業を別コンテキストに移す。必要な前提と入力をSkill側に渡す。
38. Monorepoでは共通Skillとパッケージ固有Skillを分ける。どこで見つかるかはプロジェクトのディレクトリで確認する。
39. 大きな参照資料、例、スクリプトを補助ファイルに置き、必要なときに読むよう案内する。
40. 実際に起きた失敗と判定方法をGotchasとして蓄積する。
41. descriptionに、いつそのSkillを使うかを書く。
42. コードから明らかな事実は簡潔にし、プロジェクト固有の制約を書く。
43. 目的と終了条件を先に示す。順番に意味がある手続きには順序も残す。
44. 安定した定型処理は、検証済みのスクリプトやライブラリを再利用する。
45. 動的コンテキスト読み込みはシェルコマンドを実行する。補助ファイルと同様に出所と実行権限を確認する。

[元資料](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/README.md#tips-skills) · [Skills](https://code.claude.com/docs/en/skills)

## Hooks（5件）

46. 必要な作業の間だけ有効なHookで、編集範囲などの制約を適用できる。
47. `PreToolUse`で利用を確認する場合は観測できるイベントを確かめ、引数に含まれる機密をログに残さない設計にする。
48. `PostToolUse`で整形を起動する。対象ファイルとフォーマッターの失敗時の扱いを決める。
49. 元資料にはモデルで許可判断を補う案がある。実行上の境界には明示した権限と承認を使う。
50. Stop Hookでテスト未実施などを指摘できる。繰り返しを防ぐため、通知条件と停止条件を決める。

[元資料](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/README.md#tips-hooks) · [Hooks](https://code.claude.com/docs/en/hooks)

## Workflows（5件）

51. モデル、コンテキスト、利用量、設定の確認先を覚える。課金機能は契約の用語とCLIで表示される項目を照合する。
52. 詳しい説明が必要ならOutput Styleを見直す。常時詳しくする場合は出力量との兼ね合いがある。
53. 難しい判断にはモデルが対応するEffort指定を使う。キーワードや対応値はモデル構成の資料を確認する。
54. `/focus`はCLIのFullscreen renderingで表示を簡略化する。検証結果やエラーの確認にはツールの詳細画面やログも使う。
55. Effortは作業に合わせて変える。元資料の例に挙がったモデルでの設定値が他モデルにも適用されるとは限らない。

[元資料](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/README.md#tips-workflows) · [Model configuration](https://code.claude.com/docs/en/model-config) · [Commands](https://code.claude.com/docs/en/commands)

## Advanced Workflows（9件）

56. 複数段の構成は図にする。GitHubの文書ならMermaidで経路と責務を確認できる。
57. `/loop`はセッション内、Routinesはクラウドでの実行。ローカルの反復はv2.1.330以降で30日の期限がある。
58. 反復処理は終了条件、評価手段、回数上限を先に決める。Ralphの事例は条件設定を学ぶ資料になる。
59. Permission Rulesで範囲を限定する。広いワイルドカードは実行可能範囲を確認して使う。
60. Sandboxでファイルとネットワークの範囲を絞る。元資料のプロンプト削減率は特定の運用条件での結果。
61. 登録や購入など重要なユーザー操作は、状態変化を検証できるテスト手順にする。
62. Auto Modeの判定範囲と組織設定を確認し、権限の異なる環境で挙動を検証する。
63. 頻繁な許可確認は履歴から候補を見つけ、コマンドと対象パスを確認して絞る。元資料の支援Skillを使う場合は入手元を確認する。
64. E2E、差分確認、PRの準備はSkillでつなげられる。外部への書き込みは実行内容と承認設定を確認する。

[元資料](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/README.md#tips-workflows-advanced) · [Permissions](https://code.claude.com/docs/en/permissions) · [Scheduled tasks](https://code.claude.com/docs/en/scheduled-tasks)

## Git・PR（5件）

65. レビューできる単位にPRを保つ。元資料の行数は作業例で、目標値は差分の種類で変わる。
66. Squash Mergeは機能単位の履歴を残せる。チームの履歴方針に従う。
67. 変更単位でコミットする。固定時刻よりも検証できたまとまりを基準にする。
68. 繰り返す指摘はLintやテストの候補にする。GitHubでの処理には利用できる連携の条件がある。
69. `/code-review`には対象の差分を渡し、再現条件のある指摘を優先する。

[元資料](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/README.md#tips-git-pr) · [ローカルレビュー](https://code.claude.com/docs/en/code-review-local)

## Debugging（6件）

70. UI不具合はスクリーンショット、再現手順、期待値をセットで渡す。
71. 操作にはClaude in ChromeやPlaywright MCP、ブラウザ内部の状態にはChrome DevTools MCPを使い分ける。
72. サーバーのログを読む場合は、対象プロセス、観測範囲、停止方法を指定する。
73. インストールや設定の調査は`/doctor`を使い、判明したエラーを環境と照らし合わせる。
74. CodexなどにQAを依頼する場合は同じ差分、受け入れ条件、テスト結果を使う。
75. コードの探索はファイル名・文字列検索から始められる。検索基盤を採用する場合は更新遅延、権限、検索品質を比較する。

[元資料](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/README.md#tips-debugging) · [CLI reference](https://code.claude.com/docs/en/cli-reference) · [Playwright MCP](https://github.com/microsoft/playwright-mcp) · [Chrome DevTools MCP](https://github.com/ChromeDevTools/chrome-devtools-mcp)

## Utilities（5件）

76. iTerm2、Ghostty、tmux、IDEは作業環境とセッション管理に合わせて選ぶ。
77. `/voice`などの音声入力では、専門用語やファイル名の文字起こしを確認する。元資料の生産性倍率は発言者の体験。
78. Hookで完了や許可待ちを通知できる。複数セッションを動かす場合は通知先と所有者が分かるようにする。
79. Status Lineでコンテキストや作業位置を見えるようにする。必要な情報だけを表示する。
80. Plans DirectoryやSpinner Verbsは利用中のSettingsリファレンスで対応を確認する。

[元資料](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/README.md#tips-utilities) · [Status Line](https://code.claude.com/docs/en/statusline)

## Daily（2件）

81. 新版は動作確認してからチームへ展開する。毎日更新は元資料の運用例。
82. 更新前にChangelogで破壊的な変更、プレビュー機能、設定変更を確認する。

[元資料](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/README.md#tips-daily) · [公式Changelog](https://github.com/anthropics/claude-code/blob/main/CHANGELOG.md)

## Usage・Limits（2件）

83. 利用制限に達したらアカウントのUsageを確認する。無料リセットは提供される場合に限って利用できる。
84. 月次APIクレジット、Claude Codeの利用枠、追加利用の課金は適用先が異なる。元資料の金額は契約時に最新のBilling画面で確認する。

[元資料](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/README.md#tips-usage) · [Claude Codeの費用管理](https://code.claude.com/docs/en/costs)

## 元リポジトリの技術レポート

| レポート | 調査結果 |
| --- | --- |
| [Agent SDK vs CLI](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/reports/claude-agent-sdk-vs-cli-system-prompts.md) | 同じモデルでもシステム指示、利用可能ツール、設定、会話が違えば結果が変わる。検証には期待する出力や実行結果を決める。[Agent SDK公式](https://code.claude.com/docs/en/agent-sdk/overview) |
| [Browser Automation MCP](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/reports/claude-in-chrome-v-chrome-devtools-mcp.md) | Chrome拡張、DevTools、Playwrightは接続方法と強みが異なる。操作、診断、再現可能なE2Eのどれが要るかで選ぶ。 |
| [Global vs Project Settings](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/reports/claude-global-vs-project-settings.md) | 個人全体、チーム共有、プロジェクト内の個人設定を分ける。値の適用順や管理者設定は[公式Settings](https://code.claude.com/docs/en/settings)を使う。 |
| [Skills in Monorepos](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/reports/claude-skills-for-larger-mono-repos.md) | ルートと対象ディレクトリにSkillを配置できる。発見時点と名前競合は実際の作業ディレクトリで確かめる。 |
| [Agent Memory](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/reports/claude-agent-memory.md) | サブエージェントの記憶には保存スコープがある。Git管理する共有メモには再利用可能な事実を残す。 |
| [Advanced Tool Use](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/reports/claude-advanced-tool-use.md) | [Claude APIのTool Search](https://platform.claude.com/docs/en/agents-and-tools/tool-use/tool-search-tool)は使うツールを見つける。[Programmatic Tool Calling](https://platform.claude.com/docs/en/agents-and-tools/tool-use/programmatic-tool-calling)は実行環境で複数呼び出しを処理できる。CLIやMCPゲートウェイのCode Modeとは設定場所が異なる。 |
| [Usage and Rate Limits](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/reports/claude-usage-and-rate-limits.md) | 利用枠、追加課金、APIクレジットの時点情報をまとめたもの。契約ごとの現行Billingが適用される。 |
| [Agents vs Commands vs Skills](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/reports/claude-agent-command-skill.md) | 作業の入口はコマンドやSkill、別コンテキストはAgent、再利用手順はSkillという分担。現行のCustom commandsとSkillsの互換性は公式資料を参照する。 |
| [LLM Degradation](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/reports/llm-day-to-day-degradation.md) | インフラの障害事例や推論の変動要因を紹介する。自分の運用ではモデル、バージョン、入力、ツール結果を記録して比較する。 |
| [Why Harness Is Important](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/reports/why-harness-is-important.md) | 周辺のツール・コンテキスト・権限・復旧機能が実行結果に影響する。モデル比較では環境を揃える。 |
| [Spinner Verbs and Tips](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/reports/claude-spinner-verbs-and-tips.md) | 起動中の表示語やTipsの設定は操作体験の調整に使う。停止やエラーを確認する場合は状態表示とログを見る。 |
| [Learning Journey](https://github.com/shanraisshan/claude-code-best-practice/blob/4105629a71ea9e2c6e6b110a6274c021e0e783a5/reports/learning-journey-weather-reporter-redesign.md) | 天気デモを題材にAgent、Skill、Context、指示、ワークフローを順に教える発表資料の設計。実装は[機能編](01-claude-code.md)から追える。 |
