# 5. 採用事例から読む、Leanで得られる保証

Leanは2013年にMicrosoft ResearchのLeonardo de Mouraが始めた。Lean 3の時代に数学者のコミュニティとmathlibが発展し、2023年9月にLean 4.0が公開された。Lean 4では処理系の多くをLean自身で実装し、タクティクや構文を利用者が拡張できる。現在の言語仕様を確かめる入口はLeanの版指定リファレンス、数学ライブラリの定義と使い方を確かめる入口はmathlibである。[公式の歴史](https://lean-lang.org/doc/reference/4.36.0/Introduction/) · [Lean 4のシステム論文](https://lean-lang.org/papers/lean4.pdf) · [mathlib](https://github.com/leanprover-community/mathlib4)

## AWS Cedar ── 実行できる仕様と本番実装をつなぐ

Cedarは認可ポリシー言語である。AWSは、式の評価器、認可判定器、ポリシーの検証器に対応する**実行可能なモデル**をLeanで書いた。このモデルを対象に、型検査と評価時の振る舞いの関係などを証明する。本番の実装言語はRustであり、同じポリシーとリクエストをLeanとRustに与えて結果を突き合わせる差分ランダムテストを使う。AWSはモデル・証明・差分テストの更新をリリース手順に含めている。[AWSの技術解説](https://aws.amazon.com/blogs/opensource/lean-into-verified-software-development/) · [公開されている仕様とテスト](https://github.com/cedar-policy/cedar-spec)

| 調べたい問い | Cedarで使う手段 | 得られる証拠 |
| --- | --- | --- |
| モデルの検証器と評価器は、定義した性質を満たすか | Leanでモデルの定理を証明 | 定理の仮定を満たす入力全体についての主張 |
| リリースするRust実装は同じ入力に同じ結果を返すか | モデルと実装の差分ランダムテスト | 実際に生成・比較した入力での一致。反例があれば不一致を再現できる |

既存ソフトウェアにこの考え方を取り入れるなら、たとえば重複、優先順位、既定値を持つ料金規則の判定だけを純粋な関数に切り出せる。Leanモデルと本番実装に同じ入力を与え、「優先規則がある場合」「規則が空」「同順位が複数」の結果を比較する。モデルに課した仮定と、本番側でそれを満たす箇所を明記すれば、どこまで証明できたかを説明できる。

## Liquid Tensor Experiment ── 数学の長い証明を分担する

Peter Scholzeが提起した課題に対し、コミュニティは液状ベクトル空間に関する中心定理を形式化し、**2022年7月14日**に完了を報告した。Lean 3時代の成果であり、mathlibに整備されていた多くの概念と定理を再利用した。プロジェクトは人が読む証明の見取り図（blueprint）と、個々の主張を機械検査する形式化を公開した。[完了時のコミュニティ報告とblueprint](https://leanprover-community.github.io/blog/posts/lte-final/) · [Lean 3時代のプロジェクト一覧](https://leanprover-community.github.io/lean3/lean_projects.html)

大きな証明で再利用できるのは完成した結論だけではない。「この補題の入力と結論は何か」を先に合意できれば、別の担当者はその型を前提に上位の証明を組み立てられる。教材の`eval_foldAdd`と`eval_foldConstants`にも同じ構造がある。前者が親ノードの局所的な変換を受け持つため、後者は木の帰納法に集中できる。[教材の二つの補題](examples/Optimizer.lean)

## AlphaProof ── AIが探索した証明を検査する

Google DeepMindのIMO 2024の報告では、人が問題文を形式言語に翻訳し、AlphaProofがLeanを使って代数2問と数論1問を解いた。幾何1問は別システムのAlphaGeometry 2が解き、両者の合計が6問中4問、42点中28点で銀メダル相当だった。計算に数日かかった問題もあり、人の競技時間や自然言語の出題条件を含めて同じ設定と解釈するには差がある。[Google DeepMindの原報告](https://deepmind.google/blog/ai-solves-imo-problems-at-silver-medal-level/)

AIを使う工程を考えると、**自然言語の意図を正しい定理文にすること**と、**定理文に合う証明を発見すること**は別の課題である。後者はLeanが検査できる。前者には定義・仮定を読み、意図した反例が排除されているかを調べるレビューが要る。教材でも、意味保存だけを要求すると「全く最適化しない関数」が通る。そこで結果の構文木を検査する具体例を併用した。[意味保存の証明と具体例](03-compiler.md) · [公式の証明検証ガイド](https://lean-lang.org/doc/reference/4.36.0/ValidatingProofs/)

## 小さく試せる題材を選ぶ

| 題材 | 最初に書ける性質 | 別途対応が要るもの |
| --- | --- | --- |
| ファイル単位の件数集計 | 分割・再結合で合計が保存される | 入力の欠落、二重取込、読み取り失敗、固定幅の桁あふれ |
| コンパイラの最適化 | 変換前後で評価結果が等しい | 未定義動作や例外をどう観測するか、実機のコード生成との対応 |
| ポリシー・料金規則 | 優先順位や上限がすべての有効入力で守られる | DBから渡る値の妥当性、本番実装との一致、外部設定の変更 |
| 数学の定理 | 定義と仮定から結論が導ける | 形式化した文が自然言語の主張を正確に表すかのレビュー |

対象の関数、入力の型、守りたい性質、失敗例をそれぞれ一つずつ書き出すと、形式化の費用を見積もりやすい。実装の変更で定理が失敗したときに、それが本当に利用者の困る挙動かを説明できる題材から始めるとよい。

## 4週間で手を動かす

| 週 | 実装するもの | 自分で判定できる到達条件 |
| --- | --- | --- |
| 1 | `FirstSteps.lean`で数字列を検査する。空、ゼロ、途中の負数、末尾の不正文字を試す | 各入力に対して`Option`や`Except`のどの枝をたどるかを説明できる |
| 2 | `Language.lean`の`swapAndSteps`と、`Batch.lean`の集計定理を見ずに書き直す | `xs`を帰納する理由、`ih`の型、最後に必要な結合則を説明できる |
| 3 | `Optimizer.lean`の式に乗算ノードを加え、評価・定数畳み込み・意味保存の証明を拡張する | `x * (2 + 3)`の具体例と、一般の式に対する定理の両方が検査を通る |
| 4 | `Algebra.lean`で予備費の仮定を一つずつ外し、反例またはより弱い定理を考える | 正しい定理が通る理由と、失敗する仮定の数値反例を、Leanの画面と数式で説明できる |

### 読みたい内容ごとの一次資料・教材

| 読む目的 | 資料 |
| --- | --- |
| 命令型の経験から、関数・型クラス・`IO`へ進む | [Functional Programming in Lean](https://lean-lang.org/functional_programming_in_lean/) |
| 型理論、証明項、帰納型、タクティクを順に学ぶ | [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/) |
| mathlib上で数学を実際に形式化する | [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/) |
| 4.36.0の正確な構文・挙動を引く | [版指定の言語リファレンス](https://lean-lang.org/doc/reference/4.36.0/) |
| ライブラリの定義・補題を名前から探す | [mathlib API docs](https://leanprover-community.github.io/mathlib4_docs/) |
| 言語処理系や拡張の設計を掘り下げる | [Lean 4のシステム論文](https://lean-lang.org/papers/lean4.pdf) · [Metaprogramming in Lean 4](https://github.com/leanprover-community/lean4-metaprogramming-book) |

教科書、公開中のAPI文書、リリース候補のリファレンスは、それぞれ対象バージョンが異なる場合がある。古い例が通らないときは、参照した教材の版と、手元の`lean --version`・mathlibのリビジョンを突き合わせる。[公式の教材案内](https://lean-lang.org/learn/)

[目次](README.md)
