# Payment System: コメントのAI添削を読み解く

**骨格（outbox、DBで強制する状態遷移、冪等性キー）は正しい。ただし、そのまま実装すると壊れる箇所が4つあり、コメントのSQLにも直す点がある。** 修正の方針は「DBに書くのはPayment Serviceだけ、Kafkaに書くのはpublisherだけ、外部呼び出しは必ず同じ冪等性キーで再試行する」の3つに集約できる。

調査日 2026年12月6日（日本時間）。対象は、Hello Interviewの「Design a Payment System」ページにある、投稿者の設計とAI添削のやり取り。AI添削には「AI generated and may contain errors」の注記があるため、答えとして扱わず、検証できるものは[verification.md](verification.md)で確認した。

## 添削が見つけた4つの問題

| 問題 | 何が困るか | 直し方 |
| --- | --- | --- |
| confirm APIが同期と非同期で矛盾している | APIが`AUTHORIZED`を返すのに、実際の承認はworkerが非同期で行う。銀行の応答を待つと200msを超える。待たないと、まだ決まっていないのに`AUTHORIZED`と見える | 受け付けたら`202`と`PROCESSING`を返す。最終状態は、workerが結果を保存してから変える。結果はGETかwebhookで知らせる |
| GatewayがKafkaに直接書く経路がある | DBへの書き込みとKafkaへの書き込みが別々に成功・失敗する。状態がずれる | Kafkaへ書くのはoutboxのpublisherだけにする。状態の変更は必ずPayment Serviceを通す |
| プロバイダ側の冪等性と照合がない | timeoutやworkerの再試行で、承認や精算が2回走る | プロバイダ呼び出しごとに安定した冪等性キーを持つ。DBにも一意制約を置く。日次で照合する |
| 確認APIがカード番号そのものを受け取る | PCIの対象範囲が広がり、漏えいしたときの被害が大きい | 受け取るのはプロバイダが発行するトークンだけにする |

投稿者が良かった点も3つある。プロバイダのトークン化でカード番号を持たないこと、outboxと冪等性キーとDBの状態遷移を組み合わせていること、非同期workerで外部の遅延をAPIから切り離していること。

## 書き込み経路: 誰がどこに書くか

![問題のある構成と修正後の構成の比較。上段はGatewayがKafkaに直接書く。下段はPayment ServiceがDBに書き、CDCまたはpollerのpublisherだけがKafkaに書く](diagrams/payment-write-path.svg)

上段が問題のある構成。Gatewayがoutboxを迂回するので、「DBは更新されたがイベントは出ていない」または逆の状態が起きる。下段が修正後で、書き込みの入口が1つになる。ロードバランスはGatewayがそのまま担当できる。Payment Serviceを複数台にすればよく、Gatewayの役割は変わらない。

## outbox: 同じtransactionで書いて、あとから送る

![Payment Serviceがpaymentsの行とoutboxの行を1つのtransactionでcommitする。PublisherがKafkaに送り、WorkerがPSPを呼ぶ。publisherが送信後に落ちると同じ行をもう一度送る](diagrams/payment-outbox-pipeline.svg)

confirmの処理は、1つのDB transactionの中で次を行う。

1. 冪等性キーが保存済みなら、保存した応答を返して終わる。
2. `payments`の行をロックし、状態が`PENDING`であることを確認する。
3. 状態を`PROCESSING`にし、`row_version`を1つ上げる。
4. 承認の操作を`INITIATED`として`transactions`に書く。プロバイダ向けの冪等性キーもここで決めて保存する。
5. `outbox`に承認依頼のイベントを書く。
6. `202`と`PROCESSING`の応答を冪等性の表に保存する。

publisherは、outboxの行をKafkaに送る。**送信後、記録前に落ちると、同じ行をもう一度送る。** だからKafkaへの配信は「最低1回」であり、重複は必ず起きる前提で作る。workerは`event_id`で重複を捨て、PSPには`provider_idemp_key`を渡して二重請求を防ぐ。

Kafkaのキーは`payment_id`にする。同じ支払いのイベントが同じpartitionに入り、順序が保たれる。`merchant_id`でキーを切ると、大口の加盟店にトラフィックが偏る。コメントの案では、Debeziumを使うCDCを推奨し、使えないときはpollingにする。ただし、**CDCにしても「ちょうど1回」にはならない**。詳しくはverification.mdの項目3と4を見る。

## 状態遷移: DBで強制する

![PENDINGからPROCESSINGへ進み、AUTHORIZEDかDECLINEDに分かれる。AUTHORIZEDからSETTLINGを経てSETTLEDかSETTLEMENT_FAILEDへ進む。PROCESSINGのtimeoutは照合ジョブが扱う](diagrams/payment-state-machine.svg)

許す遷移は`PENDING → PROCESSING → AUTHORIZED / DECLINED → SETTLING → SETTLED`と、精算の失敗側の`SETTLEMENT_FAILED`だけ。更新は、期待する状態と`row_version`を条件に付ける。次の形になる。

```sql
UPDATE payments
SET status = 'AUTHORIZED', row_version = row_version + 1, authorized_at = now()
WHERE payment_id = :id
  AND status = 'PROCESSING'
  AND row_version = :expected_version;
-- 0 rows updated means someone else changed it. Reload and decide again.
```

上の文は、このレポートでの書き方の例で、コメントのSQLそのままではない。重要なのは、不正な遷移をアプリの`if`だけに頼らず、書き込みの条件で止めること。

**timeoutのときは`FAILED`にしない。** 銀行側では成功しているかもしれない。`PROCESSING`のまま残し、照合ジョブがPSPに問い合わせて、承認か拒否に進める。

