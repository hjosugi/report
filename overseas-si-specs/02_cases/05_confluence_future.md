# Confluence Data Centerの終了と、仕様書の移行先

2026年11月28日確認。Atlassianは、自社で運用する**Confluence Data Center**を2029年3月に終了する。Confluence Cloudは、同社が案内する移行先である。海外企業の公開例では、Confluence Cloudに移した企業も、別製品に移した組織もある。次の期限はライセンス条件、各組織の事例はその組織が選んだ方法を示す。[Atlassianの終了告知とFAQ](https://www.atlassian.com/licensing/data-center-end-of-life)

## いつ、何が変わるか

| 公式の期限 | 契約や編集への影響 |
|---|---|
| 2026年3月30日23:59 PST | 新規顧客向けの対象Data CenterサブスクリプションとMarketplaceのData Centerアプリの販売が終了した。既存顧客向けの追加購入には別の期限がある。 |
| 2028年3月30日23:59 PST | 既存顧客が対象Data Centerサブスクリプションを追加購入したり、利用規模を拡張したり、Marketplaceアプリを追加購入したりできる期限。既存契約の通常更新には2029年の終了日までという上限がある。 |
| 2029年3月28日23:59 PST | 通常契約では対象製品と関連Marketplaceアプリのサブスクリプションが満了し、読み取り専用になる。以後は通常の製品更新・サポートも終了する。 |

時刻はAtlassianの原文表記を転記した。一部の顧客には、Atlassianとの個別協議・例外承認による延長保守が用意される。期限後の通常契約では既存データの参照は可能だが、長期保存が必要な承認版はバックアップし、復元・閲覧できることを移行前に試す。製品別に扱いが異なるため、この日程をBitbucketやBambooにも適用することはできない。[対象製品・延長保守・期限後のデータの扱い](https://www.atlassian.com/licensing/data-center-end-of-life)

## 移行先を公表した2組織

| 組織 | 選んだ移行先 | 実際に移したものと作業 |
|---|---|---|
| Amadeus（スペインの旅行テクノロジー企業） | Confluence Data Center → Confluence Cloud Enterprise | 2万人超が使う約11,000スペースを段階的に移行。対象データは1.4TB超。25を超えるサードパーティーアプリ、独自アプリ、外部連携も調査対象になった。運用負担や性能が判断材料だった。[Atlassian掲載の顧客事例](https://www.atlassian.com/customers/amadeus) |
| カールスルーエ工科大学（KIT、ドイツ） | Confluence → XWiki | 50スペース、9,431ページ、250ユーザーと権限を移行。マクロ互換性とAPI連携を評価し、一部の機能を再現するマクロも開発した。XWikiの事例では、添付・履歴・権限を保持したと報告している。移行元のConfluenceのエディションは特定していない。[XWiki掲載の顧客事例](https://xwiki.com/en/success-stories/kit) |

どちらも移行先ベンダーが公表した個別事例である。組織の選択と作業内容を確認できる一方、世界の移行先の割合や2029年の市場シェアは読み取れない。

## SI案件での使い分け

次の2例は、一次資料を基に組み立てた架空の案件である。

### 例1　顧客と共同編集する業務要件をCloudへ移す

受発注システムの要件をConfluenceで管理し、顧客の業務担当者が各ページにコメントを付けているとする。SaaSの利用が契約上認められ、既存のページ構成を引き継ぎたい場合は、1業務分だけConfluence Cloud Migration Assistantで試す。要件一覧、部門限定の原価ページ、帳票見本の添付、外部アプリで作った図を含むスペースを選ぶ。

製品資料によると、ページの閲覧制限や履歴は移行対象だが、サイト全体の設定・権限は移行先で手作業の設定が必要になる。組み込みマクロの一部も移行後の挙動が異なり、Marketplaceアプリのマクロは各提供元の対応に依存する。受入では業務担当者がコメントできること、他部門の利用者が原価ページを開けないこと、帳票と図と参照先の課題をたどれることを実際の権限で確認する。[移行ツールの対象と制限](https://support.atlassian.com/migration/docs/what-migrates-with-the-confluence-cloud-migration-assistant/)

### 例2　顧客承認する設計書はSharePoint、開発チームの判断理由はGitに置く

顧客がMicrosoft 365を導入済みで、更新後もWord形式で基本設計書を受け取りたいとする。担当者はWord文書をSharePointの文書ライブラリに置き、改訂作業中の下書きと顧客向けの承認版を管理する。開発チームは「日次バッチの再実行単位をファイル単位にする理由」を、コードと同じGitリポジトリのMarkdownに記録する。顧客向けの設計書には合意した動作と決定記録への参照を載せる。顧客がリポジトリにアクセスできない場合は、契約上必要な理由と判断日もWordの承認版に含める。[SharePointの版と承認](https://support.microsoft.com/en-gb/sharepoint/lists/documents-and-library/how-versioning-works-in-lists-and-libraries?nochrome=true)

意思決定の範囲に応じた使い分けには英国政府の実例がある。環境・食料・農村地域省（Defra）のガイドでは、サービス内の技術判断はリポジトリのMarkdownをプルリクエストでレビューする。一方、他チームに影響する判断や全体の方針は、審議後にSharePointのリストへ登録する。これは記録方法の実例であり、DefraがConfluenceから移行したという記録ではない。[Defraの設計判断記録ガイド](https://defra.github.io/architecture/governance/architecture-decision-records/)

## 自社運用が条件のとき

既存スペースの共同編集を維持したい場合、KITのようにXWiki等への移行を評価できる。最初の試行には本文だけのページに加え、独自マクロ・添付の過去版・子ページの閲覧制限があるページを含める。親ページからの権限継承、編集者と閲覧者の違い、Jiraから張られた既存リンクを確認する。XWikiも、Jiraからのリンクの変換は環境に依存し、代表例での検証が必要と説明している。[XWikiの移行FAQ](https://xwiki.com/en/faq)
