# t8y2はどのOSSに何を貢献したか

調査日　2026年11月28日（日本時間）

DBクライアント「DBX」の開発者t8y2は、アプリで使う部品の開発にも関わっている。たとえばMySQLの認証では、プロトコルを扱うライブラリと実際に接続するドライバーの両方に変更を提出した。デスクトップ分野では、ダウンロード済みの更新をアプリ再起動後に復元・検証する機能がTauriの公式プラグインに入った。[MySQLプロトコルのPR](https://github.com/blackbeam/rust_mysql_common/pull/186)・[非同期ドライバーのPR](https://github.com/blackbeam/mysql_async/pull/397)・[Tauri公式変更履歴](https://tauri.app/release/updater/all-versions/)

**プロフィールの「Contributing to」に挙げた9プロジェクトすべてで、本人が提出し、マージされたPRを確認できた。** さらにGitHub全体の公開PRを調べると、Scoop、Homebrew、MongoDBのRustドライバーなど、掲載外の16リポジトリにも提出実績があった。[調査時のプロフィール](https://github.com/t8y2/t8y2/blob/ab98cd08e21e1aa986a53ebd9bba41000a617495/README.md)・[公開PRの検索結果](https://github.com/search?q=is%3Apr+is%3Apublic+author%3At8y2+-user%3At8y2+-org%3Avivaui+created%3A%3C%3D2026-11-28&type=pullrequests)

| 本人がPRを提出した範囲 | リポジトリ数 | PR数 | マージ済み | オープン | 未マージで終了 |
|---|---:|---:|---:|---:|---:|
| プロフィールの「Contributing to」 | 9 | 17 | 12 | 3 | 2 |
| 上記以外の外部リポジトリ | 16 | 25 | 8 | 7 | 10 |
| 合計（本人名義とVivaの組織を除く） | **25** | **42** | **20** | **10** | **12** |

## プロフィールに載っている9プロジェクト

| プロジェクト | 何を変えたか | 本人のPRと確認時の状態 |
|---|---|---|
| [Tauri Plugins](https://github.com/tauri-apps/plugins-workspace) | 自動更新プラグインに、保存した更新情報から処理を再開するRust APIと、パッケージの署名を検証するAPIを追加。公式の2.14.0変更履歴に掲載された。 | マージ済み [#3640](https://github.com/tauri-apps/plugins-workspace/pull/3640) |
| [mysql_async](https://github.com/blackbeam/mysql_async) | TokioベースのMySQLドライバー。接続時とユーザー切替時の認証処理を共通化し、`sha256_password`に対応。別のPRではDBXで使っていたzipgのTLS互換性修正を上流に提出した。 | マージ済み [認証 #397](https://github.com/blackbeam/mysql_async/pull/397)・[TLS #409](https://github.com/blackbeam/mysql_async/pull/409) |
| [rust_mysql_common](https://github.com/blackbeam/rust_mysql_common) | MySQLの通信プロトコルを扱う共通ライブラリ。`sha256_password`の実装を追加。互換DBが列メタデータのcatalog欄に標準的な`def`以外を返した場合にも、結果を読めるようにした。 | マージ済み [認証 #186](https://github.com/blackbeam/rust_mysql_common/pull/186)・[列メタデータ #195](https://github.com/blackbeam/rust_mysql_common/pull/195) |
| [russh](https://github.com/Eugeny/russh) | RustのSSHライブラリ。WindowsのSSH認証エージェントPageantとの接続で、ユーザー名末尾に余分なNUL文字がある場合や、取得した名前が空の場合の処理を修正。 | マージ済み [ユーザー名処理 #779](https://github.com/Eugeny/russh/pull/779)。未マージで終了 [Windowsの文字列処理 #781](https://github.com/Eugeny/russh/pull/781) |
| [tiberius](https://github.com/tiberius-rs/tiberius) | RustのSQL Serverドライバー。古いコードページCP437・CP850の読み書きに対応。符号化が壊れた文字列を含む行でも、利用者が明示的に選べば置換文字で読み続けられる設定を追加した。 | マージ済み [CP437・CP850 #452](https://github.com/tiberius-rs/tiberius/pull/452)・[コードページの復号 #453](https://github.com/tiberius-rs/tiberius/pull/453)。未マージで終了 [UTF-16の提案 #426](https://github.com/tiberius-rs/tiberius/pull/426) |
| [Apache DataFusion SQL Parser](https://github.com/apache/datafusion-sqlparser-rs) | 複数のSQL方言を扱うRustパーサー。SQL Serverの`CREATE PROC`と`CREATE OR ALTER PROC`を解析できるようにした。DuckDBやほかのT-SQL構文についても個別に提案した。 | マージ済み [PROCの省略形 #2448](https://github.com/apache/datafusion-sqlparser-rs/pull/2448)。オープン [ALTER TABLEでの複数列追加 #2449](https://github.com/apache/datafusion-sqlparser-rs/pull/2449)・[DuckDBのSUMMARIZE #2450](https://github.com/apache/datafusion-sqlparser-rs/pull/2450)・[カーソル指定 #2451](https://github.com/apache/datafusion-sqlparser-rs/pull/2451) |
| [awesome-rust](https://github.com/rust-unofficial/awesome-rust) | Rustで開発されたツールの一覧にDBXを追加。 | マージ済み [#2451](https://github.com/rust-unofficial/awesome-rust/pull/2451) |
| [soybean-admin](https://github.com/soybeanjs/soybean-admin) | Vue製管理画面テンプレート。ヘッダーの全体検索ボタンをテーマ設定で表示・非表示にできるようにし、設定画面と翻訳も更新した。 | マージ済み [#750](https://github.com/soybeanjs/soybean-admin/pull/750) |
| [Horizon](https://github.com/Thysrael/Horizon) | AIニュース要約サービス。日次要約のGitHub Actionsを更新し、構成ファイルと中英両方のREADMEをDocker Compose V2の記法にそろえた。 | マージ済み [#66](https://github.com/Thysrael/Horizon/pull/66) |

## 利用者の問題と上流の変更をつなぐ4例

### MySQLの認証はなぜ2件のPRになったのか

`rust_mysql_common`はサーバーからの認証要求にどう応答するかを担当し、`mysql_async`は接続のどの段階でその処理を呼ぶかを担当する。共通層の変更は7月20日にマージされ、v0.38.0のリリースノートにt8y2の名前が載った。ドライバー側はその仕組みを初回接続と接続中のユーザー切替に組み込み、8月8日にマージされた。[共通層のv0.38.0](https://github.com/blackbeam/rust_mysql_common/releases/tag/v0.38.0)・[ドライバー側の変更と試験内容](https://github.com/blackbeam/mysql_async/pull/397)

### SQL ServerのUTF-16対応は誰の変更で出荷されたか

不正なUTF-16を含む1行で結果の読み取りが止まる問題に対し、t8y2は置換文字で読み進める案を提出した。本人のPRは未マージで終了したが、保守担当者が別のPRで明示的に有効化できる設定を実装し、v0.13.0で出荷したと報告している。t8y2は別のIssueで、DBXのSQL Server利用例を使った検証や継続保守への参加も申し出た。[本人のPRと終了理由](https://github.com/tiberius-rs/tiberius/pull/426#issuecomment-5806582063)・[採用された別の実装](https://github.com/tiberius-rs/tiberius/pull/451)・[保守参加の申し出](https://github.com/tiberius-rs/tiberius/issues/427)

### DBXの接続エラーをMongoDBのRustドライバーまで追った例

利用者はMongoDB 7.0.14に接続する際、X.509 v1のクライアント証明書で接続開始前に失敗すると報告した。t8y2は原因を上流ドライバーの証明書読み込み処理に絞り込み、証明書と秘密鍵が一致するかを確認しながら旧形式を読み込む変更を提出した。調査時点で上流PRはオープンだった。[DBXでの利用者報告](https://github.com/t8y2/dbx/issues/8741)・[MongoDB公式RustドライバーへのPR](https://github.com/mongodb/mongo-rust-driver/pull/1807)

### Scoopでは新規登録後の更新不具合まで直している

Windows向けのScoop ExtrasにはDBXとMottyの両方が入った。DBXではベータ版を安定版に昇格した際のバージョン検出を修正し、配布タグの移動で404になったダウンロードURLも更新した。Mottyの初回登録はv0.3.2で、更新時に利用者のデータを引き継ぐポータブル版の設定を含む。[DBXのバージョン検出](https://github.com/ScoopInstaller/Extras/pull/19211)・[配布URLの修正](https://github.com/ScoopInstaller/Extras/pull/19216)・[Mottyの登録](https://github.com/ScoopInstaller/Extras/pull/19244)

## 本人が開発している5プロジェクト

プロフィールの「Building」に挙がっている5件。スター数は調査時に取得したGitHubの値。公開版と本人が実際に変更した箇所をそれぞれ記載した。

| プロジェクト | 何に使うか | 本人の作業例・公開版 | スター |
|---|---|---|---:|
| [DBX](https://github.com/t8y2/dbx) | Rust・Tauri 2・Vue 3のDBクライアント。公式説明では100種類以上のDBに対応し、デスクトップ、CLI、Dockerで利用できる。 | SQLエディターで文字列を書き換えた後に古いエラー強調が残る問題を修正。[コミット](https://github.com/t8y2/dbx/commit/a67eb717975460d48e40f8c599a257af3f77fdfe)・[v0.6.76](https://github.com/t8y2/dbx/releases/tag/v0.6.76) | 31,753 |
| [Motty](https://github.com/t8y2/motty) | GoとVivaで作ったリモート接続クライアント。SSH端末、SFTP、ポート転送、VNC・RDPを一つのウィンドウで使える。 | クイックコマンド欄の高さをドラッグで調整できるようにした。同じ版にはRDPで手元のマイク入力を転送する機能も入った。[コミット](https://github.com/t8y2/motty/commit/ebb4669f83526cd6dd22f9d707fc471a94d5e700)・[v0.4.42](https://github.com/t8y2/motty/releases/tag/v0.4.42) | 2,353 |
| [Viva](https://github.com/vivaui/viva) | MottyのUIを支えるGo向けフレームワーク。macOSではMetal、WindowsではDirect3D 11、LinuxではVulkanを使う。 | t8y2が公開したv0.6.10にはクロスプラットフォームのマイク入力などが入った。[リリース](https://github.com/vivaui/viva/releases/tag/v0.6.10)・[Motty側の依存定義](https://github.com/t8y2/motty/blob/v0.4.42/go.mod) | 460 |
| [UniHub](https://github.com/t8y2/unihub) | ElectronとVueのデスクトップツール集。プラグインを追加してポート管理やカラーピッカーなどを使える。 | プラグイン読み込みとテーマ管理を改善。[コミット](https://github.com/t8y2/unihub/commit/d00d0bb0d037ff0744935b39067bf0d0fd39d3e8)・[v1.4.0](https://github.com/t8y2/unihub/releases/tag/v1.4.0) | 265 |
| [PolarisDesk](https://github.com/t8y2/PolarisDesk) | ElectronとVueのデスクトップAIアシスタント。OpenAI、Anthropic、Ollamaなどのモデル提供元を切り替えられる。 | 応答を待つ間の表示コンポーネントを実装。GitHub Releasesで確認できた公開版はベータ版。[コミット](https://github.com/t8y2/PolarisDesk/commit/3551cd8d40a284104699741931c1c0e6deec7b08)・[v1.0.0-beta.1](https://github.com/t8y2/PolarisDesk/releases/tag/v1.0.0-beta.1) | 69 |

DBXの公開版が実際に使う依存関係も確認できる。v0.6.76の構成では、`mysql_async`はt8y2のフォークの特定コミット、`tiberius`はリポジトリに同梱した版を参照する。SQL解析用のクレートは`sqlparser`のバージョンを指定している。特定の上流PRがDBXの配布版に含まれるかは、この依存関係と変更履歴までたどる必要がある。[DBXのCargo.toml](https://github.com/t8y2/dbx/blob/v0.6.76/Cargo.toml)・[SQL解析部分のCargo.toml](https://github.com/t8y2/dbx/blob/v0.6.76/crates/dbx-sql-core/Cargo.toml)

## プロフィール掲載外でPRを確認した16リポジトリ

| プロジェクト | 提出した変更 | 本人のPRと確認時の状態 |
|---|---|---|
| [golang/crypto](https://github.com/golang/crypto) | SSHの多要素認証で、最初の認証の部分成功を受け取り、次の認証方式に進むための修正を提案。Go本体側にも現象を報告した。 | オープン [#386](https://github.com/golang/crypto/pull/386)。関連する[GoのIssue #83301](https://github.com/golang/go/issues/83301) |
| [mongodb/mongo-rust-driver](https://github.com/mongodb/mongo-rust-driver) | X.509 v1クライアント証明書の読み込みに対応する提案。 | オープン [#1807](https://github.com/mongodb/mongo-rust-driver/pull/1807) |
| [rust-postgres/rust-postgres](https://github.com/rust-postgres/rust-postgres) | 取得結果が0行でも列の名前や型を参照できるAPIを提案。元の実装とテストをzipgに帰属させ、追加のテストを添えて提出した。 | オープン [#1386](https://github.com/rust-postgres/rust-postgres/pull/1386) |
| [tauri-apps/wry](https://github.com/tauri-apps/wry) | WindowsでWebView2のプロセス異常をWebViewごとにアプリが検知できるようにする提案。 | オープン [#1862](https://github.com/tauri-apps/wry/pull/1862) |
| [cordiverse/cordis](https://github.com/cordiverse/cordis) | 公開パッケージにエクスポート対象のソースを含める修正と、設定ファイルへの書き込みを順番に処理する修正を提出。 | 未マージで終了 [#46](https://github.com/cordiverse/cordis/pull/46)・[#47](https://github.com/cordiverse/cordis/pull/47) |
| [ScoopInstaller/Extras](https://github.com/ScoopInstaller/Extras) | Windows向けにDBXとMottyを登録。DBXのバージョン検出と配布URLも修正した。 | マージ済み [DBX登録 #17914](https://github.com/ScoopInstaller/Extras/pull/17914)・[検出 #19211](https://github.com/ScoopInstaller/Extras/pull/19211)・[URL #19216](https://github.com/ScoopInstaller/Extras/pull/19216)・[Motty登録 #19244](https://github.com/ScoopInstaller/Extras/pull/19244) |
| [Homebrew/homebrew-core](https://github.com/Homebrew/homebrew-core) | DBXのCLIをHomebrewのformulaに追加。更新検出についても個別に提案した。 | マージ済み [CLI登録 #287799](https://github.com/Homebrew/homebrew-core/pull/287799)。未マージで終了 [更新検出 #290264](https://github.com/Homebrew/homebrew-core/pull/290264) |
| [Homebrew/homebrew-cask](https://github.com/Homebrew/homebrew-cask) | DBXのデスクトップ版をHomebrew Caskに登録。 | マージ済み [#266900](https://github.com/Homebrew/homebrew-cask/pull/266900)。未マージで終了 [#266849](https://github.com/Homebrew/homebrew-cask/pull/266849) |
| [1Panel-dev/appstore](https://github.com/1Panel-dev/appstore) | サーバー管理ツール1PanelのアプリストアにDBXを登録。v0.5.57を追加するPRが採用された。 | マージ済み [#8593](https://github.com/1Panel-dev/appstore/pull/8593)。未マージで終了 [#7782](https://github.com/1Panel-dev/appstore/pull/7782)・[#8587](https://github.com/1Panel-dev/appstore/pull/8587) |
| [okxlin/appstore](https://github.com/okxlin/appstore) | コミュニティ運営のアプリストアにDBXのコンテナ構成を追加。 | マージ済み [#3945](https://github.com/okxlin/appstore/pull/3945) |
| [vuejs/awesome-vue](https://github.com/vuejs/awesome-vue) | Vueを利用するOSSの一覧にDBXの掲載を提案。 | オープン [#4552](https://github.com/vuejs/awesome-vue/pull/4552) |
| [hashgraph-online/awesome-ai-plugins](https://github.com/hashgraph-online/awesome-ai-plugins) | AIツールとプラグインの一覧にDBXの掲載を提案。 | オープン [#307](https://github.com/hashgraph-online/awesome-ai-plugins/pull/307) |
| [mgramin/awesome-db-tools](https://github.com/mgramin/awesome-db-tools) | データベースツール一覧のGUI部門にDBXの掲載を提案。 | オープン [#527](https://github.com/mgramin/awesome-db-tools/pull/527) |
| [punkpeye/awesome-mcp-servers](https://github.com/punkpeye/awesome-mcp-servers) | MCPサーバー一覧にDBXの掲載を提案。 | 未マージで終了 [#6421](https://github.com/punkpeye/awesome-mcp-servers/pull/6421) |
| [tauri-apps/awesome-tauri](https://github.com/tauri-apps/awesome-tauri) | Tauri製アプリの一覧にDBXの掲載を提案。 | 未マージで終了 [#689](https://github.com/tauri-apps/awesome-tauri/pull/689)・[#708](https://github.com/tauri-apps/awesome-tauri/pull/708) |
| [ydf0509/funboost](https://github.com/ydf0509/funboost) | READMEの英語版を整え、中国語版を別ファイルにする変更を提出。 | 未マージで終了 [#126](https://github.com/ydf0509/funboost/pull/126) |

## Issueで確認できる活動

DBXの周辺では、HarmonyOS移植を進める開発者に上流との変更共有や互換性検証での協力を申し出た。また、第三者製のLeetCodeプラグインには、選択中の言語に応じたシンタックスハイライトを提案している。いずれも本人が作成したIssueで、上のPR集計とは別の活動である。[HarmonyOS移植のIssue](https://github.com/GetZ110/dbx-ohos/issues/5)・[LeetCodeプラグインのIssue](https://github.com/yiqiui/dbx-plugin-leetcode-cn/issues/2)

## 集計方法

- 対象は公開GitHubで検索できた、2026年11月28日までの本人提出PR。検索条件は`is:pr is:public author:t8y2 -user:t8y2 -org:vivaui created:<=2026-11-28`。GitHub REST APIの結果を全ページ取得し、提出先リポジトリとPR番号で数えた。「外部」はこの所有者条件で定義した。[同じ条件で検索](https://github.com/search?q=is%3Apr+is%3Apublic+author%3At8y2+-user%3At8y2+-org%3Avivaui+created%3A%3C%3D2026-11-28&type=pullrequests)・[検索結果のJSON](https://api.github.com/search/issues?q=is%3Apr+is%3Apublic+author%3At8y2+-user%3At8y2+-org%3Avivaui+created%3A%3C%3D2026-11-28&per_page=100)
- 42件すべてで個別PRの提出者と状態を照合した。提出年別では2024年が1件、2025年が1件、2026年が40件。`merged_at`に日時があるものをマージ済み、日時がなく`open`のものをオープン、日時がなく`closed`のものを未マージで終了とした。状態は調査時点のもので、同じ機能が別のPRで入った場合も元のPRの状態を記載した。
- 「本人のPR」は提出者を表す。共同作業や既存パッチの上流への提出も含む。プロフィールの年間コントリビューション数は、コミット、Issue、レビューなども対象にする別の指標なので、この42件とは集計範囲も期間も異なる。[GitHub公式の集計基準](https://docs.github.com/en/account-and-profile/reference/profile-contributions-reference)

関連する調査　[完全無料で仕事に使えるDBクライアントとSQLエディタ](../db-gui-clients/README.md)
