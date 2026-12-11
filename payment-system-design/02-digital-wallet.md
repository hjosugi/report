# Digital Wallet: 投稿とAI添削の読み解き

**中心になる考え方は「不変のledger（台帳）を真実にし、残高はそこから作った値としてwalletの行に持つ」こと。** 内部の送金は1つのDB transactionで同期的に終わらせ、外部（PSP・銀行）が絡む入出金は「pending状態を持つ手続き」として扱う。Kafkaは、commitのあとの通知に使う。

調査日 2026年12月6日（日本時間）。対象は、Hello Interviewの「Design a Digital Wallet」ページにある、Staff区分の投稿と、そのコメントスレッド。AI添削は「AI generated and may contain errors」の注記付きなので、検証できる主張は[verification.md](verification.md)で確認した。ページのURLは、手元の添付に含まれていなかったため、リンクしていない。

## 投稿の内容

投稿者の設計は次のとおり。

- 操作ごとに`requests`の行を作り、残高・認証・walletの有効性・不正の検査をする。通ったら`transactions`を作る。
- 入金・出金は、相手を`external`という既定のwalletにして2行を作る。送金は、両方のwalletの2行を作る。
- `transactions`の作成、状態更新、残高更新を1つのDB transactionにして、`SELECT ... FOR UPDATE`で行をロックする。
- 冪等性キーを`requests`に保存する。TTLは1分。
- 直近20件はキャッシュするか、`createdAt`と`walletId`のindexで引く。3か月より古いデータはS3に移す。
- 長い手続き（銀行の取り消しなど）はTemporalで管理する。
- 10 millionの同時transactionのため、walletIdのハッシュでshardする。読み取りはreplicaも使う。

## AI添削が見つけた4つの問題

| 問題 | 何が困るか | 直し方 |
| --- | --- | --- |
| 非同期処理と強い一貫性が矛盾している | Kafkaとworker経由で書くなら、受付の応答の時点で残高に反映されていない。「1秒以内に反映」を満たせない | 残高を変える更新は、応答の前に同期で終える。非同期にするのは、commit後の通知と再試行だけ |
| 外部のお金の移動が内部のledgerと不可分になっていない | 残高を増やしたあと、PSPの課金が失敗・取り消しになると、実在しないお金を使える | 保留の残高を分ける。確認が取れてから使える残高に移す |
| 送金のロック順が決まっていない | 逆方向の送金が同時に来ると、deadlockや再試行の連続になる | wallet IDの昇順でロックする |
| 規模の見積もりが要件と対応していない | 「10 million同時」が、毎秒の書き込み数・shard数・PSPの上限に落ちていない。1つの人気walletは1行のロックで直列になる | TPSに直して見積もる。外部PSPの上限が先に効くことも言う |

良い点は3つ。取引を対の行で残す会計の形、`FOR UPDATE`で同時書き込みを守る発想、冪等性キーと照合を別の仕組みとして挙げていること。

## 投稿者のその後の案と、添削の訂正

投稿者は、添削を受けて追加の案を書いた。それに対する訂正が、設計の核心をよく表している。

