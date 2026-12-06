# 決済システムの設計メモ

**どの設計にも共通する核は、「状態の変更とイベントを同じtransactionで書き、外部の呼び出しは必ず同じキーで再試行し、timeoutは失敗にしないで照合する」こと。** 4つの題材（Payment System、Digital Wallet、支払いの配分、グローバル決済）を、図つきで整理した。AI添削のSQLと主張には、直すべき点が7つあり、確認した結果を[verification.md](verification.md)にまとめた。

調査日 2026年12月6日（日本時間）。

## 4つの題材

| 題材 | 内容 | 図 |
| --- | --- | --- |
| [Payment System](01-payment-system.md) | confirm APIの非同期化、outbox、状態遷移、日次の精算バッチ | 3枚 |
| [Digital Wallet](02-digital-wallet.md) | ledgerと残高、deadlockを防ぐロック順、保留の残高、読み取りの振り分けとshard | 3枚 |
| [支払いの配分](03-payment-distribution.md) | 1回の支払いを複数の支払い元に分ける設計案（私の仮定）。plan関数とsaga | 3枚 |
| [グローバル決済の動画要約](04-global-payment-video.md) | Geminiの要約（二次情報）と、他の設計との対応。Stripeの冪等性の確認 | 1枚 |

01から03には、Google面接の練習用の英語の答え（2-min answer、Clarifying questions、Requirements、High-level design、Deep dive 1〜3、Tradeoffs、Failure cases）を付けた。02と03には、練習問題もある。

## 共通する原則

1. **状態の変更とイベントを、同じDB transactionで書く（outbox）。** Kafkaに書くのは、commit後のpublisherだけ。
2. **配信は少なくとも1回。消費者は冪等にする。** 「ちょうど1回」は、保証として頼らない。
3. **外部呼び出しには、操作ごとに安定した冪等性キーを付ける。** 再試行は、同じキーで行う。
4. **timeoutは「失敗」ではなく「不明」。** 状態を残したまま、照合で結果を確かめる。
5. **ledgerは追記だけ。残高は、そこから作った値。** 訂正は、元の行を書き換えず、補正の行で行う。
6. **複数の行をロックするときは、決まった順序で取る。**
7. **確認APIは、受け付けたら`202`と`PROCESSING`を返す。** 最終状態は、結果が保存されてから変える。

## 検証で見つかった修正点

詳しくは[verification.md](verification.md)。

- `UPDATE ... LIMIT N`はPostgreSQLの構文として使えない。CTEと`UPDATE ... FROM`で書く。
- REPEATABLE READで`FOR UPDATE`を使うなら、serialization failureの再試行が要る。
- outboxの`id > cursor`のpollingは、遅れてcommitされる行を取りこぼす。
- Debeziumのexactly-onceは、既定の保証ではない。
- 「冪等性キーで取得してから再送」は、プロバイダ次第。Stripeは同じキーの再送で保存した応答を返す。
- ロック順は`ORDER BY wallet_id`で決める。`IN`の並びでは決まらない。
- 冪等性キーのTTLは1分では短すぎる。主要APIは24時間前後。

## 確認できていないこと

- 動画の内容は、Geminiの要約を読んだだけ。動画自体は見ていない。URLも確認できていない。
- 「支払いの配分」の設計は、題名から私が置いた前提に基づく。支払い元の種類と優先順位も、私の仮定。
- Debezium PostgreSQLコネクタのexactly-onceの現状、`READ COMMITTED`での確保SQL、`ORDER BY`付きでデッドロックが起きる原因は、確認していない。
- 直したSQLは、構文をPostgreSQLのパーサ（`pglast`）で確認しただけで、実DBでは実行していない。

## この調査の範囲

- 出典は、Hello Interviewのコミュニティ問題のスレッド（Payment SystemとDigital Wallet）、出題ページ（支払いの配分）、YouTubeの動画ページの要約欄。
- スレッドの回答の多くは、Hello Interviewの**AIが生成した**もので、誤りを含みうる。投稿者の設計も、利用者のもので、正解ではない。
- 同じスレッドにあったAPI Gatewayの解説記事は、この調査に含めていない。
