# 2. ストレージとネットワーク

Blob・Azure Files の設定と、VNet・Bastion・NSG の設計をまとめた章。ストレージは「冗長性」「認可」「転送の暗号化」、ネットワークは「どの範囲に何を置けるか」が問われる。

## Q8. ZRS のデータ コピー数

**問題**　Standard、ZRS（Zone-redundant storage）でストレージ アカウントを作る。Azure 内に保持されるデータの最小コピー数は？

**選択肢**　2 / 3 / 6 / 9

**正解**　3

**理由**　ZRS はプライマリ リージョン内の3つの可用性ゾーンに、1つずつ同期的に複製する。したがって最小コピー数は3。LRS も単一データセンター内に3コピーを持つが、GRS と GZRS はプライマリ3＋セカンダリ3の6コピーになる。

## Q9. Blob コンテナーへのアクセス認可

**問題**　ストレージ アカウントの Blob コンテナー container1 へのアクセスを構成する。使える認可の種類は？

**選択肢**　Microsoft Entra ID のみ / Entra ID・SAS・証明書のみ / Entra ID・ストレージ キー・SAS のみ / Entra ID・ストレージ キー・SAS・証明書 / ストレージ キー・SAS のみ

**正解**　Microsoft Entra ID、ストレージ キー、SAS のみ

**理由**　Blob Storage の認可は、Entra ID の RBAC、ストレージ アカウント キー（Shared Key）、Shared Access Signature の3通り。証明書は Blob の認可方式としては使わない。アプリが Entra ID に認証するときの資格情報として証明書を使うことはあるが、ストレージ側の認可タイプではない。

## Q10. ライフサイクル管理を使えるストレージ アカウント

**問題**　storage1 は StorageV2、storage2 は BlobStorage、storage3 は FileStorage。ライフサイクル管理を使えるのはどれか。

**選択肢**　storage1 と storage2 のみ / storage1 と storage3 のみ / storage1 のみ / 3つすべて / storage2 と storage3 のみ

**正解**　storage1 と storage2 のみ

**理由**　ライフサイクル管理は Blob のアクセス層の移行や期限切れ削除を行う機能で、汎用 v2（StorageV2）と BlobStorage のアカウントで使える。FileStorage は Azure Files 専用で、Blob のライフサイクル管理には対応しない。

## Q11. HTTP を拒否し SMB 3.0 を必須にする

**問題**　stcontoso01 には Blob と Azure Files があり、クライアントはインターネット経由で HTTP と SMB 2.1 も使っている。HTTP を拒否し、Azure Files の接続を SMB 3.0 以上にするには？

**選択肢**　Secure transfer required を有効にする / CORS を有効にする / プライマリ アクセス キーを再生成する / ファイアウォールを Selected networks にする

**正解**　Secure transfer required を有効にする

**理由**　Secure transfer required は、ストレージへの REST API に HTTPS を強制して HTTP を拒否する。Azure Files 側も暗号化に対応した SMB 3.0 以上が必須になり、SMB 2.1 は拒否される。CORS はブラウザからのクロスドメイン共有、キー再生成は資格情報のローテーション、Selected networks は接続元の制限であり、暗号化やプロトコルの強制ではない。

## Q12. グローバル ピアリング環境の Bastion 台数

**問題**　West US の VNet1（VM 3台）と VNet2（4台）、East US の VNet3（5台）と VNet4（2台）があり、すべての VNet が相互にピアリングされている。すべての VM を Azure Bastion で保護するとき、最小の Bastion ホスト数は？

**選択肢**　1 / 2 / 3 / 4

**正解**　1

**理由**　Azure Bastion は同一リージョンの VNet ピアリングだけでなく、グローバル VNet ピアリング経由の VM にも接続できる。4つの VNet がすべて相互ピアリングされているため、1つの VNet に `AzureBastionSubnet` を作って Bastion を1台置けば、West US と East US の全 VM（計14台）に到達できる。リージョンごとや VNet ごとに用意する必要はない。

## Q13. Bastion を置くために最初にすること

**問題**　VNET1 のアドレス空間は 10.10.1.0/24 と 10.10.2.0/28 で、それぞれ Subnet1 と Subnet2 が使い切っている。Subnet1 の VM1 を Bastion で保護したい。最初に何をする？

**選択肢**　VNET1 に新しいサブネットを追加する / VM1 にパブリック IP を追加する / VM1 に拡張機能を追加する / VNET1 のアドレス空間を変更する

**正解**　VNET1 のアドレス空間を変更する

**理由**　Bastion には `AzureBastionSubnet` という専用サブネット（最小 /26）が必要だが、既存のアドレス空間は Subnet1 と Subnet2 がすべて使っていて空きがない。まず VNET1 に新しい CIDR（例: 10.10.3.0/24）を追加し、その範囲から `AzureBastionSubnet` を作る。Bastion はエージェントレスなので VM にパブリック IP も拡張機能も要らない。

Azure CLI では、既存のプレフィックスも含めて上書き指定する。

```sh
az network vnet update --name VNET1 --resource-group <RG> \
  --address-prefixes 10.10.1.0/24 10.10.2.0/28 10.10.3.0/24
```

## Q14. NSG の受信規則で最も高い優先度

**問題**　NSG1 に受信規則 Rule1 を追加する。Rule1 を NSG1 の受信規則で最も高い優先度にするには、priority に何を設定する？

**選択肢**　0 / 1 / 10 / 100 / 1000

**正解**　100

**理由**　カスタム規則の priority は 100〜4096 の範囲で指定する。数値が小さいほど優先度が高く、先に評価される。範囲内で最小の 100 が最も高い優先度になる。0、1、10 は範囲外なので設定できない。

## Q15. VM からストレージへプライベート IP でアクセスする

**問題**　VM1 から storage1 へプライベート IP アドレスでアクセスできるようにするには、何を使う？

**選択肢**　P2S 接続 / サービス エンドポイント / VPN ゲートウェイ / Azure Front Door

**正解**　サービス エンドポイント

**理由**　サービス エンドポイントは、VNet のプライベート IP 空間と ID を Storage などのサービスに拡張する。VM はインターネットを経由せず、Azure のバックボーン上の直接ルートで storage1 にアクセスできる。P2S はクライアント端末から VNet への VPN、VPN ゲートウェイは拠点間や VNet 間の接続、Front Door は Web 向けのグローバル ロード バランサーである。

補足すると、ストレージ側に VNet 内のプライベート IP を割り当てるのはプライベート エンドポイントで、サービス エンドポイントとは別の機能。この問題は選択肢にプライベート エンドポイントがないため、サービス エンドポイントを選ぶ。
