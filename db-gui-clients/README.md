# 完全無料で仕事に使えるDBクライアントとSQLエディタ

調査日　2026年11月28日（日本時間）

**MySQL・Snowflake・BigQueryを1本で使うならDBXが第一候補。** GitHubで約3.17万スターを集め、SQL補完、選択範囲の実行、履歴、表編集、保存前のSQL確認を1つにまとめている。Aurora MySQLのテーブル保守が中心ならHeidiSQL、SQLと検証メモを一緒に残したいならTabularis、ブラウザでチームに提供するならLibreDB Studioを選びたい。[DBX](https://github.com/t8y2/dbx)／[HeidiSQL](https://www.heidisql.com/)／[Tabularis](https://tabularis.dev/)／[LibreDB Studio](https://libredb.org/)

「完全無料」は、業務で継続して利用でき、同じ製品で接続先や機能を有料プラン限定にしていないことを条件とした。任意の寄付は可。SnowflakeやBigQueryでSQLを実行したときのクラウド利用料、任意で利用する外部AIの利用料、自前のサーバー費は別に発生し得る。スター数は調査時に各GitHubリポジトリに表示された概数。動作や接続方式は公式資料・公開コードを確認したもので、実環境での接続、速度、メモリ使用量は測定していない。[Snowflakeの料金の仕組み](https://docs.snowflake.com/en/user-guide/cost-understanding-overall)／[BigQueryの料金の仕組み](https://cloud.google.com/bigquery/pricing)

## 作業から選ぶ

| 普段の作業 | 第一候補 | 選ぶ理由 |
|---|---|---|
| ローカルPCでMySQL・Snowflake・BigQueryを切り替えたい | DBX | 3種類を同じGUIで扱える。SnowflakeとBigQueryはそれぞれ専用のJDBCエージェントを使う。[対応エージェント](https://github.com/t8y2/dbx/blob/main/agents/README.md) |
| Aurora MySQLのデータ、インデックス、DDLを日常的に調べる | HeidiSQL | テーブル定義と行データをGUIで編集でき、SSH接続、SQL補完、CSV・SQL出力もそろう。Aurora MySQLにはMySQL用クライアントで接続できる。[機能一覧](https://www.heidisql.com/)／[AWSの接続説明](https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/Aurora.Connecting.html) |
| MySQL・PostgreSQLなどで、すっきりした専用アプリを使いたい | Antares SQL | テーブル名・列名の補完、クエリ履歴、手動コミット、SSHトンネルを備える。開発元が有料機能・サブスクなしと明記している。[公式](https://antares-sql.app/)／[機能一覧](https://github.com/antares-sql/antares) |
| 移行前後の件数確認や性能検証のSQLを、説明つきで繰り返し使う | Tabularis | SQLとMarkdownのノートブックに集計の意図と結果をまとめられる。Visual EXPLAINで実行計画をグラフ表示できる。[公式](https://tabularis.dev/)／[Visual EXPLAIN](https://tabularis.dev/solutions/visual-explain) |
| ブラウザから複数人でDBを調べたい | LibreDB Studio | セルフホストでき、SSO、監査ログ、ER図がMIT版に含まれる。BigQueryとSnowflakeは各サービスのAPIに接続する。[GitHub](https://github.com/libredb/libredb-studio)／[対応DB](https://libredb.org/) |
| PostgreSQLで遅いSQLの原因やサーバーの状態を調べる | pgAdmin 4 | Query Toolで実行計画を図示できる。ダッシュボード、バックアップ、リストアまで同じ管理画面で扱える。[機能一覧](https://www.pgadmin.org/features/)／[Query Tool](https://www.pgadmin.org/docs/pgadmin4/latest/query_tool.html) |
| 手元のSQLiteファイルを開き、表とSQLの両方で調べたい | DB Browser for SQLite | 表計算に近い画面、SQL実行、CSV入出力を備え、SQLiteとSQLCipherのファイルに対応する。[公式](https://sqlitebrowser.org/) |

## GitHubスター順の比較

SQLを実行できる汎用GUI、DB専用GUI、エディタ拡張の14製品を比較した。人気が同程度でも、たとえばpgwebとpgAdminでは適した作業が異なる。

| 製品 | スター概数 | 利用形態・主な対象 | 選択を左右する違い | 公式情報 |
|---|---:|---|---|---|
| DBX | 31,700 | Windows・macOS・Linux、Web。複数DB | スキーマに基づく補完、SQL整形、結果グリッド編集、保存前のSQLプレビュー。Apache-2.0、任意寄付 | [GitHub](https://github.com/t8y2/dbx) |
| DB Browser for SQLite | 24,800 | デスクトップ。SQLite・SQLCipher | ファイルを開いて表編集とSQL実行。アプリのSQLiteデータ調査向け。MPL-2.0／GPL-3.0以降 | [GitHub](https://github.com/sqlitebrowser/sqlitebrowser)／[ライセンス](https://github.com/sqlitebrowser/sqlitebrowser/blob/master/LICENSE) |
| pgweb | 9,600 | ブラウザ。PostgreSQL | 単一バイナリで起動でき、SSHトンネル、SQL履歴、CSV・JSON出力が使える。軽い調査用。MIT | [GitHub](https://github.com/sosedoff/pgweb) |
| Adminer | 8,000 | Web・デスクトップ配布。MySQL、PostgreSQL、SQLite、SQL Server、Oracleなど | PHPファイル1本で設置できる。現行版にはPHP同梱のデスクトップ配布もある。開発元が商用利用無料と明記 | [GitHub](https://github.com/vrana/adminer)／[対応DB・配布物](https://www.adminer.org/en/) |
| phpMyAdmin | 8,000 | Web。MySQL・MariaDB | ブラウザでSQL実行、テーブル・インデックス・ユーザーの管理まで行う場合の定番。GPL-2.0 | [GitHub](https://github.com/phpmyadmin/phpmyadmin)／[公式](https://www.phpmyadmin.net/) |
| Sequel Ace | 7,600 | macOS。MySQL・MariaDB | クエリのお気に入りとスニペット、SSH接続に対応。MacでMySQL専用のアプリを使いたい人向け。MIT | [GitHub](https://github.com/Sequel-Ace/Sequel-Ace)／[クエリエディタ](https://sequel-ace.com/queries.html) |
| Letos（旧SQLiteStudio） | 6,800 | Windows・macOS・Linux。SQLite | SQLiteファイルの作成・編集・SQL実行。公式が有料版なし、商用利用可と明記。旧名で探す場合の現行プロジェクト | [GitHub](https://github.com/pawelsalawa/letos)／[公式](https://letos.org/) |
| HeidiSQL | 6,300 | Windows・Linux・macOS。MySQL、MariaDB、PostgreSQL、SQL Serverなど | グリッド編集、DDL、ストアドルーチン、エクスポートが得意。macOSの公式配布はApple Silicon向け。GPL-2.0 | [GitHub](https://github.com/HeidiSQL/HeidiSQL)／[公式配布](https://www.heidisql.com/download.php) |
| Tabularis | 5,600 | デスクトップ・セルフホストWeb。MySQL、PostgreSQL、SQLiteほか | SQLノートブックとVisual EXPLAINが特徴。BigQueryのドライバーは公開済み、Snowflakeは開発予定。Apache-2.0 | [GitHub](https://github.com/TabularisDB/tabularis)／[プラグイン](https://tabularis.dev/plugins) |
| Sqlectron | 4,800 | デスクトップ。PostgreSQL、MySQL、SQL Server、SQLite、Redshiftなど | 複数DBにクエリを送るシンプルなGUI。公式の直近の通常リリースは1.39.0。MIT | [GitHub](https://github.com/sqlectron/sqlectron)／[対応DB](https://github.com/sqlectron/sqlectron-core)／[リリース](https://github.com/sqlectron/sqlectron/releases) |
| pgAdmin 4 | 4,000 | デスクトップ・Web。PostgreSQL | 実行計画、セッションの監視、ロール、バックアップを一つのGUIで扱う。PostgreSQL Licence | [GitHub](https://github.com/pgadmin-org/pgadmin4)／[公式](https://www.pgadmin.org/) |
| Antares SQL | 2,700 | Windows・macOS・Linux。MySQL、MariaDB、PostgreSQL、SQLite、Firebird | 補完、履歴、保存クエリ、手動コミット。対応DBが合えば、無料条件の明確な選択肢。MIT | [GitHub](https://github.com/antares-sql/antares)／[無料方針](https://antares-sql.app/) |
| SQLTools | 1,800 | VS Code拡張。公式・コミュニティーのドライバーを追加 | ソースコードと同じエディタでSQLを実行・整形し、履歴を参照できる。MySQLとクラウドDWHではドライバーの提供元が異なる。本体はMIT | [GitHub](https://github.com/mtxr/vscode-sqltools)／[ドライバー一覧](https://vscode-sqltools.mteixeira.dev/en/drivers) |
| LibreDB Studio | 1,400 | セルフホストWeb・デスクトップ。複数DB | MonacoによるSQL編集、タブ、スキーマ補完、SSO、監査ログ。チームに同じSQL環境を用意する用途に合う。MIT | [GitHub](https://github.com/libredb/libredb-studio)／[公式](https://libredb.org/) |

## MySQL・Snowflake・BigQueryを実際にどうつなぐか

| クライアント | Aurora MySQL | Snowflake | BigQuery | 導入時に効く違い |
|---|---|---|---|---|
| DBX | MySQL接続 | Snowflake JDBCエージェント | BigQuery JDBCエージェント | 専用エージェントはDBドライバーを動かす別プロセス。デスクトップで3種類を扱いたい場合の第一候補。[エージェント仕様](https://github.com/t8y2/dbx/blob/main/agents/README.md) |
| LibreDB Studio | MySQL接続 | SQL API v2。鍵ペアまたはプログラム用アクセストークン | REST API。ドライランで処理バイト数を確認できる | 2つのクラウド接続にJDBCドライバーは不要。Snowflakeでは接続に設定したロールを使う。公開版1.3.0のプロバイダー資料でも両方を確認できる。[Snowflake](https://github.com/libredb/libredb-studio/blob/1.3.0/docs/providers/snowflake.md)／[BigQuery](https://github.com/libredb/libredb-studio/blob/1.3.0/docs/providers/bigquery.md) |
| VS Code＋SQLTools | SQLTools公式MySQLドライバー | Snowflake-Labsのコミュニティードライバー | Evidenceのコミュニティードライバー | BigQueryはクエリ実行とデータセット・テーブル・列の参照に対応。キーワード補完はあるが、テーブル名・列名のIntelliSenseは配布元が未実装と明記。[ドライバー一覧](https://vscode-sqltools.mteixeira.dev/en/drivers)／[Snowflake](https://github.com/Snowflake-Labs/sqltools-snowflake-driver)／[BigQuery](https://marketplace.visualstudio.com/items?itemName=evidence.sqltools-bigquery-driver) |
| Tabularis | MySQL接続 | 公式一覧では開発予定 | 公開済みBigQueryプラグイン | BigQueryでデータを調べながらノートを残す用途に合う。Snowflakeも同時に必要ならDBXかLibreDB Studioを選びたい。[対応表](https://github.com/TabularisDB/tabularis#supported-databases)／[BigQueryプラグイン](https://github.com/TabularisDB/tabularis-bigquery-plugin) |

たとえばバッチ処理の調査なら、**Aurora MySQLでジョブ実行履歴の1行を追う作業**には、グリッド編集や絞り込みにすぐ移れるHeidiSQLが向く。**同じ日の件数・集計値を移行元とクラウドDWHで照合する作業**には、接続先を1つのアプリで切り替えられるDBXが向く。**SQLを翌月も使い、差異の理由も残す作業**には、対象DBが対応していればTabularisのノートブックが向く。

## SQLエディタ、設計、JDBCを優先する場合

| 製品 | 使いどころ | 確認した点 |
|---|---|---|
| Apache SupersetのSQL Lab | 分析チームがブラウザでSQLを書き、結果をチャートやダッシュボードにする | Apache-2.0。GitHub約75,700スターは可視化・BIを含むSuperset全体の値。サーバーを運用して分析環境を提供する用途に合う。[GitHub](https://github.com/apache/superset)／[公式](https://superset.apache.org/) |
| A5:SQL Mk-2 | Windowsで日本語のSQLエディタ、ER図、実行計画、CSV入出力を使う | 作者のライセンス規定が営利団体での無償利用を明記。SQLとテーブル設計を行き来する場合の有力候補。評価には公式配布元を使用。[公式](https://a5m2.mmatsubara.com/)／[ライセンス](https://a5m2.mmatsubara.com/document/license.txt) |
| SQuirreL SQL Client | 自分でJDBCドライバーを選び、JavaのGUIでDBを横断する | LGPL。公式が2026年11月に5.2.0を公開。GitHub側のソース共有リポジトリは103スターで、開発履歴はSourceForgeにもある。[公式](https://squirrel-sql.sourceforge.io/)／[GitHub](https://github.com/squirrel-sql-client/squirrel-sql-code) |

Redisのキーと値をGUIで調べたい場合は、**Another Redis Desktop Manager**（約34,900スター、MIT）と**Tiny RDM**（約13,200スター、GPL-3.0）も候補になる。前者はGitHubから無償で入手でき、Mac／Windowsの有料ストア配布は作者への支援用。後者は無料のデスクトップ版を配布し、DockerでWeb版も運用できる。[Another Redis Desktop Manager](https://github.com/qishibo/AnotherRedisDesktopManager)／[Tiny RDM](https://github.com/tiny-craft/tiny-rdm)

## 開発状況

| 製品 | 公式配布で確認した状況 |
|---|---|
| DBX | 11月26日に通常版0.6.75、11月28日には0.6.76のベータ版を公開。[通常版](https://github.com/t8y2/dbx/releases/tag/v0.6.75)／[リリース一覧](https://github.com/t8y2/dbx/releases) |
| Tabularis | 11月に通常版0.34.0を公開。ノートブックのレポート、認証情報のプロファイル、スキーマのメモを追加。[リリース一覧](https://github.com/TabularisDB/tabularis/releases)／[公式](https://tabularis.dev/) |
| Antares SQL | 通常版は0.7.35。11月27日に0.7.36-beta.3を公開している。ベータで追加されたSQLite・Firebirdのダンプ入出力は通常版と区別したい。[通常版](https://github.com/antares-sql/antares/releases/tag/v0.7.35)／[開発版も含む一覧](https://github.com/antares-sql/antares/releases) |
| HeidiSQL | 公式配布は12.22。Windowsに加えてLinux向けQtビルドとmacOS arm64版がある。Windowsの13系はプレビュー。[公式ダウンロード](https://www.heidisql.com/download.php) |
| pgAdmin 4・pgweb | pgAdmin 4の公式サイト掲載版は9.19。pgwebは11月に0.17.0を公開。前者は管理・監視、後者は単体で配れるWebエクスプローラーに向く。[pgAdmin](https://www.pgadmin.org/)／[pgweb](https://github.com/sosedoff/pgweb/releases) |
| DB Browser for SQLite・Letos | DB BrowserはGitHub Releasesで3.13.1にLatest表示があり、11月にもnightlyを公開。Letosは公式サイトに4.0.4を掲載。[DB Browserのリリース](https://github.com/sqlitebrowser/sqlitebrowser/releases)／[Letos](https://letos.org/) |

## 完全無料の条件から外れる有名製品

| 製品 | 公式資料で確認できる制限 |
|---|---|
| Beekeeper Studio | Communityに加えて有料エディションがあり、対応DBや機能に差がある。[料金・機能表](https://www.beekeeperstudio.io/pricing/) |
| DBeaver | Communityは無償。公式のSchema Compare機能はEnterprise／Ultimate限定。[機能仕様](https://dbeaver.com/docs/dbeaver/Schema-compare/) |
| DbGate | クエリ結果・ビューの編集、データ比較などがPremiumの項目にある。[料金・機能表](https://www.dbgate.io/pricing/) |
| TablePlus | 無料利用は同時に2タブ・2ウィンドウまで。[料金FAQ](https://tableplus.com/pricing) |
| TablePro | 通常のDB接続は無料でも、Mac版の一部機能にPro／Team等の有料プランがある。[開発元の説明](https://tablepro.app/blog/new-prices-2026) |
| Chat2DB | Community、Pro、Enterpriseがあり、公式AI、クラウド履歴、組織向け権限管理などに差がある。[公式エディション比較](https://github.com/OtterMind/Chat2DB/wiki/Editions-and-Downloads) |
| DataGrip | 個人の非商用利用には無料ライセンスがある。通常の商用開発は有料。[JetBrainsのFAQ](https://www.jetbrains.com/help/datagrip/faq-about-datagrip.html) |
| SQLEditor（MalcolmHardie） | macOS用のDB設計・ER図ツール。30日間の試用後はライセンス購入が必要。[作者の製品ページ](https://www.malcolmhardie.com/sqleditor/) |
