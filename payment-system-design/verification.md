# コメントの主張とSQLの検証

**Hello InterviewのAI添削には「AI generated and may contain errors」という注記がある。実際に、そのまま使うと誤りになる主張が7つあった。** 公式ドキュメントや一次に近い資料で確認できたものを、確認できた範囲で書く。確認できなかったものは、最後の表に分けた。

調査日 2026年12月6日（日本時間）。

## 結果の一覧

| # | 添削・コメントの主張 | 結果 | 直し方 |
| --- | --- | --- | --- |
| 1 | `UPDATE ... SET ... WHERE ... LIMIT N`で行を確保する | **誤り。** PostgreSQLのUPDATEに`LIMIT`句はない | CTEで`LIMIT`付きの`SELECT`を作り、`UPDATE ... FROM`で更新する |
| 2 | REPEATABLE READの中で`FOR UPDATE SKIP LOCKED`を使う | **再試行の説明が足りない** | serialization failureのときに、transaction全体をやり直す |
| 3 | outboxを`id > cursor`でpollingして読む | **取りこぼすことがある** | CDCを使う。またはgapと遅れてcommitされる行を扱う |
| 4 | Debeziumで「ちょうど1回」を有効にする | **既定ではない。** 前提が多い | 少なくとも1回の配信と、冪等な消費者で設計する |
| 5 | 再試行の前に、プロバイダへ「冪等性キーで取得」する | **プロバイダ依存。** 取得APIがないところもある | プロバイダごとの確認方法をadapterに持たせる |
| 6 | `WHERE wallet_id IN (a, b) FOR UPDATE`で、順序を決めてロックする | **順序の保証がない** | `ORDER BY wallet_id`を付ける。それでも再試行を入れる |
| 7 | 冪等性キーのTTLは1分 | **短すぎる** | 24時間以上にする。永続の保存先に置く |

## 1. `UPDATE ... LIMIT`は、PostgreSQLでは使えない

