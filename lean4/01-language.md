# 1. 型とプログラミング

`parseCount`は、件数を表す文字列を受け取り、成功すれば自然数を、失敗すれば理由を返す。関数の型を読むだけで、呼び出し側に二つの分岐があると分かる。[実行できるファイル](examples/FirstSteps.lean)

```lean
def parseCount (field : String) : Except String Nat := do
  let some count := field.toNat? | throw s!"invalid count: {field}"
  return count
```

### 宣言を左から読む

| 記法 | この例での意味 |
| --- | --- |
| `def`、`:=` | 再利用する定義に名前を付け、その本体を与える |
| `(field : String)` | 明示的な引数。`parseCount "12"`のように空白で関数を適用する |
| `Except String Nat` | `.ok`には件数`Nat`、`.error`には理由`String`が入る |
| `field.toNat?` | 数字列を読み、`some n`または`none`を返す。`?`は名前の一部 |
| `let some count := ... \| ...` | 成功なら値を取り出して続行し、パターンに合わなければ右側を実行する |
| `do`、`return`、`throw` | この文脈では`Except`の計算を順に合成し、成功または失敗を返す |

`describe`の`fields.mapM parseCount`はリストの各要素を左から検査する。`["12", "0", "7"]`では`.ok [12, 0, 7]`になり、関数は`rows=19`を返す。`["12", "-1", "bad"]`では2要素目で`.error`になり、理由は`-1`になる。`describe`は文字列を作り、実際の出力を`main : IO Unit`が担当する。この切り分けのおかげで、端末を起動せずに`#guard`で結果を照合できる。[モナドとdo記法](https://lean-lang.org/doc/reference/4.36.0/Functors___-Monads-and--do--Notation/) · [IO](https://lean-lang.org/doc/reference/4.36.0/IO/)

### 型を選ぶと、何を確認すべきかが決まる

| 型 | 表せるもの | 設計時の問い |
| --- | --- | --- |
| `Nat`、`Int` | 任意精度の自然数と整数。`(2 : Nat) - 3`は`0` | 負の残高や差分が入力・結果に現れるか |
| `UInt32` | 32ビットの符号なし整数。加算結果はビット幅に収まる | 固定幅演算の折り返しを仕様に含めるか |
| `Bool`、`Prop` | 実行時に分岐できる真偽値と、証明を与える命題 | 必要なのは判定結果か、判定結果と仕様を結ぶ証明か |
| `Option α`、`Except ε α` | 値の不在、または理由`ε`を伴う失敗 | 呼び出し元は「なぜ失敗したか」も必要か |
| `List α`、`Array α` | 先頭と残りに分けるリスト、添字でアクセスする配列 | 帰納的にたどるか、位置を指定するか |

`a = b`は命題、`a == b`は`BEq`インスタンスが返す`Bool`。独自に定義した`BEq`の振る舞いを論理的な等式と結び付けたい場合は、その一致を保証する性質も調べる。`if h : p then ... else ...`では`p`を判定できるときに分岐し、各枝で真偽の根拠を使える。[基本型](https://lean-lang.org/doc/reference/4.36.0/Basic-Types/) · [命題](https://lean-lang.org/doc/reference/4.36.0/The-Type-System/Propositions/)

## 値によって型が変わる ── 配列の添字

`readAt`の第2引数の型は`Fin xs.size`。長さ3の配列なら、値`0`、`1`、`2`のいずれかで、その値が3未満である証明も持つ。先に渡した配列`xs`によって次の引数の型が決まる。これが依存型の具体例である。[Batch.lean](examples/Batch.lean) · [依存関数型](https://lean-lang.org/doc/reference/4.36.0/The-Type-System/Functions/)

```lean
def readAt {α : Type} (xs : Array α) (i : Fin xs.size) : α :=
  xs[i.val]'i.isLt
```

`i.val`が実際の添字、`i.isLt`が「この位置は配列の範囲内」という証明。`⟨1, by decide⟩`なら、値`1`と具体的な不等式の証明を組にして渡す。長さ0の配列に必要な`Fin 0`には要素がない。一方、ユーザーが入力した整数を受ける境界では`readAt? xs i`が扱いやすい。有効なら`some value`、`i = xs.size`や空配列では`none`が返る。[配列の添字と停止性](https://lean-lang.org/functional_programming_in_lean/Programming___-Proving___-and-Performance/Arrays-and-Termination/)

## データの形と使える操作を定義する

`structure Packet`には受理件数と棄却件数という二つのフィールドがある。`inductive Expr`にはリテラル、変数、加算の三つの構築子がある。前者は一つの値が持つ複数の項目を、後者は値が取り得る複数の形を表す。`match`や定義左辺のパターンで形を分解すると、扱い忘れたケースをLeanが指摘する。[Packetの全体](examples/Language.lean) · [式の構築子](examples/Optimizer.lean)

`rowsOf {α : Type} [RowCount α] (x : α)`では、`{α : Type}`は通常Leanが推論する型引数、`[RowCount α]`は型クラスから探索するインスタンス、`(x : α)`は呼び出し側が渡す値である。`Packet.mk 2 1`を渡すと`α = Packet`になり、`instance : RowCount Packet`が選ばれる。教材内の実装は受理件数と棄却件数を足すので答えは`3`。別の集計規則を選ぶ必要があるときは、通常の関数引数として規則を渡すと呼び出し箇所に意図が残る。[型クラス](https://lean-lang.org/doc/reference/4.36.0/Type-Classes/)

## 再帰が停止する根拠

`totalRows (rows :: rest)`の再帰呼び出しは`totalRows rest`であり、リストの構築子を一つ取り除く。`foldConstants`は式の左部分木と右部分木にだけ再帰する。Leanはこのような**構造再帰**を受理し、同じ分割を証明の帰納法にも使える。割り算しながら進む処理など、構造から直接見えにくい場合は、`termination_by`で減少する量を与え、必要なら`decreasing_by`で減少を証明する。[再帰定義](https://lean-lang.org/doc/reference/4.36.0/Definitions/Recursive-Definitions/)

| 宣言 | 適した状況 | 証明・実行への影響 |
| --- | --- | --- |
| 通常の`def` | 全入力に数学的な関数として意味を持たせたい | 再帰の停止を正当化し、定義やその方程式を証明に利用できる |
| `partial def` | 実行用の再帰を書き、停止性の証明を省きたい | コンパイル・実行できるが、論理から本体は不透明。結果型に所定の条件がある |
| `noncomputable def` | 古典的な存在から値を選ぶなど、数学上は定義したい | 一般には実行コードを生成できない。仕様や定理で利用できる |
| `unsafe def` | 低水準の実装や明示的な信頼境界がある | 安全な定義から直接依存できず、その実装を使う境界を別に設計する |

`partial`、`noncomputable`、`unsafe`を使った箇所では、証明する仕様と実際に動かすコードの関係を明示すると、どこを追加検証する必要があるか分かる。[定義](https://lean-lang.org/doc/reference/4.36.0/Definitions/) · [再帰定義の各方式](https://lean-lang.org/doc/reference/4.36.0/Definitions/Recursive-Definitions/)

[目次](README.md) · [次章で証明を一行ずつ追う](02-proofs.md)
