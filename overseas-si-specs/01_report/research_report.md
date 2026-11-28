# 海外のSIerは何で仕様書を書くのか

**公開設計書・調達仕様・開発当事者の記録を読む｜2026年11月28日確認**

海外の受託開発にも、画面ごとの動作、バッチの抽出条件、インターフェースの項目対応を記した設計書がある。置き場所は案件で異なる。米国の公共調達には本文をWord、図表をExcelとVisioで提出させる例があり、英国の裁判所では受託会社がJiraとConfluenceに要件と受入条件を書いた。ドイツのSAP刷新ではJiraの要件をテストまで追跡した。いずれも、顧客と何を合意するかまで読むと道具の役割が分かる。[サウスカロライナ州の調達添付11](https://apps.sceis.sc.gov/SCSolicitationWeb/contractSearch.do?solicitnumber=5400029312)・[Triad案件報告・p.3](https://www.triad.co.uk/wp-content/uploads/2023/01/Triad-CaseStudy_MinistryOfJustice-2023-v1-2.pdf#page=3)・[Galileo Groupの導入事例](https://www.galileo-group.de/en/case-studies/rosenberger-optimises-processes-and-ensures-traceability-through-automation-along-the-SAP-IT-value-chain)

## 日本の設計書に当てはめると

| 日本で馴染みのある成果物 | 海外の資料で確認できた形式・使い方 |
|---|---|
| 要件定義書・受入条件 | 英国の裁判所ではConfluenceとJira。英国の博物館では調達前に集めた約180件の要件をConfluenceとJiraに記録。調達資料には要件のExcelもある。 |
| 基本設計書・画面仕様書 | 米国州政府の発注では、Word本文に業務ルール・ワイヤーフレーム・権限を記述。英国の受託チームにはFigma・Miroで案を比較し、動く試作品を使った例もある。 |
| 詳細設計書・バッチ仕様 | Oracle ERP案件のWord文書には、起動時刻、必須引数、抽出条件、API例外時のログ項目まで記載。 |
| 外部連携・項目対応表 | Oracle ERPではWord内に項目対応表。CalSAWSでは連絡設定インターフェースのYAMLとHTMLを添付。 |
| 帳票レイアウト・権限表 | CalSAWSの実資料にはWordの帳票見本もExcelの帳票見本もあり、権限表にはExcelを使用。 |

**読み方。** 公開設計書は実際の記載内容、調達資料は顧客が求めた条件、受託会社の報告は現場が公表した使い方を示す。確認した案件は欧米の公開資料を中心に選んだ。国別のシェアや、正方形セルでレイアウトする企業の割合を示す調査ではない。[大英博物館の調達資料](https://redirect.contractawardservice.gca.gov.uk/digital-outcomes/opportunities/opportunity-details/project/43299)・[dxwの開発記録](https://www.dxw.com/2024/10/designing-in-collaboration-content-and-interaction/)・[CalSAWSの実資料・p.93](https://www.calsaws.org/wp-content/uploads/2025/02/CCB-CR-Docs-for-February-20-2025.pdf#page=93)

<!-- page -->

# 顧客に渡す文書と、開発中の原本

## 米国サウスカロライナ州の発注条件

2026年4月掲載の州保健福祉局案件では、添付11のD-005からD-008に仕様書の読者、記載事項、形式が並ぶ。機能仕様の読者は業務関係者、技術仕様の読者は実装を担当する技術者である。

| 成果物 | 何を確認するか | 形式・管理 |
|---|---|---|
| D-005　要件トレーサビリティ表 | 要件に対応する設計・テスト・不具合。未リンクの要件も抽出する。 | 原本は州の要件管理システム。要件・設計・テストの各工程末に抽出し、Excelで提出。 |
| D-006　機能設計仕様 | 業務ルール、利用者の操作、画面案、ロール・項目ごとのアクセス権を業務部門が確認する。 | 本文はWord。埋め込む表、フロー、全体図にはExcel・Visioを使用。 |
| D-007　技術設計仕様 | 構成要素、自動処理、配備、異常時の動作、認証・アクセス管理を実装担当者が確認する。 | 本文・図表の形式は機能設計と同様。ほかの仕様に詳細がある箇所はその文書を参照。 |
| D-008　外部連携仕様 | 各インターフェースの形式、送受信順、頻度、異常通知、同時実行や件数の制約を確認する。 | 独立したWord文書。APIも定期ファイル連携も対象。 |

Excelを納品する条件があっても、開発中の原本を別に置ける。この案件のExcelは、工程末に「どの要件がどこまで設計・試験されたか」を示す記録になる。[州調達ページ・ATTM 011、§2.5～2.8](https://apps.sceis.sc.gov/SCSolicitationWeb/contractSearch.do?solicitnumber=5400029312)

## 同じ顧客でも用途によって形式が変わる

カリフォルニア州の福祉システムCalSAWSでは、変更管理委員会が変更要求の設計を最終承認する。2025年2月の審査資料の添付一覧を見ると、SMS同意状況の報告機能CA-248079では帳票見本はWord、権限対応表はExcelだった。別変更CA-260623では、通知帳票の見本がExcel、顧客の連絡設定はYAMLとHTML、利用者向け通知見本はPDFだった。公開された設計書PDFと、添付欄に記録された編集形式を区別すると実態が分かる。[委員会の役割](https://www.calsaws.org/meetings/change-control-board/)・[CA-248079の添付一覧・p.35](https://www.calsaws.org/wp-content/uploads/2025/02/CCB-CR-Docs-for-February-20-2025.pdf#page=35)・[CA-260623の添付一覧・p.93](https://www.calsaws.org/wp-content/uploads/2025/02/CCB-CR-Docs-for-February-20-2025.pdf#page=93)

<!-- page -->

# 設計書の中身を読む

## バッチ処理の例：注文価格の再計算

ペンシルベニア州酒類管理局のOracle ERPでは、州議会証言でDeloitteとOracleの受注を確認できる。州が公開した2010年の注文再計算バッチEXT111の機能設計書には、元のWordファイル名も記載されている。個別文書の執筆者名まで受注企業に帰属させる根拠はない。[州議会証言・p.27](https://www.legis.state.pa.us/WU01/LI/TR/Transcripts/2009_0038T.pdf#page=27)・[バッチ仕様書・PDFの6～8ページ](https://www.emarketplace.state.pa.us/FileDownload.aspx?OriginalFileName=MD-050+EXT111+Order+Recalculation+Batch+Program+.pdf&file=20101019+RFQ%2FSolicitation_136.pdf#page=6)

| 観点 | 実物に記載された判断 |
|---|---|
| 起動 | 毎日午前0時に実行。価格表を必須引数とし、既定値も指定。 |
| 抽出 | 当日有効になる価格変更商品を含む未完了注文を、注文種別・状態・受取日などで絞る。 |
| 更新 | 受取予定日が過去なら当日に変更し、価格計算APIを呼ぶ。対象商品がない注文は更新しない。 |
| ログ | 正常時は注文番号、税額、送料、値引きなど。API失敗やロックで更新不能なら注文番号・顧客・エラー文を記録。 |

同じERPの連携仕様INT532にはXML項目とデータベース列の対応表がある。注文状態がSOLDなら対象の2表から一致行を削除して再登録し、他の状態なら既存行を更新する。単なる項目一覧にせず、受信側が取るべき操作まで定義している。[連携設計書・PDFの5～8ページ](https://www.emarketplace.state.pa.us/FileDownload.aspx?OriginalFileName=MD050_INT532_EBSOM_TO_OrderPortal.pdf&file=20101019+RFQ%2FSolicitation_374.pdf#page=5)

## 画面と業務フローの例：申請書類の手動確認

カリフォルニア州の医療保険システムCalHEERSの設計概要では、業務フロー、画面ワイヤーフレーム、ユースケースの順に同じ機能を説明する。20ページではAccenture Softwareを当該ユースケースの文書責任者と明記。要件番号BR45、操作主体、事前条件、手順、完了後の状態を一つの表にしている。担当者が申請書類を確認し再判定を依頼した後、システムが受給資格を再計算・保存し通知するところまでが仕様に含まれる。[画面・pp.10–19、ユースケース・pp.20–21](https://www.dhcs.ca.gov/wp-content/uploads/2025/10/Manual20Verifications20SDO20v9205-01-2013.pdf#page=20)

<!-- page -->

# 要件・画面案・承認記録をどこに置くか

| 発注者・受託会社 | 公開資料で確認できる運用 |
|---|---|
| 英国の裁判所・審判所局 × Triad | 刑事司法システムで、数百の機能追加に関する要件、エピック、ユーザーストーリー、受入条件にConfluenceとJiraを使用。上級裁判官を含む多段階の承認を運用。 |
| 英国の刑務・保護観察当局 × dxw | Miro・Figmaで画面案を比較し、コメントに配置や文言の判断理由を残した。GOV.UKのプロトタイピングツールで試作し、GitHubで変更を追跡。 |
| ドイツの製造業Rosenberger × Galileo Group | Jiraを要件の原本と定め、SAP Cloud ALMと連携。要件から開発・テストまでの対応を追い、二重入力を削減したと報告。 |
| 米ミシガン州 × Deloitte | 税システムの改修契約で機能・技術仕様の作成をDeloitteが主担当し、州PMが正式に受入。同契約に含まれる別の保守業務では文書の保管先に州のSharePoint、テスト・不具合の管理にSAP Solution Managerを指定。 |

[Triad・p.3](https://www.triad.co.uk/wp-content/uploads/2023/01/Triad-CaseStudy_MinistryOfJustice-2023-v1-2.pdf#page=3)・[dxwの担当者の記録](https://www.dxw.com/2024/10/designing-in-collaboration-content-and-interaction/)・[Galileo Groupの導入事例](https://www.galileo-group.de/en/case-studies/rosenberger-optimises-processes-and-ensures-traceability-through-automation-along-the-SAP-IT-value-chain)・[ミシガン州契約「Develop Functional Specifications」「Project Tools」](https://www.michigan.gov/dtmb/-/media/Project/Websites/dtmb/Procurement/Contracts/008/210000000604.pdf)

## Excelへの転記が増えた受託案件もある

ニュージーランドの大学のフィールド調査には、発注側がJiraのユーザーストーリーを維持しながら、受託側指定のExcelで詳細要件と変更を共有した案件がある。受託側は決まった表構造が実装や合意に役立つと説明し、発注側は二つの仕様を手で更新する負担を報告した。サウスカロライナ州のように原本から工程末に抽出する運用とは、変更時の作業量が異なる。[AUT博士論文・§4.6.6](https://openrepository.aut.ac.nz/server/api/core/bitstreams/8e214597-59a1-4ea7-a28b-02d4fc4ed6cd/content)

## 実際に入手できる導入用テンプレート

MicrosoftはDynamics 365導入向けに機能・技術設計をまとめるWordテンプレートを案内している。業務ごとのフローと担当、セキュリティ、外部連携、移行元別の項目マッピングを記載する。一方、SAP S/4HANA Cloud Public Editionの導入研修では、標準プロセスをデモし、顧客業務との差をSAP Cloud ALMに要件として1件ずつ登録する。いずれも製品ベンダーが示した方法である。[Microsoftの公式手順](https://learn.microsoft.com/en-us/dynamics365/guidance/patterns/create-functional-technical-design-document)・[SAPの公式手順](https://learning.sap.com/courses/implementing-sap-s-4hana-cloud-public-edition/conducting-fit-to-standard-workshops_d2850fb4-a4e5-4e36-a366-de35b309a550)

<!-- page -->

# Confluenceの終了予定と移行先

**終了が発表された自社運用版と、移行先として提供されているConfluence Cloudは扱いが異なる。** 以下の日付はAtlassianの公表表記。2026年11月28日時点で確認した予定である。[Serverの案内](https://support.atlassian.com/confluence-cloud/docs/migrate-from-confluence-cloud-to-server/)・[Data Centerの公式FAQ](https://www.atlassian.com/licensing/data-center-end-of-life)

| 対象 | 現状と期限 |
|---|---|
| Confluence Server | 2024年2月15日にサポート終了。 |
| Confluence Data Center | 新規顧客への販売は2026年3月30日に終了。既存顧客の新規購入・増席等は2028年3月30日まで。原則2029年3月28日に契約が終了し読み取り専用に移行。延長保守は一部顧客への個別例外。 |
| Confluence Cloud | 継続提供。AtlassianはCloud Migration Assistantを用意している。スペース、利用者、添付、アプリごとの移行可否を検討できる。 |

## 移行した組織と、文書ごとの選び方

| 優先条件 | 選択肢と根拠 |
|---|---|
| 現在のWikiとJira連携を引き継ぐ | Confluence Cloud。旅行技術企業AmadeusはData CenterからCloud Enterpriseへ段階移行した。スペース単位で波を分け、追加アプリや統合機能も評価した。[Atlassianの事例](https://www.atlassian.com/customers/amadeus) |
| 自社運用を続ける | XWikiなど自社で運用可能なWiki。ドイツのカールスルーエ工科大学はConfluenceからXWikiへ移行した。権限やマクロの扱いも検討している。移行元のエディションや理由をこの事例から一律に推定しない。[XWikiの移行事例](https://xwiki.com/en/success-stories/kit)・[移行方法](https://xwiki.com/en/confluence-to-xwiki-migration) |
| 顧客承認とコードレビューの場所を分ける | SharePointには組織横断の決定、Gitには開発チームの設計判断を置く選択肢がある。英国Defraの設計判断記録のガイドにこの使い分けがある。Confluenceからの移行実績を示す資料ではない。[英国Defraのガイド](https://defra.github.io/architecture/governance/architecture-decision-records/) |

同じCloudに移る場合も、本文を表示できるだけでは受入完了といえない。顧客Aの一部ページが顧客Bから見えないか、Jira課題の埋め込みや独自マクロが読み取れるか、過去版・添付を開けるかを代表スペースで試す。業界全体の移行先シェアを示す資料ではないため、これらは条件ごとの候補として扱う。[公式の移行対象一覧](https://support.atlassian.com/migration/docs/what-migrates-with-the-confluence-cloud-migration-assistant/)

<!-- page -->

# 同梱の記入例で、一つの要件を追う

題材は架空の「給付申請受付システム」。設計・業務ルール・数値は本資料のための作例である。職員が申請を検索し、翌日の午前1時には前日受付分を事務所別に集計する。画面上の現在の状態と、バッチが数える受付日は別の条件になる。

## 画面と外部インターフェース

事務所T01の職員が申請番号を指定しても、別の事務所に属する申請は検索結果に含まれない。要件ページのFR-02に利用範囲を書き、画面設計書には「0件」を利用者にどう示すかを書く。API仕様には正常応答と空の配列を定め、Excelの権限表・受入試験で実際の振る舞いと対応づける。監督者には全事務所を検索する権限がある。

## 日次バッチと再実行

11月28日午前1時（日本時間）の集計対象は、11月27日午前0時以上、28日午前0時未満の受付。作例ではK02が1件、T01が2件なので、CSVのデータ行は2行になる。承認済みでも、その日に受け付けていれば対象に入る。同じ日を再実行する場合は検証後に置換し、途中で失敗したときは前回の公開ファイルを維持する。

| 最初に知りたいこと | ZIP内のファイル（03_examples） |
|---|---|
| 何を作り、どう合格を判断するか | 05_requirements.md |
| 検索画面の動きと、権限別の表示 | 01_screen_design.docx |
| APIの引数・戻り値・エラー | 04_search_api.yaml |
| 対象日、集計内容、失敗時、再実行の仕様 | 02_batch_design.docx |
| 要件と試験の対応、権限、項目対応、入力例 | 03_matrices.xlsx |
| バッチの期待出力をそのまま比較する | 06_expected_output.csv |

実物と比較する場合は、ZIP内の「02_cases」を開く。調達条件、実際の変更審査資料、受託者の記録、ERPのバッチと連携、Confluence移行の5編に原典のリンクと読む箇所をまとめた。