添削は、精算バッチの行の確保を、`UPDATE ... SET ... WHERE ... LIMIT N`の形で書いた。PostgreSQLの公式ドキュメントは、UPDATEに`LIMIT`句がないと述べ、回避策として、`LIMIT`付きのCTEと`ctid`での自己結合を挙げている。[PostgreSQL: UPDATE](https://www.postgresql.org/docs/current/sql-update.html)

直した形は次のとおり。バッチ内の行を確保しつつ、他のworkerが確保している行は飛ばす。

```sql
-- Claim up to :n AUTHORIZED rows for one settlement batch.
WITH picked AS (
  SELECT payment_id
  FROM payments
  WHERE status = 'AUTHORIZED'
    AND authorized_at <= :cutoff_at
    AND batch_id IS NULL
  ORDER BY authorized_at, payment_id
  LIMIT :n
  FOR UPDATE SKIP LOCKED
)
UPDATE payments p
SET status = 'SETTLING',
    batch_id = :batch_id,
    row_version = p.row_version + 1,
    updated_at = now()
FROM picked
WHERE p.payment_id = picked.payment_id;
```

`UPDATE ... FROM`は、PostgreSQLの拡張として使える（同じ公式ページ）。処理業者ごとにバッチを分けるには、`payments`に処理業者を表す列が要る。添削のスキーマには、その列がなかった。

**検証の範囲:** PostgreSQL本体のパーサ（Pythonの`pglast` 8.9）で、上のSQLが構文として通ることと、元の`UPDATE ... LIMIT`が`LIMIT`の位置で構文エラーになることを確認した。**実際のDBでの実行、ロックの挙動、性能は試していない。**

## 2. REPEATABLE READと`SKIP LOCKED`

添削は、精算の行の確保を「1つのrepeatable read transactionの中で、`FOR UPDATE SKIP LOCKED`」と書いた。PostgreSQLの公式ドキュメントでは、repeatable readのtransactionは、serialization failureで失敗しうるので、アプリはtransaction全体を最初からやり直す準備が要る。同じページによると、`SELECT FOR UPDATE`は、開始後に他のtransactionが更新してcommitした行に当たると、`could not serialize access due to concurrent update`のエラーになる。[PostgreSQL: Transaction Isolation](https://www.postgresql.org/docs/current/transaction-iso.html)

また、`SKIP LOCKED`の公式の説明では、ロック中の行を飛ばすと「データの一貫しないビュー」になり、汎用の処理には向かず、複数の消費者がキューのような表を読むときのロック競合を避ける用途に使える。[PostgreSQL: SELECT](https://www.postgresql.org/docs/current/sql-select.html)（公式ページ本体の取得はできず、検索結果に出た同ページの本文で確認した）

つまり、確保の処理には、再試行を入れる必要がある。また、`SKIP LOCKED`の「飛ばす」性質は、バッチの中身を決める用途なら許容できる、というのが、このレポートの整理である（公式ドキュメントの記述ではない）。READ COMMITTEDにすれば再試行が要らなくなるか、は検証していない。

## 3. outboxの`id > cursor`は、取りこぼすことがある

添削は、pollingの代替案として、単調な`event_id`のカーソル（`event_id > last_seen`）を使うよう述べた。

問題は、連番（sequence）の値が**INSERTの時点**で割り当てられるのに対し、行が**見えるようになるのはcommitの時点**であること。2つのtransactionがあり、先に小さいidを取った側が遅れてcommitすると、読む側は大きいidまで進んだあとに、小さいidの行を永久に飛ばす。

- Debeziumのoutboxに詳しいGunnar Morlingは、並行するtransactionがそれぞれoutboxのメッセージを出す場合、outboxの表での順序が、実際のcommit順と同じとは保証できない、と述べている。より良い解決として、ログ型のCDCを挙げている。[Revisiting the Outbox Pattern](https://www.morling.dev/blog/revisiting-the-outbox-pattern/)
- 同じ読み取りの形（`id > last_seen`）について、連番にgapが生じ、埋まらない場合があると述べた記事もある。[Fun with MVCC](https://tech.precisionnutrition.com/postgres/databases/2020/03/06/fun-with-mvcc)
- 対策として、トランザクションIDを使った方法を紹介する記事もある。[Ordering in Postgres Outbox](https://event-driven.io/en/ordering_in_postgres_outbox/)

結論: pollingを使うなら、`id > cursor`だけでは足りない。CDCを使うか、まだ見えていないtransactionがないことを確かめる仕組みを足す。

## 4. Debeziumの「ちょうど1回」は、既定の保証ではない

添削は、DebeziumのCDCについて「Kafka ConnectでidempotentなKafka producerとexactly-once semanticsを有効にする」と書いた。

- Kafka Connectのexactly-onceサポート（KIP-618）の提案文書は、ほとんどのsource connectorについて、フレームワークが提供するのは少なくとも1回の配信で、workerが途中で止まると重複して書かれうる、と説明している。[KIP-618](https://cwiki.apache.org/confluence/display/KAFKA/KIP-618:+Exactly-Once+Support+for+Source+Connectors)
- Kafkaの設定`exactly.once.source.support`の既定値は`disabled`。有効にするには、クラスタの全workerで設定を変える必要がある（既存のクラスタでは、まず`preparing`、次に`enabled`）。[Kafka Connect Configs](https://kafka.apache.org/44/configuration/kafka-connect-configs/)
- KIP-618の提案文書には、このサポートを有効にしても、source connectorによっては、exactly-onceを提供できないことがある、と書かれている。
- Debezium側では、KIP-618への対応を検討する課題（[DBZ-5467](https://issues.redhat.com/browse/DBZ-5467)）と、exactly-once配信のドキュメント化の課題（[DBZ-9230](https://issues.redhat.com/browse/DBZ-9230)、3.3.0.Alpha1で完了）が確認できた。

**確認できていない点:** DebeziumのPostgreSQLコネクタが、現在のバージョンで、exactly-onceをどこまでサポートするか、は確認していない。

結論: outbox + CDCの設計は、少なくとも1回の配信を前提にして、消費者を冪等にする。「ちょうど1回」は、有効にできれば追加の保証、という位置づけにする。

## 5. 「冪等性キーで取得」は、プロバイダによって違う

添削は、タイムアウトしたら、再送の前に「プロバイダの冪等性キーによる取得（get by idempotency key）」を試すよう述べた。

- **Stripe**: 同じキーで再試行すると、最初のリクエストの応答がそのまま返る（API v1。500エラーも含む）。キーだけで応答を引く別の取得APIは、確認した範囲のドキュメントにはない。キーは24時間以上経つと削除されうる。[Stripe: Idempotent requests](https://docs.stripe.com/api/idempotent_requests)
- **Square**: 結果が不明なときは、同じキーで同じリクエストを再試行する。[Square: Understanding the Essentials: Idempotency](https://developer.squareup.com/blog/understanding-the-essentials-idempotency)。開発者フォーラムでは「キーだけで読み取る専用の取得はない」との回答があった。[Square Developer Forums](https://developer.squareup.com/forums/t/question-about-idempotency-key-on-payments/28309)（フォーラムの回答で、公式ドキュメントではない）
- **Mangopay**: 24時間以内のキーであれば、キーで元の応答を取得するGETがある。[Mangopay: Idempotency](https://docs.mangopay.com/api-reference/overview/idempotency)

したがって、「取得してから再送」を一律の手順にはできない。プロバイダごとに、(a) 同じキーで再送する、(b) 自分の参照IDやプロバイダの取引IDで状態を引く、(c) 専用の取得APIを使う、のどれかを選ぶ。adapterの能力として持たせる。

## 6. ロック順: `IN`は順序を保証しない。`ORDER BY`を付ける

添削の転送のSQLは、`SELECT * FROM wallets WHERE wallet_id IN (:from, :to) FOR UPDATE`の形で、文章では「wallet IDの昇順でロックする」と述べている。

- PostgreSQLのメーリングリストでは、IN句の並び順にロックしなければならない義務はない、という回答がある。[pgsql-general: Select for update / deadlock possibility?](https://postgresql.org/message-id/CAMkU%3D1yMtsFnmh4uVYUf21mRCcikCOwdfm9M6rJAeBJ_T9eHcQ%40mail.gmail.com)
- 同じリストで、Tom Laneは、行ロックの順序をそろえるには、`SELECT FOR UPDATE`に`ORDER BY id`のような句を足せばよい、ただし自分ならデッドロック時の再試行も入れる、と回答している。[pgsql-general](https://postgresql.org/message-id/32466.1514906580%40sss.pgh.pa.us)
- 一方で、`ORDER BY`を付けても、デッドロックが起きたという報告がある（原因は、確認した範囲では分からなかった）。[pgsql-novice: SELECT FOR UPDATE with ORDER BY](https://www.postgresql.org/message-id/CAJ8QyM3AiiMAaLYEtX8hMkwHOBr5L5BDj5z-W4sYWC8moTr9qQ%40mail.gmail.com)

いずれもメーリングリストの回答で、公式ドキュメントの規定ではない。直した形は次のとおり。

```sql
-- Lock both wallets in a fixed order. Retry if a deadlock is detected.
SELECT wallet_id, available_balance
FROM wallets
WHERE wallet_id IN (:a, :b)
ORDER BY wallet_id
FOR UPDATE;
```

より確実にしたいときは、2つの行を、`wallet_id`の小さい方、大きい方の順に、別々のSELECTでロックする、という方法もある（このレポートの提案で、上の資料に書かれた方法ではない）。どちらの形でも、**デッドロックの検出時には、transaction全体を再試行する**。構文は、2.と同じく`pglast`で通ることを確認した。

## 7. 冪等性キーのTTL

投稿者の設計では、冪等性キーのTTLは1分だった。添削も、後半の質問で、1分は短すぎるだろうと指摘している。公開されている決済APIは、おおむね24時間前後である。

| API | 保持期間 | 出典 |
| --- | --- | --- |
| Stripe（API v1） | 24時間以上経ったキーを自動で削除しうる | [Stripe](https://docs.stripe.com/api/idempotent_requests) |
| Mastercard Processing | 24時間後に自動で削除 | [Mastercard](https://developer.mastercard.com/mastercard-processing-credit/documentation/api-basics-section/idempotency/) |
| Checkout.com | 既定で24時間で失効 | [Checkout.com](https://checkout.com/docs/payments/manage-payments/retry-a-payment) |
| Mangopay | 24時間 | [Mangopay](https://docs.mangopay.com/api-reference/overview/idempotency) |
| Square（CreatePayment） | 公開されていない（フォーラムの回答） | [Square Developer Forums](https://developer.squareup.com/forums/t/how-long-are-idempotency-keys-retained-for-the-createpayment-endpoint/28303) |

これは、各社が自分のAPIのために決めた値であり、自分の設計の値を直接決めるものではない。自分の設計では、クライアントが再試行しうる最長の時間（モバイルの再接続、夜間のバッチなど）から決める。

## 確認できなかったもの

| 項目 | 状況 |
| --- | --- |
| 動画の本文 | 見ていない。Geminiの要約を読んだだけ（[04](04-global-payment-video.md)） |
| Debezium PostgreSQLコネクタのexactly-onceの現状 | 確認していない（項目4） |
| `READ COMMITTED`にした場合の確保SQLの挙動 | 確認していない（項目2） |
| `ORDER BY`付きでデッドロックが起きる原因 | 確認した範囲では不明（項目6） |
| 修正したSQLの実DBでの実行 | していない。構文を`pglast`で確認しただけ |
| Digital Walletの原ページのURL | 手元の添付になく、検索でも見つけられなかった |
| 支払い配分の出題ページの本文 | 再取得していない。設計は私の仮定（[03](03-payment-distribution.md)） |
| 複式簿記、UPI・Pix・FedNowなどの要約の記述 | 確認していない |
| API Gatewayの記事 | このレポートには含めていない |
