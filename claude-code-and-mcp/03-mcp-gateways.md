# Cloudflare MCP PortalとExecutor

[調査トップ](README.md) · [MCP Authorization仕様](https://modelcontextprotocol.io/specification/2026-07-28/basic/authorization)

## 機能比較

| 比較項目 | Cloudflare MCP Portal | Executor |
| --- | --- | --- |
| 主な役割 | Cloudflare Access配下の入口から承認済みのMCPサーバーをまとめて公開 | 外部サービスをappのツールに変換し、接続アカウントと実行をまとめて提供 |
| 上流の種類 | リモートMCP。上流はStreamable HTTPまたは従来のSSE。stdio専用サーバーはHTTP化が必要 | MCP、OpenAPI、GraphQLの取り込み、TypeScriptで書く独自app |
| クライアント側の入口 | 自分のドメインの`https://<subdomain>.<domain>/mcp` | Hostedの`https://mcp.executor.sh/mcp`、Self-hostの`<origin>/mcp`、Localの既定`http://127.0.0.1:4312/mcp`、CLI経由のstdio |
| 認証 | AccessのIdP・managed OAuth。M2MにはAccess service token。OAuth上流には利用者ごとの認可または登録時の資格情報を設定 | ExecutorへのOAuthやトークン、appで使う外部アカウントを別々に管理。scoped connectionで利用範囲を絞れる |
| ツールの公開範囲 | ポータルと登録サーバーのAccessポリシー、個別ツール・プロンプトの公開設定 | app、組織、接続スコープ、appが使うaccountで範囲を限定 |
| 実行時の承認 | ポータルとサーバーのアクセス制御が中心。ポータルを経由する上流サーバーではAccessのIndependent MFA、目的入力、Temporary authenticationの適用に制約がある | ツール実装が入力に応じて承認を求められる。Browser、Native、Model、Automaticで表示・判定の経路が変わる |
| 多数のツールを使う場合 | Code Modeを有効にすると上流ツールを検索・実行の2ツールに集約。動的Workerで処理 | 固定のMCPインターフェースからappのツールを発見。直接呼び出す`call`と、処理をつなぐ`execute`がある |
| ログ・データの取り扱い | Accessの呼び出しログ。Gateway経由でHTTPログや対応DLP。契約に応じてLogpush | アクティビティとツール呼び出しログ、承認管理。Self-hostでのログ・バックアップ・鍵管理は運用側で設定 |
| 配置 | Cloudflareのマネージド機能 | Hosted、Local、Self-host。公開リポジトリのライセンスはMIT |
| 価格の確認先 | GAは全Cloudflare顧客向け。Zero TrustプランとGateway・ログなど関連機能の条件は別途確認 | Hosted価格表ではFreeは3人まで、Teamは月額15米ドル/人。運用費は配置方式で変わる |

出典 [Cloudflare公式ガイド](https://developers.cloudflare.com/cloudflare-one/access-controls/ai-controls/mcp-portals/) · [Cloudflare GA](https://developers.cloudflare.com/changelog/post/2026-09-24-mcp-portals-ga/) · [Zero Trust価格](https://www.cloudflare.com/plans/zero-trust-services/) · [Executor Docs](https://executor.sh/docs) · [Executor MCP](https://executor.sh/docs/mcp) · [Executor価格](https://executor.sh/pricing) · [Executorソースとライセンス](https://github.com/UsefulSoftwareCo/executor)

## Cloudflare MCP Portal

画像にある入口に相当するのはCloudflare OneのMCP server portal。公式Changelogでは2026-09-24に一般提供。2025年のOpen Beta記事から設定が変わっているため、実際の導入は現行ガイドを参照する。[GA告知](https://developers.cloudflare.com/changelog/post/2026-09-24-mcp-portals-ga/) · [現行の公式ガイド](https://developers.cloudflare.com/cloudflare-one/access-controls/ai-controls/mcp-portals/)

```mermaid
flowchart TD
  client["リモートMCPクライアント"] --> access["Cloudflare Access認証"]
  access --> portal["ポータルのツール制御"]
  portal --> github["GitHub MCP"]
  portal --> docs["自作MCP"]
  portal --> gateway["Cloudflare Gateway"]
  gateway --> private["プライベートMCP"]
```

- **ポータル認証と上流認可を別々に確認する。** MCPクライアントはAccessで認証。上流OAuthの`Require user auth`は既定で有効で、ユーザー自身の資格情報を使う。無効にすると登録時の管理者資格情報を共有する。サービス用の接続では、ポータルと対象上流の両方にService Authポリシーが必要で、上流のper-user OAuthは使えない。[公式ガイド](https://developers.cloudflare.com/cloudflare-one/access-controls/ai-controls/mcp-portals/#create-a-portal) · [サービス・トークン](https://developers.cloudflare.com/cloudflare-one/access-controls/ai-controls/mcp-portals/#connect-with-a-service-token)
- **既定で全ツール・プロンプトが公開される。** ツールの個別無効化か許可リストを使う。APIで`default_disabled: true`を設定し、許可するツールとプロンプトを明示できる。`servers`更新は配列全体の置換で、既存マッピングも保持して送る必要がある。[ツールとプロンプトの管理](https://developers.cloudflare.com/cloudflare-one/access-controls/ai-controls/mcp-portals/#manage-tools-and-prompts)
- **上流にもアクセス制御を置く。** サーバーをポータルから隠した場合も、直接URLでの認可は上流の設定に従う。GitHubの読み取り専用設定はツールの公開範囲に効くため、資格情報自体も必要なリポジトリの読み取り権限に絞る。[サーバー登録](https://developers.cloudflare.com/cloudflare-one/access-controls/ai-controls/mcp-portals/#add-an-mcp-server) · [GitHub MCPの構成](https://github.com/github/github-mcp-server/blob/main/docs/server-configuration.md)
- **Private MCPには経路が要る。** Cloudflare Tunnelなどでプライベート経路を作り、登録サーバー単位でGateway routingを設定する。公式ガイドでは上流OAuthのauthorization/tokenエンドポイントは公開到達可能である必要がある。Gateway経由ではSSE専用上流に制約がある。[Private MCP](https://developers.cloudflare.com/cloudflare-one/access-controls/ai-controls/mcp-portals/#connect-a-private-mcp-server) · [Gateway routing](https://developers.cloudflare.com/cloudflare-one/access-controls/ai-controls/mcp-portals/#route-portal-traffic-through-gateway)
- **コード実行と認可を分けて考える。** CloudflareのCode Modeは検索・実行の2ツールにまとめ、JavaScriptを隔離されたDynamic Workerで実行する。ポータル管理者が`off`、`opt_in`、`default_on`、`enforced`を指定できる。上流に独自のCode Modeがある場合は組み合わせの制約を確認する。[Code Mode](https://developers.cloudflare.com/cloudflare-one/access-controls/ai-controls/mcp-portals/#code-mode)
- **ログで誰の何が動いたか追う。** ポータル・サーバーのログでは時刻、状態、サーバー、Capability、所要時間を確認できる。Gateway routingを併用するとHTTPログや対応DLPを利用できる。Logpushは対応プランの確認が必要。[ポータルログ](https://developers.cloudflare.com/cloudflare-one/access-controls/ai-controls/mcp-portals/#view-portal-logs) · [Gateway routing](https://developers.cloudflare.com/cloudflare-one/access-controls/ai-controls/mcp-portals/#route-portal-traffic-through-gateway)

## Executor

Executorの`app`は、APIやMCPなどのデータソースをツールとして提供するTypeScriptプログラム。外部サービスのAPIキーやOAuth認可は`account`として保存し、必要とするappに関連付ける。ツールのコードがサービスにアクセスするときに資格情報を扱う。agentからは接続スコープで許可されたツールだけを利用できる。[概要](https://executor.sh/docs) · [取り込み](https://executor.sh/docs/build/import) · [接続スコープ](https://executor.sh/docs/mcp/scoped-connections) · [資格情報](https://executor.sh/docs/security/credentials)

1. **接続する。** HostedのMCP接続先は`https://mcp.executor.sh/mcp`。ダッシュボードは`app.executor.sh`。LocalのHTTPやCLIのstdioも選べる。[MCPエンドポイント](https://executor.sh/docs/mcp)
2. **ツールを探して実行する。** 現行ドキュメントのMCP面は`skills`、`search`、`describe`、`call`、`execute`と、Nativeを除く`resume`。1件取得なら`call`、複数取得から絞り込んだデータを返すなら`execute`が使える。[MCPエンドポイント](https://executor.sh/docs/mcp) · [Code mode](https://executor.sh/docs/reference/skills/code-mode)
3. **承認の経路を選ぶ。** Browserは資格情報の所有者がログインした画面で確認する。NativeはクライアントのMCP elicitationなどに依存し、`call`と`execute`で扱いが異なる。Modelはクライアントを経由して回答する。AutomaticはExecutorの追加承認を自動で通す。OAuth時は接続同意画面で選び、既存のGrantはURLパラメータの変更だけでは切り替わらない。[承認モード](https://executor.sh/docs/mcp/approval-modes)
4. **途中停止の結果を見て再開する。** 承認待ちまでに一部呼び出しが済んでいる場合は、元のプログラムの再実行で重複が起き得る。対応するモードでは返された`requestId`で`resume`する。書き込みを含むツールは重複実行を判定できる設計にする。[Code modeの再開](https://executor.sh/docs/reference/skills/code-mode)
5. **配置と保守を決める。** Self-hostの公式手順はDockerと永続ボリュームを使い、埋め込みPGliteを同梱する。現行案内ではデータボリュームごとに1レプリカ。CLI・Self-hostの配布系列にはbetaがあるため、運用時は確認したバージョンを記録する。[Self-host](https://executor.sh/docs/run/self-host) · [Changelog](https://executor.sh/docs/changelog)

## 画像にあるクライアントの接続条件

| クライアント | 確認できた条件 |
| --- | --- |
| Claude Desktop | Cloudflareは公式接続手順を掲載。ポータルのAllowed redirect URIsにClaudeのコールバックを登録する。通信元はAnthropic側のクラウドインフラ。 |
| Claude Code | 公式はリモートHTTPのMCP登録と、`/mcp`でのOAuth操作を案内する。ポータル個別のOAuth設定と利用端末のブラウザを確認する。ExecutorもClaude Code接続手順を公開。 |
| ChatGPT | OpenAIの現行HelpはカスタムMCP接続とfull MCP supportをChatGPT WebのBusiness・Enterprise/Edu向けと案内。作成・公開権限はプランとワークスペースに依存する。画像に描かれた構成がユーザーのプランで利用可能かは、設定画面と現行Helpで判断する。 |
| GitHub MCP | GitHubはマネージドのリモートHTTP版とローカル実行版を公開。Cloudflareに追加する場合はHTTP版か、HTTPで配信した自前版を用いる。OAuthの互換性と対象の権限は個別に確認する。 |

出典 [Cloudflareのクライアント接続](https://developers.cloudflare.com/cloudflare-one/access-controls/ai-controls/mcp-portals/#connect-to-a-portal) · [Claude Code MCP](https://code.claude.com/docs/en/mcp) · [Executor MCP](https://executor.sh/docs/mcp) · [OpenAI Help](https://help.openai.com/en/articles/12584461-connecting-custom-mcp-servers-in-chatgpt) · [GitHub MCP](https://github.com/github/github-mcp-server#remote-github-mcp-server)

## 読み取りから試す場合の検証項目

| 確認 | 結果の見方 |
| --- | --- |
| 公開情報を検索し、指定リポジトリのREADMEを取得 | 認証後に、公開を許可した読み取りツールだけで処理が完了する |
| 利用者の異なる2アカウントで接続 | ポータルまたはappが同じでも、認可されていない上流データは返らない |
| 書き込みツールを公開範囲から外す | 検索・発見できず、既知のツール名でも呼べない |
| 上流認可を失効させる | 認可エラーと、再認証後の復旧を確認できる |
| Executorで承認対象のツールをテスト用appに用意し、拒否する | 未実行で終了し、承認状態と操作履歴を確認できる |
| 一時障害後に読み取りを再試行 | どの上流が失敗したかを確認でき、成功分との区別がつく |

社内ですでに各システムがMCPを提供し、SSOと監査を共通化したいならCloudflare MCP Portalが構成に合う。外部APIを一つのappに組み合わせ、入力ごとに承認を求める処理を作りたいならExecutorが合う。単一リポジトリへの読み取りだけなら、対応クライアントとGitHub MCPを直接つないで比較の基準にできる。本文の接続と検証は公式資料から組み立てた手順であり、実環境での試験は未実施。
