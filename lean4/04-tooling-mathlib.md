# 4. 開発環境とmathlib

`lean --run FirstSteps.lean`で入力を検査するプログラムが動く。ところが`Algebra.lean`は冒頭から`Mathlib.Tactic.Ring`を要求する。前者にはLeanの配布物に入った`Std`で足り、後者には、対応する版の外部ライブラリと、その場所をLeanに伝える仕組みが必要になる。[同梱ライブラリで動く例](examples/FirstSteps.lean) · [mathlibを使う例](examples/Algebra.lean)

| 名前 | 役割 | この教材との関係 |
| --- | --- | --- |
| Lean / `lean` | 言語処理系。定義や証明を検査し、プログラムを実行・コンパイルする | `lean Batch.lean`でファイルを検査 |
| elan | プロジェクトの`lean-toolchain`に応じてLeanツールチェーンを選択・取得する | `examples/`では`leanprover/lean4:v4.36.0`を選ぶ |
| Lake / `lake` | Lean同梱のビルド・依存管理ツール。ライブラリ、実行ファイル、モジュールを扱う | mathlibの取得、ビルド、依存を含む実行環境の設定 |
| `Init`、`Std` | Lean本体とともに配布される基盤や標準ライブラリ | リストや配列、`Option`、`Except`を用いる例 |
| mathlib / `Mathlib` | コミュニティが開発する数学ライブラリ。定義、定理、追加タクティクを収録 | パッケージ名は`mathlib`、モジュール名の先頭は`Mathlib` |
| Reservoir | Leanパッケージを検索し、対応版やビルド状況を調べるレジストリ | 新しい依存を検討するときに使う |
| VS CodeのLean 4拡張 / Infoview | エディターとLeanを接続し、カーソル位置の型、仮定、ゴール、診断を表示 | タクティクを一行動かす前後でゴールを比較する |

