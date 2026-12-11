# 支払いの配分: 複数の支払い元に分ける設計

**1回の支払いを、優先順位に従って複数の支払い元（Points・Wallet・Card・Bank）に分ける設計案。** 配分の計算は副作用のない関数にし、確保は「内部が先、外部が後、戻しにくいものほど最後」の順で行う。途中で失敗したら、次の支払い元で作り直すか、逆順に解放して失敗にする。

調査日 2026年12月6日（日本時間）。**このファイルは、他の3つと違って、スレッドの添削ではなく、私が組み立てた設計案である。** 対象は、Hello Interviewの出題「Design a Payment Processing System with Credit Points Distribution」（PayPay、Senior、2026年7月）。出題ページにはコミュニティの解答がなかった。問題文の細かい条件は、このレポートの作成時には再取得していない。そのため、次の前提を、すべて**私の仮定**として置いた。ページのURLは、検索で見つからなかったため、リンクしていない。

## 置いた前提（仮定）

- 題名の「Credit Points Distribution」を、1回の支払いを複数の支払い元に配分する意味に読んだ。ポイントの付与（還元）の意味ではない、と仮定している。
- 支払い元は4種類とした。Points（内部）、Wallet（内部）、Card（外部）、Bank（外部）。
- 優先順位は、この順番に固定した。実際の優先順位は、事業者のルールや利用者の設定で決まる。
- 検証できる一次資料は、この設計案にはない。**面接の練習用の叩き台として読む。**

## 配分の計算: 副作用のない関数

![5,000円の支払いを、Pointsの1,200円、Walletの2,000円、Cardの1,800円に分ける。表には各支払い元の使える額と使う額が並ぶ](diagrams/distribution-allocation.svg)

各支払い元について、`使う額 = min(残りの額, 使える額)`を、上から順に取る。`使える額 = min(残高, 上限)`で、上限はポイントや加盟店のルールで決まる。

この計算は、入力（支払い額と各残高、ルール）だけで結果が決まる関数にする。DBも外部も触らない。メリットは3つある。テストが簡単。同じ入力で同じ答えが出る。再計算するときに、前回の結果に引きずられない。

計算結果は、`payment_legs`（支払いの1本ずつの脚）として保存する。作り直すときは、`plan_version`を1つ上げる。

## 確保の順序: saga

![Planを保存し、内部を確保し、外部に与信を取り、captureして完了する。失敗したら、次の支払い元があれば再planし、なければ逆順に解放してFAILEDにする](diagrams/distribution-saga.svg)

1. **Plan**: 配分を決めて保存する。
2. **Reserve（内部の確保）**: PointsとWalletを、**1つのローカルDB transactionで**確保する。確保には期限（TTL）を付ける。
3. **Authorize（外部の与信）**: Cardを与信する。Bankから引き落とす場合は、外部の中でも最後に置く。戻すのが一番難しいからである。
4. **Capture（確定）**: すべての脚が確保・与信できてから、holdを確定し、cardをcaptureする。**captureは戻れない点なので、始めたら、成功するまで再試行して必ず終える。**
5. 完了。

順序の理由は、「失敗しやすく、戻しやすいものを先に、戻しにくいものを後に」である。内部の確保は、同じDBなので、失敗しても確実に戻せる。外部は、戻すのに別の呼び出し（voidや返金）が要り、それ自身が失敗しうる。

**失敗したとき:**

- 残高不足、decline、timeoutが起きたら、`plan_version`を上げて、残りの額を次の支払い元で再planする。
- 残る支払い元がなければ、確保と与信を**逆順に**解放して`FAILED`にする。

**落ちたとき:**

- 状態はDBにあるので、orchestratorが落ちても続きから再開できる。
- 確保にはTTLがあるので、誰も続けなくても、期限切れで解放される。

**冪等性:**

- 外部の呼び出しには、脚ごとに安定した冪等性キーを渡す（`payment_id`と`leg_id`から作る）。再試行しても、同じキーなので二重に与信されない。
- timeoutは「不明」として扱い、結果が分かるまで、確保を解放も確定もしない。確認の方法はPSPごとに違う（verification.mdの項目5）。

## アーキテクチャとデータの置き方

![Client、API Gateway、Payment Service（冪等性）、Plan Engine、user_idでshardされたPostgres、PublisherのCDCまたはpoller、Kafka、外部adapterのWorkers、PSPとBankの流れ](diagrams/distribution-architecture.svg)

- **user_idでshardする。** PointsとWalletが同じshardに載るので、内部の確保が1つのローカルtransactionで済む。分散transactionを使わなくてよい。
- Postgresの中に、points、wallet、plan、outboxを置く。状態の変更とイベントを同じtransactionで書く（01の「outbox」と同じ形）。
- Publisher（CDCかpoller）がKafkaに送る。Workersが外部のadapterを呼び、結果をDBに書き戻す。新しいイベントは、outbox経由で出す。
- 照合: 毎日、PSPやbankのレポートと台帳を突き合わせる。
- Kafkaはcommit後の配信であり、正しさの根拠はPostgresの状態である。

