# 海外SIerの仕様書・調査レポートと記入例

2026年11月28日確認。海外の受託開発で、業務要件・画面・外部連携・バッチをどう記録し、どの形式で顧客に渡すかを調べた。先に全体像を読む場合は[調査レポート（PDF）](01_report/research_report.pdf)、原典に進む場合は[同じレポートのMarkdown版](01_report/research_report.md)から読める。

[全ファイルをZIPでダウンロード](https://github.com/hjosugi/hjosugi/raw/refs/heads/main/research/overseas-si-specs/overseas-si-specs.zip)

## 実案件を読む

| 資料 | 読みどころ |
|---|---|
| [米国・英国の調達条件](02_cases/01_public_contracts.md) | 業務向けのWord、工程末に出すExcel、顧客と受託者が共同管理する要件 |
| [カリフォルニア州の公開設計書](02_cases/02_california_designs.md) | 画面ワイヤーフレーム、帳票モック、権限表、API仕様の現物と掲載ページ |
| [受託チームの道具の使い分け](02_cases/03_delivery_teams.md) | 裁判所のConfluence・Jira、画面案のFigma、SAP連携、Excelとの二重管理 |
| [ERPのバッチ・外部連携設計書](02_cases/04_erp_designs.md) | 夜間の再計算、銀行明細取込、顧客データ連携の記入済み設計書と公式テンプレート |
| [Confluenceの終了予定と移行先](02_cases/05_confluence_future.md) | Server・Data Center・Cloudの違い、AmadeusとKITの移行、自社運用・顧客承認を考慮した選定例 |

## 同じ案件の仕様を6種類の成果物で見る

以下は架空の給付申請受付システムを題材に新規作成した記入例。海外の公的機関・企業の原本は、上記の事例編から参照できる。

| ファイル | 使い方 |
|---|---|
| [要件ページとJiraストーリー記入例](03_examples/05_requirements.md) | 最初にFR-01～04と受入条件を読む |
| [職員検索の画面設計書・Word](03_examples/01_screen_design.docx) | 入力・表示・役割別の検索結果・エラーを確認する |
| [日次件数のバッチ設計書・Word](03_examples/02_batch_design.docx) | 対象日、集計、出力、再実行時の動作を確認する |
| [要件対応表・権限表・項目対応・受入試験・Excel](03_examples/03_matrices.xlsx) | 5シートで要件と設計・16件の試験・集計例を照合する |
| [検索APIのOpenAPI仕様・YAML](03_examples/04_search_api.yaml) | パラメーター、応答スキーマ、空配列、入力エラーと権限エラーを確認する |
| [日次集計の期待出力・CSV](03_examples/06_expected_output.csv) | 2026年11月27日受付分の2行をExcelの入力例から再現する |

検索を追うならFR-02を開き、他拠点の申請番号を指定したときの画面表示・API応答・試験を比べる。集計を追うならFR-03を開き、承認済みの申請も受付件数に含まれることを、Excelの入力とCSV出力で確かめられる。