| 投稿者の案 | 添削の訂正 | このレポートの確認 |
| --- | --- | --- |
| Kafkaを真実の源にして、DBは最終的に一致すればよい | walletでは、台帳DBが真実の源。Kafkaはcommit後の伝播に使う | 同意する。キューを先に書くと、残高が最終的整合になり、強い一貫性と両立しない |
| 残高の更新にRedisのロックを使う | DBの行ロックがすでにあるなら、Redisのロックは足さない。調停役が2つになり、かえって危ない | 同意する。調停はDBだけにする |
| 残高はtransactionsから都度計算する | 監査には向くが、人気walletでは重く、アーカイブ後は計算できない。行に実体化した残高を持つ | 同意する。台帳と残高を同じtransactionで更新し、照合で一致を確かめる |
| 直近の履歴を速く出すためにshardする | `(wallet_id, created_at desc)`のindexと、時間でのパーティションが先。shardは書き込み・容量・運用の限界のためのもの | 同意する |
| 残高はreplica、履歴はprimaryから読む | 書き込み直後の残高が見える必要があるので、残高はprimary（leader）から読む | 方向が逆だった。下の「読み取りの振り分け」を見る |
| PSPがtimeoutしたら、再試行する | 盲目的に再試行しない。先に冪等性キーかPSPの取引IDで状態を確認する | 同意する。ただし確認の方法はPSPごとに違う（verification.mdの項目5） |
| 冪等性キーのTTLは1分 | 添削は、後半の質問で「1分は決済の再試行には短すぎるだろう」と指摘した。10分後や、モバイルの再接続後に再試行されたらどうするか、と問うている | 同意する。主要な決済APIは24時間前後（項目7） |
| 残高のロック順は、wallet IDを並べ替える | 正しい。deadlockの修正になる | 添削のSQLには`ORDER BY`がなく、順序が保証されない（項目6） |

## deadlockを防ぐ: 同じ順でロックする

![上段はT1がAをロックしてBを待ち、T2がBをロックしてAを待つ、互いに待つ状態。下段はどのtransferもwallet_idの昇順でロックするので、T2はAを待つだけで進める](diagrams/wallet-lock-order.svg)

上段のように、片方がA→B、もう片方がB→Aの順で取ると、互いに相手のロックを待って進まない。どの送金も昇順で取れば、待ち合いの輪ができない。

ただし、`SELECT ... WHERE wallet_id IN (:a, :b) FOR UPDATE`と書くだけでは、**ロックを取る順序は保証されない**。`ORDER BY wallet_id`を付ける。それでもdeadlockの報告がありうるので、検出したら再試行する作りにする。確認の内容と修正のSQLは、verification.mdの項目6にある。

## 残高を3つに分ける

![外部の銀行・PSPからpending_incomingを経てavailable_balanceへ。出金はavailable_balanceからpending_outgoingを経て外部へ。失敗したときは元に戻す](diagrams/wallet-balance-buckets.svg)

- `available_balance`: 今使えるお金。
- `pending_incoming`: 申請したが、PSPの確認待ちの入金。
- `pending_outgoing`: 出金のために確保したが、まだ決済されていないお金。

入金$100の例では、申請の時点で`available`は0、`pending_incoming`は100。PSPが確認したら、`available`が100、`pending_incoming`が0になる。出金$40は、申請したときに`available`から`pending_outgoing`へ40を移す。成功したら`pending_outgoing`が40減る。失敗したら`available`に戻す。**確認が取れる前の入金は使わせない**。これが、PSPの取り消しで残高が嘘になるのを防ぐ。

## 読み取りの振り分けとshard

![Wallet Serviceから、新しさが必要な読み取りはPrimaryへ、遅れてよい読み取りはReplicaへ。下段はwallet_idのハッシュでshardに分け、2つのshardにまたがる送金は同じshardに置くか、sagaにする](diagrams/wallet-read-routing-sharding.svg)

読み取りは、新しさが必要かどうかで分ける。

- primaryから読む: 残高、書き込み直後の履歴、冪等性の確認。
- replicaから読む: 古い履歴、分析、レポート、管理画面。

添削は「書き込み後の成功した読み取りは、primaryで即座にコミット済みの残高を返す」という言い方を勧めている。「1秒以内」のような曖昧な目標より、どのpathが何を保証するかを書く。

shardは、walletIdのハッシュで分ける。1つのwalletに関するledger・残高・履歴は同じshardに置くと、単一walletの操作が1つのローカルtransactionで済む。**難しいのは、2つのshardにまたがる送金。** 選択肢は3つ。

1. 同じshardに置く（よく取引する相手を近くに置く）。
2. 分散transaction（2PC）。可用性と運用が重くなるので、基本は避ける。
3. saga。送り手のshardで確保し、受け手のshardで入金し、調整役が状態を持つ。