## 精算（settlement）: 毎日の一括処理

10K TPS規模のとき、「夜10時に全件をスキャンして1つの巨大ファイルを作る」やり方はうまくいかない。コメントの答えは次のとおり。

1. 締め時刻に、処理業者ごとに精算バッチの行を作る。バッチには安定した`batch_id`、締め時刻、状態を持たせる。`(processor, business_date, cutoff)`に一意制約を置くと、10時のジョブが落ちて再実行されても、バッチを二重に作らない。
2. 対象の行を一定件数ずつ確保する。確保した行は状態を`SETTLING`にして、`batch_id`を付ける。これでバッチの中身が固定され、同じ支払いが2つのバッチに入らない。
3. ファイルは、1件ずつ書き出す。メモリに全件を載せない。最後に件数、合計金額、チェックサムを持つマニフェストを付ける。
4. **ファイルを作った時点では`SETTLED`にしない。** 処理業者の確認を受けてから`SETTLED`にする。これが再試行を安全にする。
5. 失敗の境界は処理業者にする。Aが成功してBが失敗したら、Bだけ再試行する。1つのバッチ内で一部だけ受理される場合に備え、バッチの状態と明細の状態を分ける。
6. 再実行は、途中から続けられるようにする。ファイル未作成なら作成から。送信が未完了なら同じ冪等性キーで再送。送信がtimeoutなら、新しいバッチを作らず、`batch_id`やチェックサムで照合する。

コメントのSQLには、そのままでは動かない箇所がある。`UPDATE ... LIMIT`はPostgreSQLの構文として使えない。修正した形は[verification.md](verification.md)の項目1にある。

## 英語で答える（Google面接の練習用）

### 2-min English answer

I start with one goal. A payment must never be charged twice. It must never be lost.

The client calls confirm with a payment token and an idempotency key. The Payment Service writes the payment state and an outbox row in one DB transaction. Then it returns 202 with PROCESSING. It does not call the bank on the request path.

A publisher reads the outbox and sends events to Kafka. I use CDC, or a poller if I cannot run CDC. The Kafka key is payment_id, so one payment keeps its order. Delivery is at least once. So workers must be idempotent.

A worker calls the PSP with a stable provider idempotency key. If the call times out, I do not mark the payment as failed. I keep it in PROCESSING. A reconciliation job asks the PSP for the real result.

The state machine runs in the database. Each update checks the old status and a row version. Settlement runs once a day in batches. Each batch has a batch_id. A payment becomes SETTLED only after the processor confirms it.

### Clarifying questions

- What is the peak TPS? How many payments per day?
- Do we call the PSP directly, or do we send files to a processor?
- Do clients need the final result in real time? Or is polling and webhook fine?
- Which card data do we store? (My default: none. We store tokens only.)
- Is settlement daily? Per processor?

### Requirements

- Functional: create a payment, confirm it, get its status, send webhooks, settle every day.
- Non-functional: no double charge. No lost payment. About 10,000 TPS at peak. p95 under 200 ms for confirm. No card number in our system. Full audit trail.

### High-level design

Client, API Gateway, Payment Service, Postgres (payments, transactions, outbox, idempotency), Publisher (CDC), Kafka, auth workers, PSP, settlement coordinator, reconciliation job. Only the Payment Service writes to the DB. Only the publisher writes to Kafka.

### Deep dive 1: confirm path and idempotency

One transaction writes the state change, the transaction row, the outbox row, and the idempotency row. A retry with the same client key gets the saved 202 response. A same key with a different body is rejected.

### Deep dive 2: external calls

Each PSP call has a stable idempotency key, such as a hash of payment_id and operation type. I store it before I call. I add a unique constraint on (provider, op_type, provider_idemp_key). On timeout, I mark the state as unknown and I reconcile. The way to check the result depends on the PSP. With some PSPs, the check is to retry with the same key.

### Deep dive 3: settlement

At the cutoff, I create one batch per processor. I claim AUTHORIZED rows in chunks and set them to SETTLING. I write the file in a stream and add a manifest with count, total, and checksum. I move rows to SETTLED only after the processor confirms. A unique constraint on (processor, business_date, cutoff) makes the job safe to rerun.

### Tradeoffs

- CDC needs Kafka Connect and DBA support. A poller is simple, but it needs care.
- Async confirm is fast. But the client must poll or use a webhook.
- A daily batch is simple. But money stays in SETTLING for hours.

### Failure cases

- The publisher crashes after sending. The event is sent twice. The worker drops the duplicate by event_id.
- The PSP times out. The payment stays in PROCESSING. Reconciliation resolves it.
- A worker crashes in the middle of a batch. I resume from the saved batch state. The same idempotency keys keep the PSP from acting twice.
- The settlement file upload times out. I do not create a new batch. I check by batch_id and checksum.
- The provider and our ledger disagree. I append a compensating entry. I do not edit the old row.

## 参照

- [Hello Interview: Design a Payment System（コミュニティ問題）](https://www.hellointerview.com/community/questions/payment-batch-processing/cmavpegdk0067ad08ujhdbrjk): 外部の決済サービスで承認し、承認額を確保し、毎日まとめて最終処理する。10,000 TPSを扱う、という問題文。手元の添付にはURLがなかった。問題文と数値（10,000 TPS、日次バッチ）が一致するため、この問題のスレッドだと判断した。ページ本文のスレッドまでは、このURLで再確認していない。
- [PostgreSQL: UPDATE](https://www.postgresql.org/docs/current/sql-update.html): `LIMIT`句がないこと。
- [PostgreSQL: SELECT](https://www.postgresql.org/docs/current/sql-select.html): `SKIP LOCKED`の説明。
