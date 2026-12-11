# グローバル決済処理の動画要約（二次情報）と、他の設計との対応

**動画そのものは見ていない。ここにあるのは、YouTubeの要約欄にあるGeminiの要約を読んだ内容である。** 要約は「AIは不正確な情報を表示することがある」という注記付きで、章ごとのタイムスタンプが付いていた。動画のURLは、手元の貼り付けに含まれておらず、検索でも動画ページを見つけられなかったため、リンクしていない。したがって、このファイルの内容は、**二次情報として、他の設計との対応を見る材料**に使う。

調査日 2026年12月6日（日本時間）。対象は「Designing a Global Payment Processing System | System Design Deep Dive」（チャンネル: SystemDR - Scalable System Design、貼り付け時点で207回視聴、約1か月前の公開）。説明文は「外部の銀行・カードネットワーク・PSPを制御できない環境で、高速・高可用・ちょうど1回の正確さを両立する」というものだった。

## 要約が述べていること

| 時間帯（要約のタイムスタンプ） | 要約の内容 |
| --- | --- |
| 01:32-02:26 | 役割分担のパイプライン。APIゲートウェイ、オーケストレーター、リスク・不正検知、外部のPSP・カードネットワーク・銀行、台帳とイベントバス |
| 02:27-03:25 | 作成・オーソリ・キャプチャ・精算（とキャンセル・返金・拒否）を、厳密な状態遷移の追記型イベントとして記録する |
| 03:26-04:20 | 冪等性キーを、一意制約で先に確保する。timeoutは失敗でなく「不明」。結果と台帳イベントを同じtransactionで記録する |
| 04:21-05:18 | 同期の速い道（オーソリ、低いレイテンシ優先）と、非同期の確実な道（capture・精算・照合、確実さ優先） |
| 05:19-06:17 | 失敗の型。PSP呼び出し後のtimeout、地域やPSPの障害、再試行の嵐、台帳のずれ（日次の照合で検知） |
| 06:18-08:56 | Stripeの冪等性キー（リプレイ、パラメータ不一致のエラー、24時間以降の削除）、複式簿記の台帳、スマートルーティング、UPI・Pix・FedNowなどの即時決済 |

## 全体の図

![上段は役割分担。Client、API Gateway、Orchestrator、Risk/Fraud、外部のPSP・カードネットワーク・銀行が並び、Orchestratorは台帳とイベントバスに書く。中段はCreated、Authorized、Captured、Settledのライフサイクルで、PSP呼び出し後のtimeoutは不明として扱う。下段は同期の速い道と非同期の確実な道](diagrams/global-payment-lifecycle.svg)

## 他の設計との対応

| 動画の要約 | このレポートの対応する箇所 |
| --- | --- |
| 追記型の状態遷移イベント | [01](01-payment-system.md)の状態機械と、[02](02-digital-wallet.md)の「元の行を書き換えず、補正の行を足す」 |
| 冪等性キーを一意制約で先に確保する | 01のconfirmの手順（冪等性の行を同じtransactionに入れる）と、`(provider, op_type, provider_idemp_key)`の一意制約 |
| timeoutは失敗でなく「不明」 | 01の`PROCESSING`のまま照合する扱い。02の「PSPがtimeoutしたら状態を確認してから再試行」 |
| 同期の速い道と非同期の確実な道 | 01のconfirmが`202`を返し、承認はworkerが非同期で行う形 |
| 結果と台帳イベントを同じtransactionで記録 | 01・02のoutbox。状態変更とイベントを同じtransactionに入れる |
| 日次の照合で台帳のずれを見つける | 01の照合ジョブ。02のreconciliation |

**1点、他の設計に足せる整理がある。** 動画の要約は、timeoutを「失敗」「成功」と並ぶ3つ目の結果、つまり**不明（UNKNOWN）**として扱う、と述べている。01と03では、timeout時に`PROCESSING`のまま照合へ回す、確保を解放も確定もしない、と書いた。これは同じ考え方であり、状態名として`UNKNOWN`を持たせる設計も選べる。ただし、要約には、その状態をどの遷移で使うかまでは書かれていない。

## 主張の確認

動画の要約のうち、Stripeに関する部分は、公式のドキュメントで確認できた。

| 要約の主張 | 確認の結果 | 出典 |
| --- | --- | --- |
| 同じキーの再試行にはリプレイが返る | 一致。API v1では、最初のリクエストのステータスコードと本文を保存し、同じキーの再試行にはその保存した応答を返す。500エラーも含む | [Stripe: Idempotent requests](https://docs.stripe.com/api/idempotent_requests) |
| パラメータが違うとエラーになる | 一致。冪等性の層が、入力されたパラメータを最初のものと比べ、違えばエラーにする | 同上 |
| 24時間以降に削除される | ほぼ一致。ただし、削除は「24時間以上経ったキーを自動で消せる」という書き方で、消えるのは24時間以降のいつか。消えたあとに同じキーを使うと、新しいリクエストとして扱われる | 同上 |
| （要約にない）API v2の違い | v2では、成功した操作を繰り返さず、失敗または一部失敗の処理を完了まで再試行して、更新された応答を返す、と書かれている | 同上 |

同じ「24時間」という数字は、他の決済APIにもある。MastercardのProcessingのAPIは、24時間後にキーを自動で削除する。Checkout.comも、既定で24時間で失効する。ただし、Squareは、CreatePaymentのキーの保持期間を公開していない（開発者フォーラムでの回答）。保持期間は、プロバイダごとに確認が必要である。

## 参照

- [Stripe: Idempotent requests](https://docs.stripe.com/api/idempotent_requests)
- [Mastercard Processing: Idempotency](https://developer.mastercard.com/mastercard-processing-credit/documentation/api-basics-section/idempotency/)
- [Checkout.com: Retry a payment](https://checkout.com/docs/payments/manage-payments/retry-a-payment)
- [Square Developer Forums: How long are idempotency keys retained for the CreatePayment endpoint?](https://developer.squareup.com/forums/t/how-long-are-idempotency-keys-retained-for-the-createpayment-endpoint/28303)

## 確認できていない項目

- **動画の本文。** 要約を作ったGeminiの出力が正しいかは、動画を見ていないので確かめていない。要約自身が不正確になりうると注記している。
- **複式簿記の台帳、スマートルーティング、UPI・Pix・FedNowの扱い。** 要約に名前があるだけで、動画での説明の深さも、各仕組みの現在の状況も、確認していない。
- **「ちょうど1回」の主張。** 要約の冒頭は、ちょうど1回の正確さを掲げている。しかし、外部のPSPや銀行を含む経路で、技術的に1回だけ実行されることを保証するのは難しい。実際には「最低1回の配信」と「冪等な処理」の組み合わせで、効果を1回にする、というのが一般的な整理である（verification.mdの項目4）。要約が、これをどう説明しているかは分からない。
