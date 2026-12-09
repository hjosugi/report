# 1. App Service プランとコンテナ

App Service は「アプリ」と「プラン」を分けて考える。アプリはコードと設定、プランはアプリを動かすサーバー群と料金の単位である。プラン作成時に OS（Windows か Linux）とリージョンが固定され、同じ OS・同じリージョンなら複数のアプリを1つのプランに載せられる。この章の前半は、その分離がそのまま出題されている。

## Q1. オンプレミスの Web アプリを移行するときのプラン数

**問題**　Windows Server 2019 の WebApp1、Windows Server 2025 の WebApp2、Ubuntu の WebApp3、Red Hat Enterprise Linux の WebApp4 を Azure App Service に移行する。必要な App Service プランの最小数は？

**選択肢**　1 / 2 / 3 / 4

**正解**　2

**理由**　App Service は PaaS なので、基盤の Windows Server の版（2019 か 2025）は見えず、Windows アプリは1つの Windows プランにまとまる。Linux 側もディストリビューションの違いは吸収され、Ubuntu と RHEL で1つの Linux プランを共有できる。プランは作成時に Windows か Linux のどちらかに決まり、両者は混在できないため、Windows 用と Linux 用の2つが最小になる。

## Q2. GitHub Actions と連携するために変える設定

**問題**　Publish: Code、Runtime stack: Java 21、OS: Linux、Continuous deployment: Disable で WebApp1 を作る。GitHub Actions と連携できるようにするには、どの設定を変更する？

**選択肢**　Continuous deployment / Operating system / Publish / Runtime stack

**正解**　Continuous deployment

**理由**　Continuous deployment を Enable にすると、作成時に GitHub のアカウント・リポジトリ・ブランチを指定して、GitHub Actions のワークフローを自動構成できる。Publish: Code、Java 21、Linux はいずれも GitHub Actions によるビルドとデプロイに対応しており、変更する必要はない。

## Q3. ランタイムスタックが混在するときのプラン数

**問題**　.NET 9 の WebApp1、ASP.NET V4.8 の WebApp2、Java 21 の WebApp3、PHP 8.4 の WebApp4 を配置する。必要な App Service プランの最小数は？

**選択肢**　1 / 2 / 3 / 4

**正解**　2

**理由**　ASP.NET V4.8 は .NET Framework ベースで Windows 専用、PHP 8.4 は App Service では Linux 専用である。この2つだけで Windows プランと Linux プランが1つずつ必要になる。.NET 9 と Java 21 はどちらの OS でも動くため、既にある2つのプランのどちらかに相乗りさせればよい。

## Q4. バックアップが使えないときに最初にすること

**問題**　App Service の WebApp1 でバックアップ オプションが使えない。バックアップできるようにするには、最初に何をする？

**選択肢**　Application settings の変更 / platform settings の変更 / プランのスケールアウト / プランのスケールアップ

**正解**　プランのスケールアップ

**理由**　App Service のバックアップは Free と Shared の価格レベルでは提供されず、Basic 以上が必要になる。価格レベルを上げる操作がスケールアップ。スケールアウトはインスタンス数を増やすだけで、価格レベルは変わらないためバックアップは有効にならない。アプリ設定やプラットフォーム設定の変更でも、プラン側の機能制限は解除できない。

## Q5. VNet に配置できるコンテナ インスタンス

**問題**　West US の VNet1 がある。instance1 は Windows イメージで West US、instance2 は Linux イメージで West US、instance3 は Windows イメージで East US。VNet1 に配置できるのはどれか。

**選択肢**　instance1 と instance2 のみ / instance1 と instance3 のみ / 3つすべて / instance1 のみ / instance2 のみ

**正解**　instance1 と instance2 のみ

**理由**　Azure Container Instances を VNet に配置するには、コンテナー グループを VNet と同じリージョン・同じサブスクリプションに置く必要がある。instance1 と instance2 は West US で一致し、Windows コンテナーも Linux コンテナーも VNet 配置に対応している。instance3 は East US で VNet1 とリージョンが違うため配置できない。

## Q6. 既存サブネットのどこにコンテナを置けるか

**問題**　Subnet1 には VM、Subnet2 には App Service の Web アプリ、Subnet3 にはコンテナ インスタンスが接続されている。新しい container1 を配置できるサブネットは？

**選択肢**　Subnet1 と Subnet3 のみ / 3つすべて / Subnet2 と Subnet3 のみ / Subnet3 のみ

**正解**　Subnet3 のみ

**理由**　ACI を VNet に置くサブネットは `Microsoft.ContainerInstance/containerGroups` に委任されている必要があり、委任済みサブネットにはコンテナー グループ以外を置けない。VM が接続する Subnet1 は委任できず、App Service の VNet 統合に使う Subnet2 は `Microsoft.Web/serverFarms` に委任されている。すでにコンテナが動いている Subnet3 だけが、追加のコンテナを置ける。

## Q7. ACR のイメージを Windows VM で動かすために入れるもの

**問題**　Azure Container Registry に Image1 があり、Windows Server の VM1 がある。VM1 で Image1 を実行するには何をインストールする？

**選択肢**　Azure Storage Explorer / Docker / Hyper-V ロール / .NET Framework 4.8

**正解**　Docker

**理由**　ACR からコンテナー イメージを取得して実行するには、コンテナー ランタイムが必要になる。Windows VM では Docker（または互換のコンテナー ランタイム）を入れて `docker pull` と `docker run` を行う。Storage Explorer は Storage のデータ操作ツール、Hyper-V は仮想化機能、.NET Framework はアプリの実行基盤であり、いずれもコンテナーの実行そのものではない。
