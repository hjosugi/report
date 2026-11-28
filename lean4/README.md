# Lean 4を学ぶ ── プログラムを書き、その性質を証明する

Leanでは、関数の実装と「この関数がすべての入力で守る約束」を同じファイルに書ける。たとえば集計プログラムに対して、**入力をどこで二分しても、個別の集計を足せば元の集計と一致する**と宣言できる。次の一行がその仕様になる。`xs ++ ys`は二つのリストの連結を表す。

```lean
totalRows (xs ++ ys) = totalRows xs + totalRows ys
```

`xs`と`ys`に具体的な値を入れればテストになる。任意のリストについてこの等式の証明を書けば、Leanのカーネルが証明を検査する。同じ考え方で、コンパイラが`x + (2 + 3)`を`x + 5`に変えても評価結果が等しいことまで確かめられる。[集計の実装と証明](examples/Batch.lean) · [コンパイラの実装と証明](examples/Optimizer.lean)

## 何から読むか

| 知りたいこと | 章 | 手を動かす題材 |
| --- | --- | --- |
| 依存型や関数型プログラミングは、普通のコードにどう現れるか | [1. 型とプログラミング](01-language.md) | 文字列の検査、失敗の伝播、配列の添字、型クラス |
| `by`の中で何をしているのか。どうして無限個の入力を扱えるのか | [2. 証明の読み書き](02-proofs.md) | 二つの仮定を入れ替える証明から、リストの構造帰納法へ |
| 自作言語の最適化をどう検証するか。Lean自身はどう動くか | [3. コンパイラと実行系](03-compiler.md) | 式の意味、定数畳み込み、壊したときに残るゴール |
| Lean、elan、Lake、mathlibにはどんな役割があるか | [4. 開発環境とmathlib](04-tooling-mathlib.md) | 版固定、ビルド、ライブラリの検索、有理数の証明 |
| 数学・商用ソフトウェア・AIで、何が実際に検証されたか | [5. 採用事例と学習計画](05-applications.md) | Cedar、Liquid Tensor Experiment、AlphaProof、4週間の演習 |

## すぐに試す

**ブラウザで試す場合**はLean Webの環境選択で`v4.36.0`とmathlibを含む版を選び、`examples/`にあるファイルを一つ、`import`から末尾まで貼る。最初は`Batch.lean`が短い。右側のInfoviewで`All Messages`を開くと、合計の`19`と範囲外アクセスの`none`が見える。証明中の行にカーソルを合わせると、その位置で残っているゴールを読める。[Lean Web](https://live.lean-lang.org/) · [Batch.lean](examples/Batch.lean)

**手元で試す場合**は、公式の手順でVS CodeのLean 4拡張機能とelanをセットアップする。以下はGitが入ったシェルで、まだリポジトリを取得していない場合の手順。すでに手元にあれば`research/lean4/examples`に移動する。[公式インストール手順](https://lean-lang.org/install/)

```sh
git clone https://github.com/hjosugi/hjosugi.git
cd hjosugi/research/lean4/examples
lean --version
lean --run FirstSteps.lean
lean Language.lean
lean Batch.lean
lean Optimizer.lean
```

`FirstSteps.lean`の出力は次の2行。空入力、ゼロ、不正な入力を含むケースも同じファイルに置いた。上記4ファイルはLean同梱の`Std`で動く。mathlibを使う5本目`Algebra.lean`の手順は第4章にある。[FirstSteps.lean](examples/FirstSteps.lean) · [mathlibのセットアップ](04-tooling-mathlib.md)

```text
rows=19
invalid count: -1
```

## 調査時点と再現条件

2026年11月28日（日本時間）に確認。Lean本体は11月16日公開の安定版**4.36.0**、mathlibは同名タグのコミット`fc4f59e577feb1a4956671bc04ac18aaaf8cd842`に固定した。11月18日には`4.37.0-rc1`も公開されており、確認時の`latest`版言語リファレンスはこのリリース候補を対象としていた。本文の言語仕様へのリンクには`4.36.0`の版番号を入れた。[Leanリリース](https://github.com/leanprover/lean4/releases) · [版指定の言語リファレンス](https://lean-lang.org/doc/reference/4.36.0/) · [mathlibの固定コミット](https://github.com/leanprover-community/mathlib4/commit/fc4f59e577feb1a4956671bc04ac18aaaf8cd842)

4.36.0では、例外時の事後条件を記述する実験的な`throws`節が加わった。また、自動証明タクティク`grind`による`Fin`やビットベクトルの推論が改善された。例外を値として扱う入門例では、安定した基本機能である`Except`と`do`を使った。[4.36.0のリリースノート](https://lean-lang.org/doc/reference/4.36.0/releases/v4.36.0/)

## サンプルで確認した結果

公式Lean Webの`Stable Release (v4.36.0 with mathlib, cslib)`で各ファイルを独立に検査し、5本すべてでエラー・警告が0件であることを確認した。`FirstSteps.lean`の`main`はエディター末尾に`#eval main`を足して実行した。ローカルCLIによる依存取得と`lake build`の一括実行は今回の実測に含めていない。

| ファイル | 観測した結果 |
| --- | --- |
| [FirstSteps.lean](examples/FirstSteps.lean) | 正常な3件を合計して`rows=19`、不正な入力では最初の失敗`invalid count: -1` |
| [Language.lean](examples/Language.lean) | 型クラスで得た件数`3`をマクロで2倍にして`6`。同じ命題を2通りの証明で検査 |
| [Batch.lean](examples/Batch.lean) | `19`と`none`を表示。任意の二つのリストに対する集計の等式を検査 |
| [Optimizer.lean](examples/Optimizer.lean) | 最適化例の値は`9`。任意の式と変数環境に対する意味保存の定理を検査 |
| [Algebra.lean](examples/Algebra.lean) | 有理数の計算結果は`45`。多項式恒等式と利用量の上限を検査 |

自分の目で確かめるには、`Optimizer.lean`の`foldAdd`で定数同士の加算を減算に置き換える。`x = 4`の例が`4`を返し、証明にもエラーが出る。どの変数について成り立つ必要があるかをInfoviewで追える。[誤りを入れたときの結果と理由](03-compiler.md)