主なテーブルは次の6つ。

| テーブル | 役割 |
| --- | --- |
| `payments` | 支払い全体の状態、`plan_version`、冪等性キー |
| `payment_legs` | 支払い元ごとの1本の脚。額、状態、外部の冪等性キー、期限 |
| `wallets` | 残高。`available`と、確保中の額 |
| `point_lots` | ポイントのかたまり。付与額、残り、`expires_at` |
| `ledger_entries` | 追記型の台帳。確保・確定・解放・補正の行 |
| `outbox_events` | commit後に送るイベント |

**ポイントはlot（かたまり）で持つ。** 期限が近いものから使う設計にすると、`expires_at`の昇順で消費できる。ロックの順序は、先にwallet、次にlotを`(expires_at, lot_id)`の順にする。どの支払いも同じ順で取れば、deadlockが起きない（02の「deadlockを防ぐ」と同じ考え方）。

## 英語で答える（Google面接の練習用）

### 2-min English answer

I read this as a split payment. One payment is paid from several sources. The sources are points, wallet, card, and bank. I say this assumption first, and I confirm it with the interviewer.

I split the work in two parts. First, a pure function makes the plan. For each source, use equals the smaller of the remaining amount and the usable amount. I go from the top of the priority list. I save the plan as payment legs.

Second, a saga carries out the plan. I reserve the internal sources first, in one local DB transaction. Points and wallet live on the same shard, so this is easy. Then I authorize the card. A bank debit is last, because it is hard to undo. Then I capture. Capture is the point of no return. I retry it until it finishes.

If a step fails, I plan again with the next source. If no source is left, I release in reverse order and mark the payment as failed. Every external call has a stable idempotency key for each leg. Every hold has a TTL.

All state is in the database. An outbox sends events to Kafka after commit. A daily reconciliation job compares our ledger with the PSP and bank reports.

### Clarifying questions

- Is the priority order fixed, or can the user choose it?
- Are there caps? For example, a maximum share for points, or a rule per merchant.
- Do points expire? Which lot do we use first?
- Do we need to refund a split payment? To which source does the money go back?
- What is the peak TPS? Do users have many wallets?

### Requirements

- Functional: create a payment, split it by priority, hold and capture each part, cancel and release, show status, refund.
- Non-functional: no double charge. No partial payment that stays open. Idempotent APIs. Full audit trail. Low latency for the internal path.

### High-level design

Client, API Gateway, Payment Service, Plan Engine (pure function), Postgres sharded by user_id (payments, payment_legs, wallets, point_lots, ledger_entries, outbox_events), Publisher, Kafka, Workers with PSP and bank adapters, reconciliation job.

### Deep dive 1: the plan

The plan is a pure function of the amount, the balances, and the rules. It has no side effects. I save it with a plan_version. A re-plan bumps the version. Old legs that are not used are released.

### Deep dive 2: the saga and the order of steps

Reserve internal sources in one local transaction. Authorize external sources. Put the hardest to undo last. Capture only after every leg is held. Capture is retried until it succeeds. Before capture, any failure rolls back in reverse order. Holds expire by TTL, so a crash does not lock money forever.

### Deep dive 3: points and concurrency

Points are stored in lots with expires_at. I consume the earliest expiry first. I lock the wallet first, then the lots in order of (expires_at, lot_id). All payments use the same lock order. So there is no deadlock. I shard by user_id, so all of this stays in one shard.

### Tradeoffs

- Sharding by user_id keeps the internal reserve local. But a transfer between two users can cross shards. That is out of scope here.
- A saga avoids distributed locks and scales well. But it is not atomic. I need compensation and TTLs.
- A fixed priority is simple. But users may want to choose. A plan function makes it easy to change the rule.

### Failure cases

- The card is declined. I re-plan with the next source, or I release and fail.
- The card call times out. The result is unknown. I keep the holds and I check by the leg key. I do not capture yet.
- The orchestrator crashes in the middle. State is in the DB. A new worker resumes. If no one resumes, the TTL releases the holds.
- Capture fails halfway. I retry the failed legs with the same keys until they succeed.
- The same request arrives twice. The idempotency key returns the saved result.

## 練習問題

1. 優先順位が「ユーザーが選べる」になった。plan関数のどこを変えるか。saga側は変わるか。
2. Cardのcaptureが成功し、Bankのcaptureが失敗した。戻れない点を越えている。どう扱うか。
3. 返金のとき、どの支払い元に戻すか。ポイントは、期限切れのlotにどう戻すか。
4. 確保のTTLを決める。短すぎると何が起き、長すぎると何が困るか。
5. user_idでshardすると、友達間の送金や、グループの割り勘はどうなるか。