[ツールチェーンの構成](https://lean-lang.org/doc/reference/4.36.0/Build-Tools-and-Distribution/) · [elan](https://github.com/leanprover/elan) · [mathlib](https://github.com/leanprover-community/mathlib4) · [Reservoir](https://reservoir.lean-lang.org/) · [VS Codeの公式手順](https://lean-lang.org/install/)

## プロジェクトを再現する

[目次の取得手順](README.md)のあと、`research/lean4/examples`をカレントディレクトリにする。VS Codeでも、このフォルダーを開く。`lean-toolchain`はLean本体を、`lakefile.toml`の`rev`はmathlibを固定している。指定したコミットはmathlibの`v4.36.0`タグに対応し、そのリポジトリ内の`lean-toolchain`も同じ版を指す。[教材のLake設定](examples/lakefile.toml) · [mathlibが指定するLeanの版](https://github.com/leanprover-community/mathlib4/blob/v4.36.0/lean-toolchain)

```sh
lean --version
lake --version
lake update
lake exe cache get Mathlib.Tactic.Linarith Mathlib.Tactic.NormNum Mathlib.Tactic.Ring
lake env lean Algebra.lean
lake build
```

1. 初回の`lake update`は依存を解決し、`lake-manifest.json`に実際のリビジョンを記録する。mathlibは更新時にキャッシュの取得を試みるので、初回はダウンロード量が大きくなることがある。
2. `lake exe cache get`の引数はこの例の三つのモジュール。必要な依存を含むビルド済み成果物を取得できる。すでに取得できていれば再利用される。初回取得をこの三つの依存範囲に絞りたい場合は、POSIXシェルでは上の`lake update`を`MATHLIB_NO_CACHE_ON_UPDATE=1 lake update`に替えてから、次の`cache get`を実行する。
3. `lake env lean Algebra.lean`は依存が見える環境で1ファイルを検査する。`lake build`は教材の既定ターゲット`GuideExamples`をビルドする。設定の`roots`には5本すべてを列挙した。
4. 自分のプロジェクトとして継続開発するときは、生成された`lake-manifest.json`もコミットし、ツールチェーン更新と依存更新を一緒にレビューする。`.lake/`は再取得・再生成する作業領域である。

[Lakeのコマンドと設定](https://lean-lang.org/doc/reference/4.36.0/Build-Tools-and-Distribution/Lake/) · [v4.36.0のキャッシュの引数](https://github.com/leanprover-community/mathlib4/blob/v4.36.0/Cache/README.md) · [mathlibの更新フック](https://github.com/leanprover-community/mathlib4/blob/v4.36.0/lakefile.lean)

## mathlibで証明する ── 三つの問い

| 問い | 表現 | 選んだタクティクと理由 |
| --- | --- | --- |
| `a`と`b`にどんな有理数を入れても平方差の公式が成り立つか | `(a + b) * (a - b) = a ^ 2 - b ^ 2` | `ring`。可換環の演算を多項式として正規化する |
| 予算内に予備費を確保でき、予備費は0以上なら、使用量も予算以下か | `used + spare ≤ quota`、`0 ≤ spare`から`used ≤ quota` | `linarith`。線形な等式・不等式の仮定を組み合わせる |
| 有理数で`(7 + 2) * (7 - 2)`はいくつか | `(7 + 2 : ℚ) * (7 - 2) = 45` | `norm_num`。具体的な数値式を正規化し、等式の証明を作る |

2番目の証明では`used ≤ used + spare ≤ quota`という筋道がある。`0 ≤ spare`を外すと、`used = 11`、`spare = -1`、`quota = 10`で最初の仮定は成立するのに結論は偽。タクティクが停止したときに反例を作れるかを考えると、足すべき前提と証明の工夫を区別できる。[Algebra.lean](examples/Algebra.lean) · [ring](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Tactic/Ring/Basic.html) · [linarith](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Tactic/Linarith/Frontend.html) · [norm_num](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Tactic/NormNum.html)

## 知らない補題の探し方

たとえば集計の証明で`(a + b) + c`を`a + (b + c)`にしたい。関連する概念は結合則（associativity）なので、ライブラリ文書で`add_assoc`を検索すると、自然数専用とより一般的な定理を見つけやすい。次のコマンドは、`import Std`の後、エディター内で試せる。[Leanとの対話](https://lean-lang.org/doc/reference/4.36.0/Interacting-with-Lean/) · [APIリファレンス](https://leanprover-community.github.io/mathlib4_docs/)

```lean
#check Nat.add_assoc
#print Nat.add_assoc
#check List.append
```

`#check`では引数と結論の型を、`#print`では宣言を確認する。候補の補題があれば`rw [補題名]`で向きと対象を確認し、繰り返し使う簡約なら`simp only [...]`として記録できる。公開APIドキュメントが先行しているときは、実際に固定したプロジェクトでの`#check`とエディターの定義ジャンプを優先する。[Simplifier](https://lean-lang.org/doc/reference/4.36.0/The-Simplifier/)

### よくある詰まり方

| 症状 | 確認箇所 |
| --- | --- |
| `Mathlib`を見つけられないが`Std`は読める | `examples/`で依存を取得したか。`lake env lean Algebra.lean`で実行しているか |
| 例に出てくるタクティクや補題名が見つからない | Leanとライブラリの版、`import`、名前空間を確認し、固定版のAPIで`#check`する |
| `failed to synthesize`と出る | 要求された型クラスを読む。型注釈`(7 : ℚ)`などが不足していないか、必要なインスタンスを取り込んだか確認する |
| `unsolved goals`で止まる | Infoviewで最後の`⊢`を読む。再帰なら帰納法の仮定、等式なら展開すべき定義、数式なら数の型を確認する |
| Lean 3の記事を写したら`begin ... end`で失敗する | Lean 4の公式教材で`by`とインデントによるタクティク列を確認する |

[目次](README.md) · [採用事例と学習計画](05-applications.md)
