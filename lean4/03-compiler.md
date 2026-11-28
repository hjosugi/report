# 3. コンパイラを書く ── 定数畳み込みの意味保存

`x + (2 + 3)`を`x + 5`に変換したい。「正しい最適化」とは、式の見た目が同じという意味だろうか。それでは、有用な書き換えまで禁止してしまう。ここでは、**変数にどんな値を入れても、変換前後の評価値が一致すること**を仕様にする。[実行・検査できる全コード](examples/Optimizer.lean)

## 小さな言語を三つの関数で定義する

| 要素 | 意味 | 例 |
| --- | --- | --- |
| `Expr` | `lit`、`var`、`add`の構築子から作る抽象構文木（AST） | `.add (.var "x") (.add (.lit 2) (.lit 3))` |
| `eval env e` | `env : String → Nat`で名前を値に結び付け、式を評価する | `env "x" = 4`なら例の値は`9` |
| `foldAdd l r` | 子が両方ともリテラルなら加算した一個のリテラルにする。他の組合せなら加算ノードを作る | `foldAdd (.lit 2) (.lit 3) = .lit 5` |
| `foldConstants e` | 子を再帰的に変換してから`foldAdd`を使う | 内側の`2 + 3`だけが`5`に変わる |

順番にも意味がある。`(1 + 2) + (3 + 4)`では、まず子が`3`と`7`になり、親も`10`に畳める。親だけを一度調べて終わる実装では、この機会を取りこぼす。一方、定理に書いたのは意味保存だけである。すべての入力をそのまま返す変換もこの定理を満たすので、ファイル内には期待したASTへの変換を直接調べる`example`も置いた。

## 変換規則の補題を作り、木全体に広げる

```lean
theorem eval_foldAdd (env : String → Nat) (l r : Expr) :
    eval env (foldAdd l r) = eval env l + eval env r := by
  cases l <;> cases r <;> rfl

theorem eval_foldConstants (env : String → Nat) (e : Expr) :
    eval env (foldConstants e) = eval env e := by
  induction e with
  | lit n => rfl
  | var x => rfl
  | add l r ihL ihR => simp only [foldConstants, eval_foldAdd, eval, ihL, ihR]
```

補題では左右それぞれ3種類、合計9通りの構築子の組を調べる。`<;>`は左のタクティクが生んだ各ゴールに右のタクティクを適用する。定数同士なら両辺とも`a + b`、それ以外では加算ノードの評価がそのまま左右の和になる。いずれも定義を開けば等しい。

