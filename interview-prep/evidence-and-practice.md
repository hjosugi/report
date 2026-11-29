# CodeSignal・Google SWEの根拠と練習問題

2026年11月30日（JST）

## 出題範囲の根拠

[通過体験記と再受験の手順](README.md)も参照。

| 出題範囲についての見立て | 確認結果 |
|---|---|
| Q1・Q2は簡単なのでQ3・Q4に絞ればよい | 2023年更新の設計文書はQ2をデータ操作としている。一方、Q2で約30分かけた時刻処理の報告や、行列操作・貪欲法を報告した別のCodeSignal OAも確認できた。Q2を飛ばす根拠にはならない。[CodeSignal設計文書](https://discover.codesignal.com/rs/659-AFH-023/images/General-Coding-Framework-Technical-Research-Paper-CodeSignal.pdf)・[Visa SSE受験記](https://leetcode.com/discuss/post/7418332/)・[Capital One受験記](https://www.hack2hire.com/forum/6a255d409d6d10648d02a5b9)・[Visa SDE1受験記](https://leetcode.com/discuss/post/7360983/) |
| Q3にグラフとDPは出ない | 原文は、複雑なグラフ等を**必須とする**設問をモジュール3の設計で避けるよう述べている。単純なグリッドBFSで解ける実装問題まで除外する根拠はない。更新ルールと入力上限から、同時更新シミュレーションと多始点BFSのどちらが適するかを判断する。[CodeSignal設計文書](https://discover.codesignal.com/rs/659-AFH-023/images/General-Coding-Framework-Technical-Research-Paper-CodeSignal.pdf) |
| 問題が1,000未満／バリエーション数が問題数を否定する | 現行の公式ヘルプはGCAのバリエーションを**62万8,000超**と記載。元の問題数、Q2〜Q4ごとの内訳、抽出分布はこの記載から分からない。公開の設計例はQ2〜Q4にそれぞれ1例ある。[Certified Assessments](https://support.codesignal.com/hc/en-us/articles/4413651969431-What-are-certified-assessments)・[CodeSignal設計文書](https://discover.codesignal.com/rs/659-AFH-023/images/General-Coding-Framework-Technical-Research-Paper-CodeSignal.pdf) |
| 過去問や体験談を調べると一律に規約違反・点数取消 | 前回答の一律の断定は根拠不足。公式GCAヘルプは、受験時の検索を構文参照に限り、構文の検索も含めて受験中のAI利用を禁じている。[GCA Rules and Setup](https://support.codesignal.com/hc/en-us/articles/360051960134-General-Coding-Assessment-GCA-Rules-and-Setup) |
| Googleの投稿件数を東京L4の優先順位として扱う | 投稿の地域、職位、ラウンド、重複にばらつきがある。東京L4での出題頻度は推定できない。例えばRange AssignmentはGoogle Mid-levelとして掲載されるが、勤務地は確認できない。[Hello Interview](https://www.hellointerview.com/community/questions/range-update-queries/cmrpdrswa03r907adktiayoga) |

## PayPayの公開受験報告

| 報告 | ここから言えること |
|---|---|
| 2024年4月、Senior SWEの匿名投稿 | 4問・600点満点で500点が必要だったと述べるが、地域の明記や採用側の通知原文はない。[Glassdoor](https://www.glassdoor.com/Interview/PayPay-Senior-Software-Engineer-Interview-Questions-EI_IE3735809.0%2C6_KO7%2C31_IP2.htm) |
| 2025年4月、東京のSenior SWE | 530/600の後にエンジニア面接へ進み、そこで不採用になったと記載。500超が必要かもしれないという部分は本人の推測。[Glassdoor](https://www.glassdoor.com/Interview/PayPay-Senior-Software-Engineer-Interview-Questions-EI_IE3735809.0%2C6_KO7%2C31.htm) |
| 2026年3月、東京のBackend | 易しめ3問・中程度1問と自己申告。選考から外れた後の再応募は1年と伝えられたとの記載。再受験を申請した結果は書かれていない。[Glassdoor](https://www.glassdoor.co.in/Interview/PayPay-Interview-Questions-E3735809.htm?filter.jobTitleExact=Software%20Engineer%2C%20Backend) |
| 2026年、東京Backendの別の投稿 | CodeSignal通過後、技術面接に案内されたという本人投稿。点数の記載はない。[Reddit](https://www.reddit.com/r/JapanJobs/comments/1uzpyyd/paypay_japan_backend_engineer_interview_after/) |
| 2026年7月、600/600の後に不採用という掲載 | 紹介サイトの見出しはPayPay India、本文の勤務地はTokyo。原投稿と対象求人を独立確認できず、会社の採点方針を推定する材料としては弱い。[PracHub](https://prachub.com/interview-experiences/paypay-india-backend-engineer-interview-experience-perfect-test-score-rejection-5722b3a84b) |

この募集の合格点や同一応募での再受験方針を確定できる公式資料は確認できなかった。CodeSignalの396・496・500点の表は順にQ1・Q2、Q1〜Q3、Q1・Q2・Q4が解けた組み合わせの推定目安。[CodeSignal Guide to Setting Cut Scores](https://support.codesignal.com/hc/en-us/articles/23458723018391-Guide-to-Setting-Cut-Scores)

## GCAのQ2・Q3・Q4で確認できた範囲

CodeSignalの現行ガイドは、標準GCAを**4問・70分、開始時に全問が見え、任意順で解答できる**と説明する。会社設定で時間が異なる場合は案内が優先される。設計文書のモジュール別平均目安はQ1から10・15・20・30分で合計75分になる。70分をこの数字で固定配分すると足りない。途中で問を移る前に、現在のコードを提出して保存する。再提出は可能。[GCAの構成](https://support.codesignal.com/hc/en-us/articles/360040370853-What-should-I-expect-when-I-take-the-General-Coding-Assessment-GCA-and-how-is-it-structured)・[公式設計文書](https://discover.codesignal.com/rs/659-AFH-023/images/General-Coding-Framework-Technical-Research-Paper-CodeSignal.pdf)・[提出の説明](https://support.codesignal.com/hc/en-us/articles/360051960134-General-Coding-Assessment-GCA-Rules-and-Setup)

| 問 | 公式の設計目的と公開例 | 対策の対象にする判断 |
|---|---|---|
| Q2 | Data Manipulation。数値の桁、文字列の分割・比較・連結・反転、配列の変更、1〜2重のループなど。公開例は文字の種類の並びと照合し、一致する区間を数える。 | 変換順、優先条件、境界を小さい入力で書き下す。調べたOAには時刻・文字列・順序付き処理・二次元配列があった。制約内の素直な実装をまず判断する。 |
| Q3 | Implementation Efficiency。長い仕様を小さな処理に分け、二次元の走査・転置やハッシュマップを使って実装する。公開例は盤面上の落下・衝突・終了条件。 | 座標変換、逐次更新、全マス同時更新、到達時刻、イベントの状態遷移、テキスト整形まで練習対象に入れる。隣接1マスで伝播する場合と、隣接2マスを要求する場合では実装が変わる。 |
| Q4 | Problem Solving。貪欲法、分割統治、Two Pointers、ハッシュマップなどで処理を効率化する。公開例は条件を満たすペアの計数。 | 二重ループの何が重いかを言葉にしてから、頻度マップ・累積和・スライディングウィンドウ・区間イベント・単調スタック・近接関係の復元などへ移る。基本グラフ・基本DP・二分探索も、会社独自OAに対応する基礎として維持する。認定GCAのDPの出題頻度は未確認。 |

表の公式範囲と例は、「Framework Specifications」「Framework Example Content」参照。[CodeSignal設計文書](https://discover.codesignal.com/rs/659-AFH-023/images/General-Coding-Framework-Technical-Research-Paper-CodeSignal.pdf)

### 照合した受験者記述16件と追加の掲載2件

本人の記述16件のうち、受験者が形式をGCAと明記したのは5件。残りにはCodeSignal上の形式未特定の試験が含まれる。4問・70分や600点表示だけでは認定GCAと特定できない。問題番号は投稿者の表記を採用し、空欄は内容や取り組みを特定できなかった箇所。公開レポートを見つけやすい会社に偏るので、母集団の出題率やPayPayでの確率には換算できない。

| 日付・受験先と形式の根拠 | Q2 | Q3 | Q4 |
|---|---|---|---|
| 2026-06 Capital One・4問のCodeSignalと本人記載。[受験記](https://www.hack2hire.com/forum/6a255d409d6d10648d02a5b9) | 行列への順次コマンド | 充電・再利用の状態管理 | 連結条件を満たす順序付きペア |
| 2025-12 TikTok研究職インターン・監督付き4問70分。[受験記](https://leetcode.com/discuss/post/7423011/) | シミュレーション、境界条件 | 複数状態のシミュレーション | 文字列の並びの計数 |
| 2025-12 Visa SSE・CodeSignal、4問の記述。[原投稿](https://leetcode.com/discuss/post/7418332/) | 時刻と境界、本人約30分 | 改行・中央寄せ・余白 | 隣接関係から順序復元 |
| 2025-12 Visa・4問のCodeSignal。[受験記](https://leetcode.com/discuss/post/7403661/) | 桁の反復処理 | 配送先の状態・容量・循環 | 偶奇が交互の部分配列数 |
| 2025-11 Visa米国SDE1・監督付き70分。[受験記](https://leetcode.com/discuss/post/7360983/) | 給油最小回数に似た問題、本人約30分 | LRU Cacheに似た問題 | 共通接頭辞 |
| 2025-11 Visa Bengaluru・4問のCodeSignal、記憶での報告と明記。[受験記](https://leetcode.com/discuss/post/7335145/) | 点数区分 | 一次元上の移動シミュレーション | 空き位置と状態更新。なお同投稿はQ1をグリッドと報告 |
| 2025-10 Visaインターン・4問70分・600点と記載。[受験記](https://leetcode.com/discuss/post/7307977/) | 条件付きの文字列反転 | 行の整形 | 偶奇の条件を持つ区間計数。細部には曖昧さあり |
| 2025-09 Capital Oneインド・4問のCodeSignal。[受験記](https://leetcode.com/discuss/post/7202343/) | 配列の循環シフト | グリッドの近傍集計。投稿の見出しはBFSだが、BFS必須かは不明 | ヒストグラムの正方形、単調スタック |
| 2025-12 Capital One Senior・4問70分、本人はGSAと記載。[受験記](https://www.reddit.com/r/leetcode/comments/1pehtz6/capital_one_gsa_code_signal/) |  | 行列を含む | 行列を含む。投稿者は合計497で選考不通過 |
| 2025-04 Inside HRT・70分、本人はGCAと記載。[受験記](https://www.reddit.com/r/csMajors/comments/1jsxjw7/hrt_codesignal_gca/) |  |  | 問題の理解だけで10分超。同スレの別人はQ2のバグ修正で時間を失ったと報告 |
| 2025-07 SIGインターン・CodeSignal、515/600と自己申告。[受験記](https://www.reddit.com/r/csMajors/comments/1m06639/sig_internship_2026_oa_codesignal_515600_good/) |  |  | 繰り返し不正解。別コメントに2解法でTLEとの報告 |
| 2025-09 企業不明・本人は複数回のGCAと記載。[受験記](https://www.reddit.com/r/csMajors/comments/1ncqwf8/struggling_with_codesignal_gca_q3_q4_advice/) |  | 方針か実装時間で止まった | 一部ケースのみ通過 |
| 2025-10 企業不明・GCAの自己申告、複数回。[受験記](https://www.reddit.com/r/csMajors/comments/1oocknn/how_tf_are_you_guys_getting_600_on_codesignal_gcas/) | Q1と合わせて約20分 | 時間切れ | 約20〜25分 |
| 2025-12 企業不明・4問のCodeSignal。[受験記](https://www.reddit.com/r/leetcode/comments/1pgjngz/codesignal_answered_2_out_of_4_questions/) | 素直な解法の修正に約40分 | 検討に入った時点で判断が止まった |  |
| 2025-09 Visa・本人がGCAと記載、招待2通のうち1回受験。[受験記](https://www.reddit.com/r/cscareerquestions/comments/1noceex/multiple_identical_assessments_visa_codesignal/) |  |  |  |
| 2025-10 BCG Xの米国受験者のコメント・監督付きGCAと記載。[受験記](https://www.reddit.com/r/csMajors/comments/1nwr644/bcg_x_ai_engineer_oa/) |  | 実装量の多い問題という一般化 | アルゴリズムの着想が重いという一般化 |
| 2026-09 SIG・4問70分との掲載。第三者サイト掲載の体験記。[PracHub](https://prachub.com/interview-experiences/sig-software-engineer-interview-experience-codesignal-oa-four-questions-in-70-minutes) |  | 対角線を固定した回転 | 更新のたびに条件を満たす組を計数 |
| 2026-11 Quora・4問のCodeSignal OAとの掲載。第三者サイト掲載の体験記。[PracHub](https://prachub.com/interview-experiences/quora-new-grad-software-engineer-interview-experience-codesignal-oa-and-a-one-hour-technical-screen) |  | 対角線の往復走査 | 区間の重なりの最大値とタイブレーク |

文章が一致するVisa SSEの転載は1件に統合した。同スレの別コメントも表の16件には足していない。2024年の「600点を2回」の記事は、著者自身が個人的経験とプラットフォームの変化を明記している。得点は一人の実績として扱う。[600点の体験記事](https://levelup.gitconnected.com/cracking-the-codesignal-general-coding-framework-fc0cd08c156e)

期間外の補足として、2024年のGCA受験記に、Q2の反復的な配列更新とQ4の数値ペアの計数で実行時間制限に当たった例もある。時期の離れた1例でも、単純な処理に見えた段階で、入力の最大値から必要な計算量を確認する意義が分かる。[2024年の受験記](https://www.reddit.com/r/leetcode/comments/1exszoj/how_would_you_approach_these_two_codesignal/)

### FastPrepの公開索引274行を確認

2026年11月30日に公開索引の3ページを取得した。100行、100行、74行の計274行、28社。会社名と表示問題名が同じ行をまとめると270組だった。下の数は表示された274行に対するタグの一致数。1行に複数のタグがある。掲載側のタグで、設問番号や認定GCAかどうかはそろっていない。Googleの掲載行も、これだけでは東京SWEの面接形式を示さない。[1ページ目](https://www.fastprep.io/codesignal-practice)・[2ページ目](https://www.fastprep.io/codesignal-practice/page/2)・[3ページ目](https://www.fastprep.io/codesignal-practice/page/3)

| 表示タグ | 行数 | 表示タグ | 行数 |
| --- | ---: | --- | ---: |
| Array | 120 | String | 56 |
| Hash Table | 46 | Sorting | 39 |
| Greedy | 39 | Simulation | 32 |
| Dynamic Programming | 26 | Matrix | 24 |
| Sliding Window | 15 | Binary Search | 11 |
| Depth-First Search | 11 | Breadth-First Search | 8 |
| Prefix Sum | 8 | Graph | 8 |
| Design | 7 | Two Pointers | 6 |
| Stack | 4 | Intervals | 3 |

例えばFastPrepは、再利用できる資源の処理をSIG、日ごとの盤面更新をCapital Oneの練習題材として掲載している。これは各サイトが公開する練習仕様の確認で、他社での同一問題の出題、複数の独立受験者、各問の出題頻度までは確定できない。題材を選ぶ際は、一度解いた題材に資源の再利用回数、同時更新、入力上限などの条件を足し、その差で実装を変更できるかを見る。[再利用回数の題材](https://www.fastprep.io/problems/susquehanna-catch-fish-with-reusable-baits)・[盤面更新の題材](https://www.fastprep.io/problems/capital-one-orchard-rot-spread)

### 公開題材から転用できる範囲

| 練習する処理 | 公開題材 | 条件を1つ変えて測ること |
|---|---|---|
| Q2の変換順 | [482 License Key Formatting](https://leetcode.com/problems/license-key-formatting/) | グループの長さ、区分の端、除去した後の空入力を先に例にする。 |
| Q3の座標変換・走査・整形 | [1861 Rotating the Box](https://leetcode.com/problems/rotating-the-box/)・[54 Spiral Matrix](https://leetcode.com/problems/spiral-matrix/)・[68 Text Justification](https://leetcode.com/problems/text-justification/) | 長方形、1行、1列、最後の行で処理が変わるかを確認する。 |
| Q3の時間と盤面 | [994 Rotting Oranges](https://leetcode.com/problems/rotting-oranges/)・[542 01 Matrix](https://leetcode.com/problems/01-matrix/)・[289 Game of Life](https://leetcode.com/problems/game-of-life/) | 何日目の状態を読んで更新するかを紙で2日分追う。複数の開始点、同時更新、到達不可を分けてテストする。 |
| Q4の数え上げ | [560 Subarray Sum Equals K](https://leetcode.com/problems/subarray-sum-equals-k/)・[1711 Count Good Meals](https://leetcode.com/problems/count-good-meals/) | 既習の560に長さ制限を足す。頻度表に入れてよい候補の範囲を決め、同じ累積和の重複を残す。 |
| Q4で別の構造を選ぶ | [1094 Car Pooling](https://leetcode.com/problems/car-pooling/)・[739 Daily Temperatures](https://leetcode.com/problems/daily-temperatures/)・[1743 Restore the Array From Adjacent Pairs](https://leetcode.com/problems/restore-the-array-from-adjacent-pairs/) | 座標が10億なら全座標走査を避ける。近接関係の復元では端点を何で判定するかを言えるようにする。 |

## Google Japan SWEの公開情報

**残すのは、初見問題で考えを声に出し、制約・実装・検証・追加条件まで扱う練習。** Google公式は、完璧な解に届かなくても考え方を伝えることを重視する技術面接のアドバイスを公開している。バーチャル面接にはMeet、一部の設計質問にはGoogle Drawingsの案内があり、詳細は招待メールで確認する。東京L4の固定ツール、問題分布、設計ラウンドの全員一律の有無は、公開資料から確定できない。[Google公式の技術面接記事](https://blog.google/company-news/inside-google/life-at-google/google-engineer-shares-her-technical-interview-tips/)・[バーチャル面接ガイド](https://services.google.com/fh/files/misc/general_virtual_interviews_candidate_resource.pdf)・[設計質問ガイド](https://services.google.com/fh/files/misc/technical_virtual_interviews_candidate_resource.pdf)

| 公開題材・よくある主張 | 出典と確認できた範囲 |
|---|---|
| Restaurant Waitlist | 面接者自身によるGoogle L4のscreening投稿がある。投稿の勤務地・チームは不明。到着順と席の条件、キャンセルを説明する練習に使える。[LeetCode Discuss](https://leetcode.com/discuss/post/5869928/Google-Screening-Round-L4/) |
| HTTP Route Matching | Hello Interview上のGoogle題材。確認時点で公開タイムラインの上位に表示されたのはSenior・Staff。リテラルとの優先順位などを自分で設定して練習できる。[Hello Interview](https://www.hellointerview.com/community/questions/http-route-matching/cmou3jp0m13rl0cadz84s19xd) |
| Car Rental | 2024年のL4一次投稿では全予約を扱う最小台数が主題。Hello Interviewにも類題があるが、台数固定で稼働率を上げる条件では目的が変わる。一次投稿の地域は不明。[LeetCode Discuss](https://leetcode.com/discuss/post/5230887/Google-or-L4-or-Phone-Screening-or-Round-1/)・[Hello Interview](https://www.hellointerview.com/community/questions/rental-car-assignment/cm6jwxse800j9ui4biheeyqm2) |
| Range Assignment | 2026年7月中旬、Google Mid-levelとの掲載を再確認。公開表示上の勤務地は確認できない。[Hello Interview](https://www.hellointerview.com/community/questions/range-update-queries/cmrpdrswa03r907adktiayoga) |
| Teleporter Paths・Logger Rate Limiter | L4を自称する投稿の地域はそれぞれBengaluru、米国。ホップ数と修理コストの違い、直近の出力時刻を保持する設計の練習に使える。[Teleporterの投稿](https://leetcode.com/discuss/post/6749979/google-l4-interview-experience-by-anonym-fwdh/)・[Loggerの投稿](https://leetcode.com/discuss/post/6684774/google-l4-interview-experience-usa-by-an-bre1/) |
| 東京向けの問題分布・設計面接の有無 | 2025年の東京SWE投稿にソート最適化の報告があるが職位不明。別の東京投稿はSWE II。2020年日本の投稿者は設計面接を受け、最終オファーはL4だったと記載。米国の2026年L4自己申告にも設計の例がある。2024年に面接した日本語の本人記事はコーディングと行動面接を報告し、職位は明記していない。現在の東京L4の回数・形式を固定するには条件がそろわない。[東京SWE](https://www.jointaro.com/interviews/companies/google/experiences/software-engineer-tokyo-june-25-2025-no-offer-positive-bce76de2/)・[東京SWE II](https://www.jointaro.com/interviews/companies/google/experiences/software-engineer-swe-ii-tokyo-june-14-2025-no-offer-positive-3109c66c/)・[日本2020年](https://leetcode.com/discuss/post/505108/nda-google-l4l5-japan-feb-2020-pending/)・[米国2026年](https://www.reddit.com/r/leetcode/comments/1vb5ra2/google_us_l4_interview_experience_waiting_for/)・[日本語の本人記事](https://note.com/cockatoo26/n/nbd230dfb18c2) |

一度実装したWaitlistを使うなら、優先順を「最も古い組」から「最も大きい組、同人数なら最も古い組」へ変え、どの状態、探索、テストが変わるかを説明する。次は未見の問題で、条件が変わった場面の対応を測る。45分は練習用の設定。実際のラウンドと時間は案内に従う。

> First, I want to confirm what we return and how we break ties.  
> A brute force solution is to scan every candidate.  
> The new rule changes which candidates we check first.  
> I will test a tie and a case with no valid candidate.



## 初見の診断問題

以下は練習用のオリジナル。Q3だけ先に着手する場合は、Q3と条件変更を合わせて約20分で試せる。3問を通す場合は、Q2に15分、Q3に20分、Q4に25分の60分で実測する。`Q3 follow-up`は60分の枠の外で使う。答え合わせは末尾にある。

| 観測するもの | どこで止まったか | 直後にすること |
|---|---|---|
| 最初に仕様通りの手計算ができた時刻 | 仕様解釈 | 同じ入力を開始時・1回更新後・終了時で書き、ずれた規則を確認する。 |
| 制約を満たす方針が立った時刻 | 手計算は合うが、大きい入力で間に合わない | 最もコストの高いループを挙げ、探索や更新の回数を数える。 |
| 最初に例題が通った時刻 | 方針は合うが、コード化で止まる | 読む状態と書く状態、座標、終了条件を1行ずつ追う。 |
| 自作の境界テストと結果 | 例題は通るが、順序・重複・境界で誤る | 反例を1件手で追い、修正前に失敗するテストを残す。 |
| 方針が固まらず別の問に移れたか | 1問に時間を使い切った | 次の模擬では全問を見て、実装可能な問から着手する。戻る前に途中の提出と残り時間を確認する。 |

診断の到達基準は、Q2で重複・空バッチ、Q3で同日更新・複数始点・到達不可、Q4で負数・重複累積和・長さ両端を説明し、自作の未見ケースを通すこと。2回目は条件を変え、正答数・方針までの時間・通った境界ケースを比較する。公式の練習画面では操作と提出ボタンの位置も確認できる。[CodeSignalの練習画面ガイド](https://support.codesignal.com/hc/en-us/articles/21025134150423-How-do-I-practice-coding-questions-on-CodeSignal)

### Q2 — Close the Batch

Implement `recorded_batches(commands)`. The open batch starts empty. Each string in `commands` has one of these forms.

- `ADD x` appends ID `x` if it is absent. If it is already in the open batch, its position stays the same.
- `VOID x` removes ID `x` if it is present. An ID added again after removal goes to the end.
- `CLOSE` records the open batch as a list in its current order, including an empty batch, and clears it.

Return all recorded batches in order. Discard anything left open after the last command. All commands are valid. There are `0..1000` commands. An ID is a nonempty lowercase ASCII string of length at most 20.

| Input | Expected |
|---|---|
| `["ADD a", "ADD b", "ADD a", "VOID a", "ADD a", "CLOSE", "CLOSE", "ADD c"]` | `[["b", "a"], []]` |
| `["VOID x", "CLOSE", "ADD x", "CLOSE"]` | `[[], ["x"]]` |
| `["ADD x"]` | `[]` |

### Q3 — Relay Grid

Implement `relay_status(grid, deadline)`. The grid contains `S` for initially active cells, `.` for inactive cells, and `#` for walls. Day 0 is the initial state. On each day, every cell that was active at the start of the day activates any neighboring inactive cells. Use only up, down, left, and right. Newly active cells can start spreading on the following day. Active cells stay active.

Return `[late, finish_day]`. The first value is the number of original `.` cells still inactive at the end of `deadline`. The second is the first day when all original `.` cells are active, or `-1` if it never happens. If the grid has no `.` cells, the second value is `0`.

The grid is rectangular with `1..600` rows and `1..600` columns. There may be zero, one, or many `S` cells. The deadline is `0..1_000_000_000`.

| Input | Expected |
|---|---|
| `["S...S"], 1` | `[1, 2]` |
| `["S.#.", "..#."], 1` | `[3, -1]` |
| `["S.."], 1` | `[1, 2]` |
| `[".."], 99` | `[2, -1]` |
| `["S#"], 0` | `[0, 0]` |

### Q3 follow-up — Two Neighbors

Implement `two_neighbor_late(grid, days)`. The symbols and directions are the same. A `.` cell activates only if **at least two** of its neighbors were active at the start of the day. Return the number of `.` cells still inactive after `days` days. There are `1..100` rows and columns, and `0..40` days.

| Input | Expected |
|---|---|
| `["S..", "S.S"], 1` | `2` |
| `["S..", "S.S"], 2` | `1` |
| `["S..", "S.S"], 3` | `0` |
| `["S...S"], 3` | `3` |

### Q4 — Balanced Load Runs

Implement `count_runs(values, target, min_len, max_len)`. Count nonempty contiguous subarrays whose sum is `target` and whose length is between `min_len` and `max_len`, inclusive. Equal subarrays at different positions count separately.

There are `1..200_000` values, each between `-1_000_000_000` and `1_000_000_000`. The target may be negative. `1 <= min_len <= max_len <= len(values)`.

| Input | Expected |
|---|---|
| `[2, -2, 2, -2], 0, 2, 3` | `3` |
| `[0, 0, 0], 0, 2, 3` | `3` |
| `[1, 2, 1], 2, 1, 1` | `1` |
| `[2, -1, 2, 1], 3, 1, 3` | `2` |

### 解いた後の答え合わせ

#### Q2

This problem asks us to record ordered batches. First, I want to confirm that duplicate adds keep their positions and that an empty close still records a batch.

A brute force solution is to scan a list for each add or removal. This takes O(n²) time in the worst case. Since a dictionary preserves insertion order, I keep the active IDs as its keys. The key idea is to take a snapshot whenever I close a batch. For each close, I record the keys and clear the dictionary. When the loop ends, I return the snapshots.

The expected time is O(n + m), where n is the number of commands and m is the number of IDs in the output. Working space is O(n) plus the output. Remember **“Void and add creates a new position.”** Check empty input, duplicate adds, and consecutive closes. [Python dict documentation](https://docs.python.org/3/library/stdtypes.html#mapping-types-dict)

~~~python
def recorded_batches(commands):
    batches = []
    active = {}

    for command in commands:
        if command == "CLOSE":
            batches.append(list(active))
            active.clear()
            continue

        action, item = command.split()
        if action == "ADD":
            active[item] = None
        else:
            active.pop(item, None)

    return batches
~~~

#### Q3

This problem asks us to find when each cell first becomes active. First, I want to confirm that all sources start on day zero and spread one step per day.

A brute force solution is to copy and scan the grid each day until it stops changing. It can take O((R × C)²) time. Since each step takes one day, we can do better with multi-source BFS. The key idea is that the first visit gives the earliest day. I keep each cell's day and mark it when I enqueue it. For each neighbor, I add one day to the current cell's day. When the queue is empty, I know which cells are late and whether all cells were reached.

Time and space are O(R × C). Remember **“All sources start at day zero.”** Check no source, walls, multiple sources, and the zero-day deadline. [Python deque documentation](https://docs.python.org/3/library/collections.html#collections.deque)

~~~python
from collections import deque


def relay_status(grid, deadline):
    rows, cols = len(grid), len(grid[0])
    activation_day = [[-1] * cols for _ in grid]
    queue = deque()
    remaining = 0

    for row in range(rows):
        for col in range(cols):
            if grid[row][col] == "S":
                activation_day[row][col] = 0
                queue.append((row, col))
            elif grid[row][col] == ".":
                remaining += 1

    late = remaining
    finish_day = 0
    directions = ((1, 0), (-1, 0), (0, 1), (0, -1))

    while queue:
        row, col = queue.popleft()
        next_day = activation_day[row][col] + 1
        for dr, dc in directions:
            nr, nc = row + dr, col + dc
            if not (0 <= nr < rows and 0 <= nc < cols):
                continue
            if grid[nr][nc] != "." or activation_day[nr][nc] != -1:
                continue

            activation_day[nr][nc] = next_day
            queue.append((nr, nc))
            remaining -= 1
            if next_day <= deadline:
                late -= 1
            finish_day = next_day

    return [late, -1 if remaining else finish_day]
~~~

#### Q3 follow-up

This problem asks us to count cells still inactive under a two-neighbor rule. First, I want to confirm that the number of days is bounded.

A brute force solution is to scan the grid once per day, then apply the changes together. This meets the constraints. The key idea is to read the same state for all cells in a day. I keep a list of cells that will activate. For each inactive cell, I count its active neighbors. If the list is empty, the state is stable. When the loop ends, I count the inactive cells.

Time is O((days + 1) × R × C) and space is O(R × C). Remember **“Read first. Apply together.”** Check zero days, a stable grid, and a cell that activates one day after its second neighbor.

~~~python
def two_neighbor_late(grid, days):
    board = [list(row) for row in grid]
    rows, cols = len(board), len(board[0])
    directions = ((1, 0), (-1, 0), (0, 1), (0, -1))

    for _ in range(days):
        changes = []
        for row in range(rows):
            for col in range(cols):
                if board[row][col] != ".":
                    continue
                neighbors = 0
                for dr, dc in directions:
                    nr, nc = row + dr, col + dc
                    if 0 <= nr < rows and 0 <= nc < cols and board[nr][nc] == "S":
                        neighbors += 1
                if neighbors >= 2:
                    changes.append((row, col))

        if not changes:
            break
        for row, col in changes:
            board[row][col] = "S"

    return sum(row.count(".") for row in board)
~~~

#### Q4

This problem asks us to count subarrays by sum and length. First, I want to confirm that values can be negative and lengths have both limits.

A brute force solution is to check every start and end. With running sums, this still takes O(n²) time. Since a subarray sum is the difference of two prefix sums, we can do better with a frequency map of valid starts. The key idea is to count starts with prefix sum `prefix[end] - target`. I add the new eligible start and remove the expired one. For each end, I count the matching starts. When the loop ends, I have counted all valid pairs of indices.

The expected time is O(n), and the space is O(n). Remember **“Only valid starts count.”** Check negative values, repeated prefix sums, and equal length limits.

~~~python
def count_runs(values, target, min_len, max_len):
    prefix = [0]
    for value in values:
        prefix.append(prefix[-1] + value)

    counts = {}
    answer = 0

    for end in range(min_len, len(prefix)):
        valid_start = end - min_len
        added = prefix[valid_start]
        counts[added] = counts.get(added, 0) + 1

        expired_start = end - max_len - 1
        if expired_start >= 0:
            expired = prefix[expired_start]
            counts[expired] -= 1

        answer += counts.get(prefix[end] - target, 0)

    return answer
~~~

### Q4の追加練習 — Cross-Channel Update Count

Implement `count_cross_channel_pairs(updates)`. There are `1_000_000_000` slots, indexed from zero. Every slot starts inactive, represented by channel `0`. Each update `[index, value]` assigns the given channel to that slot. A value of zero clears the slot. After each update, return the current number of adjacent pairs whose two channels are both positive and different. Count each pair once.

There are up to `200_000` updates. Every index is valid and each channel is between zero and `1_000_000_000`. Return one count per update. For example, `[[2, 7], [1, 5], [3, 7], [3, 8], [2, 0], [0, 9]]` returns `[0, 1, 1, 2, 0, 1]`.

This is a practice variation with clearing and a large index range. The public LeetCode problem counts pairs with the same color. [LeetCode 2672](https://leetcode.com/problems/number-of-adjacent-elements-with-the-same-color/)

#### Answer

This problem asks us to report the pair count after each update. First, I want to confirm that a zero channel clears a slot. A brute force solution scans every slot after each update. This takes O(nq) time, where n is the slot count and q is the number of updates. Since only two pairs can change, we can do better with a dictionary. I keep the active slots and the current total. For each update, I subtract the old contributions and add the new ones. Then I update the slot and save the total.

The expected time is O(q). Working space is O(k), where k is the maximum number of active slots at any time. The output takes O(q) space. Remember **“Only two pairs can change.”** Check a repeated assignment, a clear, an end slot, and equal neighboring channels.

~~~python
def count_cross_channel_pairs(updates):
    channels = {}
    counts = []
    total = 0

    for index, channel in updates:
        old_channel = channels.get(index, 0)
        for neighbor in (index - 1, index + 1):
            other = channels.get(neighbor, 0)
            if other:
                if old_channel and old_channel != other:
                    total -= 1
                if channel and channel != other:
                    total += 1

        if channel:
            channels[index] = channel
        else:
            channels.pop(index, None)
        counts.append(total)

    return counts
~~~
