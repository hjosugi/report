# AZ-104 更新アセスメントの全25問

Microsoft Certified: Azure Administrator Associate（AZ-104）の更新アセスメントで出題された25問を、出題分野ごとに並べ直したもの。各問に正解と、なぜその選択肢になるのかを付けた。問題文は出題時の英語を残し、選択肢には日本語の補足を入れた。

| 分野 | 章 | 主な論点 |
| --- | --- | --- |
| App Service とコンテナ | [1. App Service プランとコンテナ](01-app-service-containers.md) | プランのOS分離、GitHub Actions、ACIのVNet配置 |
| ストレージとネットワーク | [2. ストレージとネットワーク](02-storage-network.md) | 冗長性、SAS、ライフサイクル、Bastion、NSG |
| バックアップとコンピューティング | [3. バックアップと仮想マシン](03-backup-compute.md) | 論理削除、拡張ポリシー、ディスク上限、VMシリーズ |
| ID とガバナンス | [4. ID とロール](04-identity.md) | 管理者ロール、管理単位、削除ユーザーの復元 |

## 先に押さえる5点

- **App Service プランは OS とリージョンで分かれる。** Windows と Linux は同じプランに混在できない。逆に、同じ OS なら基盤の Windows Server の版や Linux ディストリビューションが違っても1つのプランに同居できる。
- **ACI を VNet に置くには、同じリージョンの委任済みサブネットが要る。** VM や App Service が使っているサブネットには追加できない。
- **ZRS はプライマリリージョン内の3ゾーンに3コピー。** GRS/GZRS はプライマリ3＋セカンダリ3で6コピー。
- **NSG のカスタム規則の優先度は 100〜4096。** 数値が小さいほど先に評価される。
- **Recovery Services コンテナーの論理的な削除は、VM・Azure Files・SQL Server のバックアップをまとめて保護する。** 有効化はコンテナー単位。

## 出典と前提

2026年12月9日に、AZ-104 更新アセスメントのセッションで出題された問題と正解をもとに整理した。Azure の仕様は変更されるため、判断に迷う場合は各章から Microsoft Learn の該当ページを確認する。ランタイムや価格レベルなど、プラン作成時に選ぶ項目の最新の対応表は [App Service の OS とランタイム](https://learn.microsoft.com/azure/app-service/overview) を参照する。
