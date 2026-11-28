# 2. 証明の読み書き ── Infoviewのゴールから考える

`h : P ∧ Q`は「`P`かつ`Q`」という仮定。ここから`Q ∧ P`を作りたい。証明をデータとして読むと、必要なのは、すでに持っている二つの証拠を逆順に並べることだけである。[検査できる2通りの証明](examples/Language.lean)

```lean
theorem swapAnd {P Q : Prop} (h : P ∧ Q) : Q ∧ P := ⟨h.2, h.1⟩

theorem swapAndSteps {P Q : Prop} (h : P ∧ Q) : Q ∧ P := by
  constructor
  · exact h.2
  · exact h.1
```

上段の`⟨h.2, h.1⟩`が**証明項**。下段の`by`以下はタクティクという指示でその証明項を組み立てる。同じ型`Q ∧ P`を満たす証明を、カーネルがどちらも検査する。[タクティクによる証明](https://lean-lang.org/doc/reference/4.36.0/Tactic-Proofs/)

| カーソル位置 | その位置での意味 |
| --- | --- |
| `constructor`の直前 | 仮定は`h : P ∧ Q`、ゴールは`⊢ Q ∧ P`。`⊢`の右が今から作るもの |
| `constructor`の直後 | `And`の構築子は二つの証明を要求するため、ゴールは`⊢ Q`と`⊢ P` |
| 最初の`·`の中 | `h.2 : Q`が一つ目の要求と一致し、`exact h.2`で閉じる |
| 二つ目の`·`の中 | `h.1 : P`で残りを閉じる。`·`は一つのゴールに作業を絞る記号 |

### 「命題は型」の読み替え

| 宣言 | 証明をプログラムとして読むと |
| --- | --- |
| `P → Q` | `P`の証拠を受けて`Q`の証拠を返す関数 |
| `∀ x : α, P x` | 任意の`x`を受け取り、その`x`に対応した`P x`の証拠を返す依存関数 |
| `P ∧ Q`、`P ∨ Q` | 両方の証拠の組、または左右どちらかの証拠とその区別 |
| `∃ x : α, P x` | 具体的な証人`x`と`P x`の証拠を与える命題 |
| `a = b` | 同一性の証明。`rw [h]`で等しいものをゴール内で置き換えられる |

`Prop`は命題のための宇宙で、同じ命題についての証明は定義上区別されない（proof irrelevance）。`Type u`はデータ型の属する宇宙を表す。`Type u`自身の型は`Type (u + 1)`になる。`List`のように様々な型を受け取る定義は宇宙のレベルについても多相にできる。[型システム](https://lean-lang.org/doc/reference/4.36.0/The-Type-System/) · [命題と証明](https://lean-lang.org/doc/reference/4.36.0/The-Type-System/Propositions/)

## 例題 ── 分割集計は元の集計と一致するか

`totalRows`は空リストで`0`、先頭が`n`なら`n + totalRows rest`を返す。これをファイルのレコード件数の集計と読む。命題は「二つのリストを連結して足す」と「別々に足して最後に合流する」の結果が等しいこと。[Batch.lean](examples/Batch.lean)

```lean
theorem totalRows_append (xs ys : List Nat) :
    totalRows (xs ++ ys) = totalRows xs + totalRows ys := by
  induction xs with
  | nil => simp [totalRows]
  | cons rows rest ih => simp [totalRows, ih, Nat.add_assoc]
```

1. **なぜ`xs`を分解するか。** リスト連結は左側リストの先頭を見て進む。`xs = []`と`xs = rows :: rest`に分けると、連結と集計の両方で定義を一段展開できる。
2. **空の場合。** 左辺は`totalRows ys`、右辺は`0 + totalRows ys`になる。`simp`が自然数の零元の補題を適用する。
3. **空でない場合。** この枝の帰納法の仮定`ih`は`totalRows (rest ++ ys) = totalRows rest + totalRows ys`。一段短い`rest`について、まさに使いたい式が得られる。
4. **両辺をそろえる。** 左辺を展開して`ih`を書き換えると`rows + (totalRows rest + totalRows ys)`になる。右辺を展開すると`(rows + totalRows rest) + totalRows ys`。違いは括弧の位置なので、加算の結合則`Nat.add_assoc`を使う。

`xs = [12, 0]`、`ys = [7]`ならどちらも`19`。証明ではリストの長さに上限を設けていない。一方、同じファイルを二重に処理した場合、`xs = [12]`とすれば`totalRows (xs ++ xs) = 24`になる。**分割の正しさと再実行時の重複排除は別の仕様**であり、後者を表すにはファイルID等をモデルに含める必要がある。

## ゴールの形からタクティクを選ぶ

| ゴール・仮定の形 | 最初に試す操作 | 何が変わるか |
| --- | --- | --- |
| 仮定や既知の定理の型がゴールに一致 | `exact h` | その証拠でゴールを閉じる |
| `P → Q`や`∀ x, ...` | `intro h`、`intro x` | 前提または変数を手元に置く |
| 定理の結論が今のゴールに合う | `apply lemma` | その定理が必要とする前提が新しいゴールになる |
| 計算・定義の展開で両辺が同じになる等式 | `rfl` | 定義的等しさを利用する。未知数の加算の交換則には別の証明が要る |
| `h : a = b`を使いたい | `rw [h]`、`rw [← h]` | 等式を使う向きを選んで書き換える |
| 既知の整理をまとめて行いたい | `simp`、`simp only [...]` | 簡約規則で式を整理する。使う規則を絞ると証明の意図が見える |
| 値の形が複数ある | `cases x`、`induction x` | 場合分けする。帰納法では再帰的な部分について仮定も得る |
| 自然数・整数の線形な制約 | `omega` | 加減算・順序の制約を解く。変数同士の任意の乗算は対象外 |
| 有理数の多項式、仮定付き線形不等式、具体的な数値 | `ring`、`linarith`、`norm_num` | mathlibの手続きに、それぞれ得意な形のゴールを渡す |

よくある手詰まりは、`rfl`に必要な「計算すれば等しい」と、数学の補題を使って初めて示せる「等しい」を取り違えたときに起きる。`simp`に定義名を一つ渡し、残る式を読み、必要な補題を追加すると原因を特定しやすい。[標準タクティク一覧](https://lean-lang.org/doc/reference/4.36.0/Tactic-Proofs/Tactic-Reference/) · [Simplifierの仕様](https://lean-lang.org/doc/reference/4.36.0/The-Simplifier/) · [mathlibでの実例](examples/Algebra.lean)

## 検査済みの定理は、何に依存しているか

`#print axioms totalRows_append`は、定理が参照する補題の先までたどって公理を表示する。この教材で4.36.0を使った際の表示は次のとおり。明示した引数の仮定は定理の型を見て確認する。

| 定理 | 表示された公理 |
| --- | --- |
| `LeanGuide.totalRows_append`、`LeanGuide.Optimizer.eval_foldConstants` | `propext` |
| `LeanGuide.Algebra.diffSquares`、`LeanGuide.Algebra.usedWithinQuota` | `propext`、`Classical.choice`、`Quot.sound` |

`propext`は論理的に同値な命題の等しさ、`Classical.choice`は存在する対象の選択、`Quot.sound`は商型を作る際に関係で同値な代表元が同じ商の元になることを支える。`sorry`は未完成の証明を仮置きでき、その依存は`sorryAx`として現れる。`classical`を使う箇所では古典的な判断を利用できるが、実行可能な判定手順が必要なら、使う`Decidable`の実装も確認する。[公理](https://lean-lang.org/doc/reference/4.36.0/Axioms/) · [公式の証明検証ガイド](https://lean-lang.org/doc/reference/4.36.0/ValidatingProofs/)

レビューでは定理の**型**を最初に読む。量化した入力、追加した仮定、定義した等しさが、守りたい性質と一致するかを点検する。その後、すべてのゴールが閉じ、警告や仮置きが残らず、許容した公理だけが使われているかを確認する。公理の一覧が正しくても、不適切な前提を置いた命題は証明できてしまう。たとえば「入力は常に空」と仮定すると、実運用の集計について得られる保証は非常に弱い。[Validating a Lean Proof](https://lean-lang.org/doc/reference/4.36.0/ValidatingProofs/)

[目次](README.md) · [次章の定数畳み込み](03-compiler.md)
