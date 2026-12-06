# 定額・無償枠で使えるAI API　LLM・音声認識・顔認識の料金と制約

調査日　2026年12月6日（日本時間）

**コーディングエージェントにLLMを月額固定で使わせるなら、OpenCode Go（月$10）を比較の基準にしたい。** Claude Code、Codex、OpenClaw、Hermes、Piなどで検証済みで、Decision・Embeddingの専用エンドポイントもある。Tencent Token PlanとAlibabaのプランは安いが、自作スクリプトやバックエンドからのAPI呼び出しを規約で禁じている。音声認識は定額より従量が安く、OpenAIのwhisper-1は2027年2月26日に停止する。顔認識は大手クラウドがすべて従量で、定額ならLuxand.cloudが候補になる。[OpenCode Go](https://opencode.ai/v2/docs/console/go/)／[Tencent](https://www.tencentcloud.com/document/product/1300/81315)／[OpenAIの廃止予定](https://developers.openai.com/api/docs/deprecations)／[Luxand.cloud（解説サイト）](https://us.fitgap.com/products/luxand-cloud)

「定額」は、月額が固定で、利用枠（クレジット、5時間枠、週枠）が決まっているプランを指す。無制限ではない。料金は調査時に公式ページで確認した値を使い、公式で確認できなかった値は表に「解説サイト」と書いた。実際の契約とAPI呼び出しは行っていない。

## 目的から選ぶ

| やりたいこと | 第一候補 | 選ぶ理由 |
|---|---|---|
| OpenCode、Claude Code、Codexに月額固定でモデルを使わせる | OpenCode Go | 月$10から。0日保持（ZDR）のモデルが多く、学習に使う有料エンドポイントは初期設定で遮断される。[公式](https://opencode.ai/v2/docs/console/go/) |
| 同じ契約で音声認識（ASR）も使う | StepFun Step Plan | 月$9.99から。モデル一覧にstepaudio-2.5-asrがある。[公式](https://platform.stepfun.ai/docs/en/step-plan/overview) |
| テキスト、画像、音声を1つの枠で使う | MiniMax M Plan | 月$22から。動画はExplore以上。[公式FAQ](https://platform.minimax.io/docs/coding-plan/faq) |
| 複数社のモデルを1本のキーで使い、未使用分も繰り越したい | LLM Gateway DevPass | 月$29から。支払額の2倍の利用枠が付く。[公式](https://devpass.llmgateway.io/pricing.md) |
| 録音ファイルを安く文字起こしする | OpenAI gpt-transcribe、Deepgram | 1分あたり$0.0045、$0.0043。[OpenAI](https://developers.openai.com/api/docs/models/gpt-transcribe)／[Deepgram](https://deepgram.com/pricing) |
| 国内事業者のAPIで文字起こしする | さくらのAI Engine | whisper-large-v3-turboを提供し、基盤モデル無償プランがある。[解説](https://smartscope.blog/blog/sakura-ai-engine-pricing-free-private-edition-2026/) |
| 顔の検出・照合を月額固定で使う | Luxand.cloud | 月$9から。無料枠は月500回。[解説サイト](https://us.fitgap.com/products/luxand-cloud) |

## 定額LLM APIの比較

| サービス | 月額 | 枠の仕組み | 自作スクリプトからの利用 | 確認元 |
|---|---|---|---|---|
| OpenCode Go | Go $10、Go Plus $40、Teams 1人$20（2人以上） | 5時間枠は月間枠の20%、週枠は50%で、月曜0:00（UTC）に更新。超過分は任意のExtra Usageで払う | チャットは対象クライアント向け。カスタムUser-Agentと`x-opencode-session`ヘッダを送る設計。DecisionとEmbeddingはヘッダ不要 | [公式](https://opencode.ai/v2/docs/console/go/) |
| Tencent Token Plan | Lite $7、Standard $17、Pro $51、Max $103（月1,000／2,600／7,900／15,900クレジット） | 月ごとに失効し、繰り越せない。1つのルートアカウントで契約できるプランは1つ | 禁止。対応ツール内のみ（OpenClaw、Claude Code、Codex、Cline、Cursor、OpenCodeなど）。違反は停止またはキー失効 | [公式](https://www.tencentcloud.com/document/product/1300/81315)／[FAQ](https://intl.cloud.tencent.com/document/product/1300/81318) |
| StepFun Step Plan | Flash Plus $9.99、Flash Pro $29、Flash Max $59（月1,600M／8,000M／20,000Mクレジット） | 月のクレジット制。時間枠の有無は公式ページ内で記述が分かれる（下の注） | OpenClaw、Claude Code、Hermes-Agent、OpenCodeのほか、OpenAI・Anthropic SDKからの直接呼び出しを記載 | [概要](https://platform.stepfun.ai/docs/en/step-plan/overview)／[接続](https://platform.stepfun.ai/docs/en/step-plan/integrations/reasoning-api) |
| Z.AI GLM Coding Plan | Lite $18、Pro $80、Max $168（年払いは月換算$12.60／$56／$117.60） | 5時間枠が2,000／12,000／28,000クレジット、週枠が10,000／60,000／140,000。平日14:00〜18:00（UTC+8）以外は消費が半分 | 20以上のコーディングエージェントに対応（解説サイト） | [公式（Liteの価格）](https://docs.z.ai/devpack/overview.md)／[Pro・Maxと枠](https://costgoat.com/pricing/glm)／[オフピーク](https://www.toolcolumn.com/learn/glm-coding-plan-pricing-and-credits) |
| Kimi（Kimi Code） | Plus $19、Pro $39、Max $99、Ultra $199 | 新プランは5時間の連続枠のみで、週枠なし。月間クレジットを他の機能と共有する。Goプランは対象外 | CLI、VS Code、Desktop、サードパーティツールの利用が同じ枠に数えられる | [公式の枠の説明](https://www.kimi.com/code/docs/en/kimi-code/membership)／[価格（解説サイト、10月16日時点）](https://redreamality.com/garden/questions/kimi-code-plan-pricing/) |
| MiniMax M Plan（旧Token Plan） | $22／$55／$132。公式ページの控えでは旧名Plus／Max／Ultra。9月30日にGo／Explore／Buildへ改称したと解説サイトが記載 | テキスト、画像、音声が1つの枠。5時間枠と週枠があり、動画は週枠のみ。動画はExplore以上 | MiniMax Codeアプリと、他ツール向けのAPIキー。本番アプリには従量のキーを勧めると解説サイトが記載 | [公式の価格](https://platform.minimax.io/docs/guides/pricing-token-plan.md)／[公式FAQ](https://platform.minimax.io/docs/coding-plan/faq)／[解説サイト](https://costgoat.com/pricing/minimax) |
| Alibaba Token Plan、Coding Plan | Token Plan個人版はLite $8（期間限定$6）、Essential $16（$10）、Standard $25（$18）、Pro $80。Coding Plan Proは月200元（解説サイトは$50） | クレジット制。Coding Planは販売数限定で、売り切れ後は購入できない | 禁止。対話型のコーディング・エージェントツール内のみ。自動スクリプトとアプリのバックエンドは不可で、違反は停止またはキー失効 | [Token Plan](https://alibabacloud.com/help/en/model-studio/token-plan-overview)／[利用範囲](https://www.alibabacloud.com/help/doc-detail/3046862.html)／[Coding Plan](https://www.alibabacloud.com/help/model-studio/coding-plan) |
| Xiaomi MiMo Token Plan | Lite $6、Standard $16、Pro $50、Max $100（39／99／329／659元） | 月のクレジットが4.1B／11B／38B／82B | OpenCode、OpenClaw、Claude Codeなどに対応と記載 | [公式](https://mimo.mi.com/docs/en-US/tokenplan/Token%20Plan/subscription) |
| LLM Gateway DevPass | Lite $29、Pro $79、Max $179 | 利用枠は支払額の2倍（$58／$158／$358）。高額モデルは週の上限（月間クレジットの10%／12%／15%）。未使用分は契約額まで繰り越せる | コーディングエージェント向け。対象はチャットとコーディングのモデルで、音声認識・画像・動画APIはDevPassのページに記載がない | [公式](https://devpass.llmgateway.io/pricing.md)／[料金](https://llmgateway.io/pricing.md) |

注意点は次のとおり。

- StepFun：取得した概要ページの本文はクレジットを月内にいつでも使えるとしている。一方、検索結果に出た同じページのFAQは5時間枠と週枠があると書いている。どちらが現行かは確定できていない。
- Alibaba：個人版Token Planは中国（北京）リージョンのみで提供中という記載が、Alibaba Cloud中国サイトのヘルプ（help.aliyun.com）にある。国際ページの米ドル表示と食い違うため、契約前にリージョンを確認したい。[ヘルプ](https://help.aliyun.com/en/model-studio/token-plan-personal-overview)
- DevPass：10月15日から、料金は同じで含まれる利用枠が減った。返金は初月14日以内で、利用が枠の10%未満の場合に限る（10月15日より前の支払いは20%未満）。
- Kimi：新プランでは5時間の連続枠が残り、週枠はなくなった。旧プランは両方が残る。
- Z.AI：購入後の返金はないと解説サイトが記載している。

契約前に確認したいのは、5時間・週・月の枠、対象ツール、データを学習に使うか、日本から払える決済方法の4点。「禁止」とされるTencentとAlibabaも、OpenCodeやOpenClawのような対象ツール経由なら範囲内になる。常駐処理やバックエンドから呼ぶ用途には向かない。

## OpenCode Goと音声入力

OpenCode Goの公式ページに、音声認識・音声合成のモデルはない。載っているのは、プライバシーの表に出るテキストモデル31個、Decisionモデル3個（Jev 1.14、Gemini Decision 1、GPT 6 Luna Decision）、Embeddingモデル3個（text-embedding-3-small、Qwen3 Embedding 8B、Gemini Embedding 2）。Decisionモデルは状態（state）についての質問に答えるモデルで、テキストは生成しない。[公式](https://opencode.ai/v2/docs/console/go/)

OpenCodeに音声入力を足すプラグインは、OpenCode Goとは別のAPIキーが必要になる。

| パッケージ | 状況 | 対応エンジン |
|---|---|---|
| [opencode-voice](https://www.npmjs.com/package/opencode-voice) 0.1.4 | npmに公開。最終更新は2026年4月4日 | Deepgram（ストリーミング）、Groq Whisper、OpenAI Whisper。いずれもクラウドAPI。言語は指定でき、省略すると自動判定 |
| [@moozie/opencode-voice](https://www.npmjs.com/package/@moozie/opencode-voice) 0.0.2 | 2026年7月22日に更新 | 音声入力プラグインと説明されている。対応エンジンは未確認 |
| @opencode-ai/voice-mcp | npmに存在しない（404を確認） | なし |

## 音声認識APIの料金

| サービス・モデル | 単価 | 備考 | 確認元 |
|---|---|---|---|
| OpenAI gpt-transcribe | 1分$0.0045 | 録音ファイル向け。whisper-1の後継 | [公式](https://developers.openai.com/api/docs/models/gpt-transcribe) |
| OpenAI gpt-live-transcribe | 1分$0.017 | リアルタイム向け | [解説サイト](https://www.cekura.ai/blogs/whisper-api-pricing) |
| OpenAI whisper-1 | 1分$0.006 | 2027年2月26日に停止 | [停止日（公式）](https://developers.openai.com/api/docs/deprecations)／[単価（解説サイト）](https://www.cekura.ai/blogs/whisper-api-pricing) |
| Deepgram Nova-3、事前録音 | 単一言語$0.0043、多言語$0.0052（1分） | 従量課金。新規は$200の無料クレジット | [公式](https://deepgram.com/pricing) |
| Deepgram Nova-3、ストリーミング | 単一言語$0.0048、多言語$0.0058（1分） | 販促価格。通常は$0.0077と$0.0092 | [公式](https://deepgram.com/pricing) |
| さくらのAI Engine（whisper-large-v3-turbo） | 60秒あたり0.5円（税込） | 無償プランは枠を超えるとレート制限で、課金されない。申込数に上限があり、支払いはクレジットカードのみ。1ファイル最長30分・30MB | [料金](https://smartscope.blog/blog/sakura-ai-engine-pricing-free-private-edition-2026/)／[仕様](https://knowledge.sakura.ad.jp/47088) |

OpenAIが2026年8月26日に告知し、2027年2月26日に停止するのは次の5つ。後継はgpt-live-transcribeまたはgpt-transcribe。

- whisper-1
- gpt-4o-transcribe
- gpt-4o-mini-transcribe
- gpt-4o-transcribe-diarize
- /v1/audio/translations（後継は/v1/realtime/translations）

gpt-4o-mini-transcribe（約$0.003/分）からgpt-transcribeへ移ると、1分あたり約50%上がると解説サイトが指摘している。Azure OpenAIのwhisperは、OpenAIより早い2026年12月15日に退役するという解説もある。[解説サイト](https://ecorpit.com/openai-whisper-1-transcribe-shutdown-february-2027/)

月10時間（600分）の事前録音を文字起こしした場合の単純計算は、whisper-1が$3.60、gpt-transcribeが$2.70、Deepgramが$2.58。

定額に音声認識が含まれるプランは、公式ページで確認できたものが2つある。StepFunのモデル一覧にstepaudio-2.5-asr、AlibabaのToken Plan（チーム版）の一覧にqwen-audio-3.0-asr-flashがある。MiniMaxは公式の文面が「speech」とだけ書いていて、認識か合成かを特定できなかった。[Alibaba](https://www.alibabacloud.com/help/ja/model-studio/token-plan-team-overview)

## 顔・画像認識APIの料金

| サービス | 料金 | 制約 | 確認元 |
|---|---|---|---|
| Amazon Rekognition | 画像1枚$0.0010（月100万枚まで、米国東部）。顔検出はGroup 2、顔の照合・検索はGroup 1。無料枠は各グループ月1,000枚（12か月間と解説サイトが記載）。Face Livenessは1回$0.015から（解説サイト） | 同じ画像に2つのAPIを使うと2枚と数える（解説サイト） | [公式](https://aws.amazon.com/rekognition/pricing/)／[Liveness](https://hyperverge.co/blog/face-liveness-detection/) |
| Azure Face API | 無料枠は月30,000トランザクション（毎分20件まで）。標準の単価は取得ページに表示されなかった。Face Livenessは発表時に1,000件$15 | 識別・検証・Livenessは事前審査（Limited Access）が必要 | [公式](https://azure.microsoft.com/ja-jp/pricing/details/cognitive-services/face-api)／[Liveness発表](https://techcommunity.microsoft.com/blog/azure-ai-foundry-blog/announcing-face-api-liveness-pricing/4066296) |
| Google Cloud Vision | 月1,000ユニットまで無料。以降は顔検出が1,000ユニット$1.50（500万ユニットまで） | 顔の検出のみ。個人の照合や生体検知は機能一覧にない | [公式](https://cloud.google.com/vision/pricing/?hl=ja) |
| Luxand.cloud | Free 月500回、Start $9（1,500回）、Lite $19（5,000回）、Basic $39（10,000回）、Pro $99（20万回）、Business $249（50万回）、Enterprise $1,949（250万回） | 超過単価の掲載なし。毎分の上限と保存できる顔の数がプランごとに決まる。満額使い切ると1,000回あたりStartが$6.00、Proが約$0.50 | [fitgap](https://us.fitgap.com/products/luxand-cloud)／[stork.ai](https://stork.ai/en/luxand-cloud)／[xpay.sh（2026年5月9日時点）](https://www.xpay.sh/agent-ready-index/luxand/)（いずれも解説サイト） |
| Realeyes VerifEye | 公開単価を確認できなかった | 人間の生体検知（liveness）に特化し、個人の識別とは目的が異なる | [Realeyes](https://realeyes.ai/blog/liveness-detection-service-pricing/) |

Luxandは掲載サイトによって旧価格が残っている（Basicを$19とする掲載もある）。ここでは、日付が2026年5月9日と分かるxpay.shの掲載と、複数のサイトで一致した値を使った。公式の料金ページ（luxand.cloud/pricing）は取得していないため、契約前に[公式の料金ページ](https://luxand.cloud/pricing)で確認したい。

## 要約AIの数字で、確認結果が食い違った点

この調査の元になったAI要約には、公式情報と合わない記述が含まれていた。

| 要約の記述 | 確認できたこと |
|---|---|
| @opencode-ai/voice-mcpで音声入力できる | npmに存在しない。実在するのはopencode-voiceと@moozie/opencode-voice |
| opencode-voiceはローカルのwhisper.cppにもつながる | READMEが挙げるのはDeepgram、Groq、OpenAIのクラウドAPIだけ |
| MiniMaxは$22／$55／$132／$200の4段 | 公式ページは3段（$22／$55／$132）。$200の段は確認できなかった |
| MiniMaxは音声認識と音声合成の両方を含む | 公式の文面は「speech」とだけ書き、種別を特定できなかった |
| Alibaba Token Planは$50から | $50は販売数限定のCoding Plan Pro（月200元）。Token Plan個人版は国際ページで$8から |
| StepFun Step Planは$9.99／$29／$59 | 公式の概要ページと一致。$6.99や$99を挙げる解説は公式ページと合わない |
| DevPassは未使用枠を最大50%繰り越せ、初回14日の返金がある | 一致。繰り越しは契約額まで（利用枠の50%）。返金は初月14日以内で利用10%未満が条件 |
| Realeyes VerifEyeは1回$0.10〜$0.11 | VerifEyeの公式単価は確認できなかった。この範囲はSourceForgeの別製品（ARGOS ID Check）の掲載値と一致する |
| Whisper APIの定額（月$99で10,000分） | 該当する公式情報を確認できなかった。名称の近いWhisperAPIの公開プランは別の価格 |
| Rekognitionは東京リージョンが1,000枚$1.30 | AWSの取得結果に東京の単価がなく、未確認 |
| Xiaomi MiMoは宣伝文句に否定的な報告がある | 今回は該当する報告を確認できなかった |

## 確認できなかった項目

- 確認できなかった定額・従量サービス：Volcengine Ark Coding Plan、SCNet Token Plan、Subconscious、Umans AI、AudD、ai-engine.net、Exadel CompreFace
- 公式で確認できず、解説サイトの値を使った項目：Z.AIのProとMaxの価格と枠、Kimiの価格、Luxandの価格、gpt-live-transcribe、whisper-1の単価、Face Livenessの単価
- 公式ページの一部は、12月5日前後の保存コピーを読んだ。直近の改定は反映されていない可能性がある。
- 各社のプランは枠の改定が頻繁にある。今回の値は2026年12月6日時点のもの。