本体の証明は木の高さに関する直観を、`induction e`で木の構造に沿って表したもの。加算の枝で、まず補題によって親の`foldAdd`を評価値の加算に変える。次に`ihL`と`ihR`で左右の子の最適化を外すと、元の加算の評価値が得られる。`env`は任意であり、定数`4`を使うのは末尾の実行例だけである。[再帰定義](https://lean-lang.org/doc/reference/4.36.0/Definitions/Recursive-Definitions/) · [タクティク](https://lean-lang.org/doc/reference/4.36.0/Tactic-Proofs/)

### 誤りを入れるとどこで止まるか

| Lean 4.36.0で実行した版 | `foldAdd (.lit 2) (.lit 3)` | `x = 4`での値 | Leanの結果 |
| --- | --- | --- | --- |
| 教材の`.lit (a + b)` | `.lit 5` | `9` | 補題、一般定理、具体例が通る |
| この1箇所を`.lit (a - b)`に変更 | `.lit 0` | `4` | 補題の`rfl`と二つの具体例で計3件のエラー |

二つのリテラルの枝では、減算した値と加算した値の一致をすべての`a b : Nat`について示す必要が出る。`a = 2`、`b = 3`が反例で、自然数の減算はゼロで打ち止めになる。実験後は正しい版に戻し、`#print axioms eval_foldConstants`が`propext`だけを報告することも確認した。

この定理の対象は自然数・全域の変数環境・純粋な加算を持つ式。実言語に機械語のオーバーフロー、例外、可変状態、非停止を加えたときは、観測する結果にもそれらを含める必要がある。たとえば副作用がある式を一つ消す書き換えでは、値が偶然等しくても出力の回数が変わり得る。

## Lean自身はどこで検査し、どこで実行するか

```mermaid
flowchart TD
    A["Leanソース"] --> B["構文解析・マクロ展開"]
    B --> C["エラボレータ"]
    T["タクティクによる証明項の構築"] --> C
    C --> D["カーネルによる宣言の型検査"]
    C --> E["実行用コンパイラ"]
    E --> F["実行コードとランタイム"]
```

図は二つの役割に注目したもの。実装ではマクロ展開とエラボレーションが段階的に進む。エラボレータは省略された引数、型、型クラスのインスタンスなどを補い、コア言語の項を作る。タクティクが見つけた証明もこの表現になる。カーネルは定義・公理に照らして宣言を検査する。実行経路ではコンパイラが計算を実装するコードを生成し、ネイティブ実行ファイルを作る経路ではCコードの生成とコンパイルが使える。[Elaboration and Compilation](https://lean-lang.org/doc/reference/4.36.0/Elaboration-and-Compilation/) · [Lean 4のシステム論文](https://lean-lang.org/papers/lean4.pdf)

### 言語の拡張点

- **マクロ**は構文を別の構文に展開する。教材の`doubleNat!(value + 1)`では、展開側が導入する`let value`と呼び出し側の`value`が別の変数として扱われる。これが衛生的マクロ（hygienic macro）の効果で、引数を一度だけ評価するようにも書ける。[実例](examples/Language.lean) · [Notations and Macros](https://lean-lang.org/doc/reference/4.36.0/Notations-and-Macros/)
- **エラボレータの拡張**では、構文に加えて期待される型やローカルな文脈を使って項を組み立てる。構文の置き換えだけならマクロ、型を見て解釈を決めるならエラボレータが候補になる。[Elaboration and Compilation](https://lean-lang.org/doc/reference/4.36.0/Elaboration-and-Compilation/)
- **タクティク**は、仮定とゴールを含む証明状態を読み、新しいゴールを作ったり証明を閉じたりする。特定分野の自動化をLeanで実装でき、通常のタクティクが構築する項はカーネルで検査される。[タクティクの仕様](https://lean-lang.org/doc/reference/4.36.0/Tactic-Proofs/) · [Metaprogramming in Lean 4](https://github.com/leanprover-community/lean4-metaprogramming-book)

### 性能と保証の境界

関数型コードで`Array`の新しい値を返すとき、古い値を参照している利用者がいなければ、ランタイムはバッファを再利用できる。以前の配列への参照が生きている場合には、同じ変更でその値を破壊できない。Leanは参照カウントを利用するため、見かけが似たループでも共有の有無でコストが変わる。`Prop`に属する証明はコード生成で消去されるが、実行に必要なデータや実際の分岐条件の計算にはコストがある。[参照カウント](https://lean-lang.org/doc/reference/4.36.0/Run-Time-Code/Reference-Counting/) · [Programming, Proving, and Performance](https://lean-lang.org/functional_programming_in_lean/Programming___-Proving___-and-Performance/)

教材の`eval_foldConstants`はLean内に定義した意味を扱う。CとのFFI（外部関数インターフェース）、外部DBやデバイス、実機でのコンパイラの振る舞いまで扱うには、それぞれの境界の仕様と確認方法が要る。性能は対象ビルドの実行ファイルで測定し、証明の検査時間、コンパイル時間、実行時間を別々に記録すると改善箇所を特定しやすい。[ランタイム](https://lean-lang.org/doc/reference/4.36.0/Run-Time-Code/) · [FFI](https://lean-lang.org/doc/reference/4.36.0/Run-Time-Code/Foreign-Function-Interface/)

[目次](README.md) · [次章の開発環境とmathlib](04-tooling-mathlib.md)