添削の助言は、最初は1つのprimary（とreplica、indexの工夫、時間パーティション）で始め、書き込みの限界が来てからshardする、というもの。

## 状態機械

投稿者は、リクエストと取引の両方に多くの状態を書いた。添削は「重なる状態が多いと混乱する。リクエストは手続きの状態を単純に保ち、お金の意味は取引の状態に置く」と述べ、最後に次の形を示した（AI添削の案で、確認済みの標準ではない）。

| 対象 | 状態 |
| --- | --- |
| リクエスト | INITIATED → PROCESSING → COMPLETED / FAILED / CANCELLED |
| 内部の送金（ledgerの行） | PENDING → POSTED / FAILED。POSTEDからDISPUTEDへ進むこともある |
| 外部からの入金 | PENDING → PSP_PENDING → SETTLED / FAILED / EXPIRED。あとで紛争になればSETTLED → DISPUTED |
| 出金 | PENDING → RESERVED → PSP_PENDING → SETTLED / FAILED。失敗したら、補正の行で確保を解放する |

## 紛争・返金: 元の行を書き換えない

取引が紛争になったとき、完了済みのledgerの行を経済的に書き換えない。元の行はそのまま残し、状態やメタデータで「紛争中」と示す。そして、REVERSAL、REFUND、ADJUSTMENTのような**補正の行**を追加し、残高はそこから更新する。履歴を見れば「なぜ残高が変わったか」が説明できる。監査の証跡が残り、あとから残高の変化を再現できる。

紛争のとき、利用者がすでにお金を使っていたら残高がマイナスになりうる。添削は、これを「マイナスを許すか、walletを凍結するか、債権回収の手続きにするか」という未解決の問いとして挙げている。

## CQRS・イベントソーシングは、どこまで使うか

添削の助言は「3つのパターンを混ぜない。この題材では1つに決める」だった。

- **既定: 台帳（Postgres）が真実、残高は実体化した値、Kafkaはcommit後の通知。** 内部の送金は、残高の更新、ledgerの行、requestの状態を1つのDB transactionで同期的に書く。
- 完全なイベントソーシング（イベントが真実で、残高はそこからの射影）は、どの順序で・何度でも再生でき、読み取りモデルを作り直したいときに向く。代わりに、walletごとの順序、重複排除、復旧、読み取りの遅れを全部自分で設計する。
- 照合が残高のずれを直す場合、残高を黙って書き換えず、ADJUSTMENTやREVERSALの補正の行を足して、そこから残高を更新する。添削は、照合は「まれなずれを見つけるもの」で、日常の修正手段にしないよう述べている。

イベントソーシングの向き不向きは、スレッドの助言をもとに整理した。一般的な判断の話で、一次資料で確認したものではない。

## 規模が上がると出てくる課題

添削は、投稿者の設計がまだ触れていない点を挙げた。

- primaryから読む設計では、primaryが詰まりうる。書き込みのIOPS、人気walletの行ロック、レプリケーションの遅れ、WALの量、failoverの時間、バックアップと復旧の限界。
- shardしても、1つの非常に人気なwalletの直列化は消えない。
- PSPの上限、timeout、webhookの信頼性、精算の遅れが、DBより先に効くことがある。
- ledgerは増え続ける。保持とアーカイブの方針が要る。
- cashback、escrow、予約払い、分割払い、多通貨を足すと、状態とledgerの種類が増える。

## 英語で答える（Google面接の練習用）

### 2-min English answer

A wallet is an internal money ledger. Balances must be correct. Retries must not charge twice. Every move must be auditable.

My key idea is simple. The ledger is the source of truth. The balance is a materialized value on the wallet row. I update both in the same database transaction.

A transfer between two wallets is synchronous. I lock both wallet rows in sorted wallet ID order. I check the balance. I insert one transaction row and two ledger entries. I update both balances. Then I commit. Either both change or neither does.

