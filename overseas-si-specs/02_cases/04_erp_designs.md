# ERP案件の仕様書を読む｜Wordでどこまで書くか

## 米国ペンシルベニア州のOracle ERP

ペンシルベニア州酒類管理委員会（PLCB）が2011年に発行したOracle ERP更新・保守の見積依頼には、既存のレポート・インターフェース・拡張機能などに関する設計資料が含まれる。以下はいずれも州の調達サイトから閲覧できる記入済みの設計書である。公開ファイルはPDFだが、各ページのフッターにある元ファイル名からWord形式を特定できる。2010～2011年の案件であり、当時作ったものを調査した。[州の見積依頼RFQ 20101019、表紙とAppendix Aの説明](https://www.emarketplace.state.pa.us/FileDownload.aspx?OriginalFileName=RFQ+20101019.pdf&file=20101019+RFQ%2FSolicitation_0.pdf)

### EXT111｜注文金額を再計算する日次バッチ

酒類の注文を受けてから店頭引き渡しまでに価格が変わることがある。設計書はこの業務事情から始め、どの注文を対象にし、どの金額を再計算し、何をログに残すかを定める。表紙の履歴は2010年作成・2011年更新。元ファイルは `MD-050 EXT111 Order Recalculation Batch Program .docx`。表紙の著者・承認者は非公開である。[州公開の設計書EXT111、Topical Essay／Business Rules／Concurrent Program Description](https://www.emarketplace.state.pa.us/FileDownload.aspx?OriginalFileName=MD-050+EXT111+Order+Recalculation+Batch+Program+.pdf&file=20101019+RFQ%2FSolicitation_136.pdf)

|仕様を読む観点|記載されている内容|
|---|---|
|入力・起動|日次実行。価格表が必須引数で、選択可能な価格表と既定値を指定|
|対象の抽出|当日価格が変わった商品を特定。注文種別、在庫品、業務ステータス、引取予定日などの条件を確認し、その商品を含む未キャンセル明細がある注文を選ぶ|
|更新の境界|対象注文の引取予定日が過去なら当日に更新。価格更新対象の商品がなければ引取予定日も維持する|
|計算の範囲|価格が変わった商品を含むことを契機に、対象注文の未キャンセルのオープン明細すべてを価格計算APIで再計算する|
|正常・異常の記録|再計算した注文番号、顧客名、引取予定日、金額などをログに出す。価格計算APIの失敗や注文のロックも例外として扱う|

日本の詳細設計書として読むと、特に重要なのは**「注文を抽出する条件」と「選ばれた注文で再計算する範囲」が違う**点である。商品Aの価格が変われば、商品Aを含む注文が抽出され、その注文にある未キャンセルのオープン明細すべてが再計算される。この違いを単体テストの境界にできる。

### INT563｜銀行明細ファイルの取り込み

First National Bank of Pennsylvaniaからの銀行明細をOracle Cash Managementに取り込む設計書。元ファイル名は `MD050_INT563_CM_Bank_Statement_Interface.doc`。本文には州側の情報システム部門とDeloitteの技術チームがファイル配置先を調整する記述がある。この記述は両者が関与する作業を示す。設計書全体の著者や、ほかの設計書の受注者を特定する根拠にはならない。[州公開の設計書INT563、Topical Essay／Business Rules／Restart Procedures](https://www.emarketplace.state.pa.us/FileDownload.aspx?OriginalFileName=MD050_INT563_CM_Bank_Statement_Interface.pdf&file=20101019+RFQ%2FSolicitation_388.pdf)

|運用担当者の質問|仕様書にある答え|
|---|---|
|何を、いつ受け取るか|BAI2形式の銀行明細をSFTPで受け取る。銀行営業日の午前3時以降、午前5時より前に取得する|
|全件入ったことをどう確認するか|銀行口座別の明細書数、行数、金額などを集計する。未処理レコードは理由を監査記録に残す|
|途中で失敗すると一部だけ入るか|カスタム取込処理でエラーが発生した場合は、そのデータファイルの取込をロールバックして、インターフェーステーブルへの部分登録を防ぐ|
|どう復旧するか|担当者がログを確認して訂正し、手動再投入または次回の定期処理で再取得する。後段のOracle標準取込処理のエラーは別手順で修正し、手動で再投入する|

本文の **Concurrent Program Description** と **Restart Procedures**（文書内10～11頁）を続けて読むと、処理窓、照合値、失敗した処理段階ごとの対処がつながる。バッチの再実行を設計するとき、ロールバックの単位とオペレーターの操作を同じ章で検証できる。

### INT300｜売掛管理からPOSへの顧客データ連携

元ファイルは `MD.050 INT300 - Oracle AR to Oracle POS Customers Batch Interface.doc`。POS担当者が示した出力XMLのサンプルを基に、**Interface Mapping** でXML要素とソースデータの対応を記載する。顧客グループのID・名称・説明をどの設定から取得するか、どの顧客区分・有効状態を抽出するかを追える。前段のライセンスシステムから売掛管理への連携INT110が終わった直後に実行するため、起動契機も別名の処理にひも付く。[州公開の設計書INT300、Interface Mapping／When to Run the Program](https://www.emarketplace.state.pa.us/FileDownload.aspx?OriginalFileName=MD.050+INT300+-+Oracle+AR+to+Oracle+POS+Customers+Batch+Interface.pdf&file=20101019+RFQ%2FSolicitation_421.pdf)

この3冊は同じ州機関・同じOracle ERPの資料で、いずれも表題にFunctional Designを含む。それでも抽出条件・インターフェースの項目対応・再実行手順まで含んでいる。英語の文書名「機能設計書」だけを見て日本の基本設計に相当すると決めると、実装や運用に必要な記載を見落とす。

## Microsoft Dynamics 365が案内するWordテンプレート

Microsoft Learnは、顧客と導入パートナーが開発前に要件・設計について合意するためのWordテンプレートを案内している。機能面は業務の振る舞いやプロセス、技術面はアーキテクチャ、データモデル、システム間の連携を扱う。全体をまとめてもよく、規模が大きい場合は業務プロセス単位に分冊する方法も紹介されている。[Microsoft Learn「Create a functional and technical design document」](https://learn.microsoft.com/en-us/dynamics365/guidance/patterns/create-functional-technical-design-document)

テンプレートで確認できるのは、部門間の受け渡しを示す業務フロー、追加開発、帳票・ダッシュボード、インターフェース、データ移行など。たとえばレガシー側に顧客台帳が複数ある場合、どの台帳のどの項目を新システムの顧客に対応させるかを、データソース別に示せる。これは製品提供者の設計パターンであり、特定のSIerの納品実績とは区別して読む。

## SAPのFit-to-Standardでは何を記録するか

SAPの実装手順では、業務担当者がワークショップで標準プロセスを確認し、自社業務との差分や追加要件を業務プロセスにひも付けて記録する。SAP Cloud ALMでは要件をユーザーストーリーやタスクに分解し、テストケースを関連付けて進捗を調べられる。要件にはExcelからの一括取込があり、承認フラグの使用は任意。製品が用意する記録方法と、個々の契約で必要になる承認作業は別に確認する。[SAPの導入手順、Fit-to-Standard Workshops](https://help.sap.com/docs/CloudALM/877c96cf971648b09ee0d0a64f7f4fef/8075da7928e64d96bd043b8e5f268adf.html)・[SAP公式の要件管理機能表](https://support.sap.com/en/alm/sap-cloud-alm/implementation/sap-cloud-alm-implementation-expert-portal/new-requirement-management.html)

たとえば「標準の請求書承認に、自社の金額基準に応じた追加承認を設けたい」という説明用の要件なら、承認が発生する業務プロセス、金額基準、承認者、基準額ちょうどの場合の受入条件を記録できる。これは手順を読むための例で、前述したPLCBやRosenbergerの実在要件ではない。実在するSAP導入企業がどこを要件の正本にしたかは、[RosenbergerとGalileo Groupの案件](03_delivery_teams.md)に記載した。
