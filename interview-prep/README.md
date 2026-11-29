# SWE選考を通過した人の体験記と準備

2026年11月30日（JST）確認。本人の公開記事で分かる範囲を、オンライン試験通過・面接通過・オファーに分けて記録した。

## PayPay・CodeSignal

| 本人の公開記事 | 通過した段階 | 本文から分かること |
| --- | --- | --- |
| 2026年・PayPay株式会社、東京Backend | CodeSignal通過 → 45分の技術面接に招待 | 案内には技術、FinTech、志望理由が挙がっていた。点数、具体的な事前練習、最終結果は本文にない。[Reddit](https://www.reddit.com/r/JapanJobs/comments/1uzpyyd/paypay_japan_backend_engineer_interview_after/) |
| 2025年4月・PayPay株式会社、東京Senior SWE | CodeSignal 530/600 → エンジニア面接。その後は不採用 | 面接では自身のプロジェクト設計の説明、並行処理の実装、SQLを求められたという。500超が必要かもしれないという部分は投稿者の推測。[Glassdoor](https://www.glassdoor.com/Interview/PayPay-Senior-Software-Engineer-Interview-Questions-EI_IE3735809.0%2C6_KO7%2C31.htm) |
| 2025年8月・PayPay Japan、Senior Engineer | オファー | 本人が日本のSenior Engineerのオファーを報告。OAの問題数、点数、勉強法の記載はない。[LeetCode Discuss](https://leetcode.com/discuss/post/7121160/paypay-japan-senior-engineer-japan-by-an-fbnc/) |
| 2026年・PayPayカード、Backend | OA通過 → LLD・コーディング面接に招待 | 投稿者がOA通過と次の面接予定を記載。点数や最終結果は本文にない。[Reddit](https://www.reddit.com/r/JapanJobs/comments/1v7vnmj/paypay_card_corp_backend_engineer_interview/) |
| 2024年2月・Capital One | GCA通過 → Power Dayを経てオファー | 400点台前半と本人申告。Q3で時間を使い、Q4も部分点だった。その後、リクルーターから通過とオファーを受けたと追記。同じ点数でPayPayが通過するかは分からない。[Reddit](https://www.reddit.com/r/csMajors/comments/1aiu1kd/capital_one_codesignal_gca/) |
| 2024年8月・Kevin JinのGCA体験記 | 600/600を2回 → 複数社のインターン・新卒面接につながったと記載 | 後半2問で失う時間を減らす工夫、模擬や問題ごとの着手順を扱う。本人も、プラットフォームの変化と個人の経験に基づく記事だと明記している。[Level Up Coding](https://levelup.gitconnected.com/cracking-the-codesignal-general-coding-framework-fc0cd08c156e) |

PayPayの新銀行プロジェクトの採用資料では、書類・コーディングテストの後に部門面接2〜3回を案内している。公開資料からは、求人ごとの合格点や同じ応募での再受験方針は確認できなかった。[PayPay公式採用資料・スライド16](https://speakerdeck.com/paypaycorporation/engineering-for-new-bank-project-recruiting-factbook)

## Google SWE

| 本人の公開記事 | 結果 | 実際に取り組んだこと |
| --- | --- | --- |
| 2025年5月公開、日本語記事「Google からオファーをもらうまで」 | 2024年のオンサイト通過 → 2025年にチームマッチと正式オファー。職位・勤務地は本文に明記なし | 模擬面接を受け、解法を説明した後に10分以内で実装する練習を反復。計算量の理由と、詰まった場面の説明も練習した。10分は本人の練習目標。[note](https://note.com/cockatoo26/n/nbd230dfb18c2) |
| 2025年6月・台湾L4 SWE、Tomu Leeのブログ | 応募直後の不通過を経て、別の機会でL4の正式オファー | 担当者に依頼して模擬面接を受けた。技術3回・行動1回のオンサイトで、複数回を英語で実施。テーマ別の演習と英語で話す練習を勧めている。[Tomu’s Blog](https://tomuli.cc/2025/06/20/google-interview/) |
| 2025年1月・Google L4 SWE、勤務地の記載なし | オファー | 電話面接でフォローアップの方針を誤り、ヒントを受けて修正。オンサイトでは認識違いで時間を使った回もあり、例を確認して実装と追加質問まで進めたと記載。[LeetCode Discuss](https://leetcode.com/discuss/post/6339257/google-l4-interview-experience-offer-by-t06ex/) |
| 2020年・日本、TokyoタグのGoogle SWE | 最終オファーはL4 | コーディング3回、設計1回、行動面接1回との記録。時期が古く、当初の選考レンジと現在の東京L4での実施回数は不明。[LeetCode Discuss](https://leetcode.com/discuss/post/505108/nda-google-l4l5-japan-feb-2020-pending/) |

Googleの対策では、区間・累積和・グラフ・データ構造の既習内容を使い、未見の条件を追加したときに説明と実装を立て直せるかを測る。たとえばWaitlistの優先順を変更し、最初のコードから変える状態・不変条件・テストを説明する。45分は模擬の設定例。ラウンド数、使用言語、設計面接の有無は応募時の案内を確認する。公式の技術面接記事でも、考え方を相手に伝えることを重視している。[Google公式の技術面接記事](https://blog.google/company-news/inside-google/life-at-google/google-engineer-shares-her-technical-interview-tips/)・[Google選考ガイド](https://www.google.com/about/careers/applications/how-we-hire)

## CodeSignalの再受験画面

1. `Assessments`の`Pending`に有効な招待があるか確認する。`Pending 0`なら、現時点で開始できる招待はない。`Completed`では受験結果を確認できる。
2. 受験を依頼した企業に、今回の応募での再受験の可否、新しい招待、締切を確認する。企業は保留中の招待の締切を延長できる。
3. 招待が届いたら、メールまたは同じアカウントの`Assessments`を開く。認定GCAにクールダウンがある場合、招待に表示される次回受験可能日時と期限を確認し、受験可能になったら`Take Now`を使う。

同じ認定GCAの通常枠は30日で最大2回、180日で最大3回。会社独自の試験や別の認定試験では条件が変わる。再受験を始めると新しい結果が今回の招待先に送られる。同じ企業が共有済みの過去結果を持つ場合は、引き続き参照できる。[Assessment Hub](https://support.codesignal.com/hc/en-us/articles/13261900596887-Overview-of-the-Assessment-Hub)・[再受験](https://support.codesignal.com/hc/en-us/articles/360040382593-I-didn-t-do-my-best-on-this-assessment-Can-I-re-do-it)・[Cooldown](https://support.codesignal.com/hc/en-us/articles/11635510785047-What-is-a-cooldown-period-and-how-does-it-impact-my-ability-to-take-an-assessment)・[結果共有](https://support.codesignal.com/hc/en-us/articles/360040380533-How-do-I-share-my-assessment-results-with-potential-employers)・[招待期限の延長](https://support.codesignal.com/hc/en-us/articles/7600321357463-Extend-An-Assessment-Invitation)

## Sakana AIの職種別に確認できたこと

- **Member of Technical Staff、東京、2025年9月**。匿名の本人投稿では技術課題とフォローアップ面接を経てオファーを受け、辞退したと記載されている。[Glassdoor](https://www.glassdoor.com/Interview/Sakana-AI-Interview-Questions-E10701152.htm)
- **Software Engineer、2026年1月掲載**。匿名の本人投稿では技術課題の後に面接へ進み、20分のバグ修正を求められ、その後不採用となった。Product所属かは本文から分からない。[Glassdoor](https://www.glassdoor.com/Interview/Sakana-AI-Interview-Questions-E10701152.htm)
- **Software Engineer (Product)**。公式求人は書類通過後の技術課題を明記。準備方法とオファーまでの両方を書いたProduct SWE本人の公開記事、課題の想定工数・運用費の負担・通過率は、今回確認できなかった。人事インタビューで詳しく述べているのはApplied Research Engineerの事例。[Sakana AI公式求人](https://sakana.ai/careers/software-engineer-product/)・[人事インタビュー](https://www.dodadsj.com/content/261005_sakanaai/)

## Q2〜Q4の調査と練習

受験者の記録、公開カタログの274掲載行を集計した結果、オリジナルの診断問題とPython解答は、[CodeSignal・Googleの根拠と練習問題](evidence-and-practice.md)に掲載している。