Add money and withdraw use an external PSP. That call is outside my transaction. So I use pending balances. For a withdraw, I move money from available to reserved first. When the PSP confirms, I finalize. If it fails, I move the money back.

Every money API needs an idempotency key. I store it in the database with a request hash. I do not rely on Redis alone.

I use Postgres first. I add read replicas for old history. I read balances from the primary. I shard by wallet ID only when write volume needs it. Cross-shard transfers are the hard part. I would place related wallets together, or use a saga.

### Clarifying questions

- What is the peak TPS for transfers? How many balance reads per second?
- Is a wallet in one currency? Can users hold many currencies?
- Do top-ups credit money at once, or after PSP confirmation?
- How fast must a balance show a new transfer? (My default: at once, from the primary.)
- Do we need disputes and refunds in scope?

### Requirements

- Functional: create wallet, top up, withdraw, transfer, get balance, list recent transactions.
- Non-functional: no double spend. Strong consistency for internal balances. Idempotent APIs. Full audit trail. Concrete latency goals, such as balance read p99 under 200 ms and transfer confirm under 500 ms.

### High-level design

Load balancer, stateless wallet service, Postgres (wallets, transactions, ledger entries, payment orders, idempotency keys), PSP layer, Kafka for events after commit, reconciliation workers.

### Deep dive 1: transfer and locks

One DB transaction. Lock wallet rows in sorted order. Check the sender balance. Insert one transaction and two ledger entries. Update both balances. Commit. On a deadlock or a serialization error, retry.

### Deep dive 2: external money and pending balances

I keep available, pending incoming, and pending outgoing. A top-up is not spendable until the PSP confirms. A withdraw reserves money first. A PSP timeout leaves the transaction in PENDING. Before I retry, I check the PSP result by the idempotency key or the PSP transaction ID. A webhook or reconciliation resolves it.

### Deep dive 3: scale

First, one primary, replicas, and an index on (wallet_id, created_at desc). Then partition the ledger by time. Then shard by wallet ID. A very hot wallet still serializes on one row. External PSP limits can be tighter than the database. For cross-shard transfers, I colocate wallets, or I use a saga. I avoid 2PC.

### Tradeoffs

- Materialized balance is fast to read. But I must keep it equal to the ledger. Reconciliation checks this.
- Strong consistency costs availability and scale. I accept that for balances.
- Sharding adds the cross-shard transfer problem.

### Failure cases

- The client retries after a crash. The idempotency key returns the same result.
- The PSP times out. The transaction stays PENDING. I check before I retry.
- A duplicate webhook arrives. I drop it by the provider reference.
- Reconciliation finds a mismatch. I add a compensating entry. I do not edit the old entry.
- Two opposite transfers arrive together. Sorted lock order prevents a deadlock.

## 練習問題

1. 「残高はledgerから都度計算する」と言われたら、どう答えるか。どんな条件なら成り立つか。
2. 人気のwallet（1秒に数千件）の更新が直列になる。どう減らすか。（行を分ける案、キューで束ねる案の長所と短所）
3. 出金の途中でPSPがtimeoutした。`available`・`pending_outgoing`・ledgerの行は、それぞれ今どうなっているか。
4. 2つのshardにまたがる送金を、sagaで書く。途中で受け手のshardが落ちたとき、送り手の残高はどうなるか。
5. 冪等性キーのTTLを決める。短すぎると何が起き、長すぎると何が困るか。
6. primaryのfailover中にクライアントが再試行した。同じ送金が2回走らないことを、どう保証するか。
7. materialized balanceが壊れた。ledgerから再計算するのに、どれだけかかるか。止めずにずれを検出するには。
8. 紛争のとき、利用者がもうお金を使っていた。残高のマイナスを許すか、凍結するか。
9. 複数リージョンで、残高の強い一貫性と低いレイテンシを、どう両立するか。
