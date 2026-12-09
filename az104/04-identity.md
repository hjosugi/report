# 4. ID とロール

Microsoft Entra ID の管理者ロールと、権限の適用範囲を絞る仕組みを扱う章。ロールは「何ができるか」、管理単位は「どこまでできるか」を決める。

## Q23. グループへのライセンス割り当てとパスワード リセットの両方

**問題**　Admin1 に、Microsoft Entra グループへのライセンス割り当てと、Microsoft Entra ユーザーのパスワード リセットの両方を許可する。どのロールを割り当てる？

**選択肢**　Billing Administrator / Helpdesk Administrator / License Administrator / User Administrator

**正解**　User Administrator

**理由**　User Administrator はユーザーとグループの管理権限を持ち、グループへのライセンス割り当てとユーザーのパスワード リセットの両方を実行できる。License Administrator はライセンスの割り当てはできるがパスワード リセットはできない。Helpdesk Administrator は一般ユーザーのパスワード リセットはできるが、グループへのライセンス割り当てはできない。Billing Administrator はサブスクリプションの購入やサポート チケットが中心で、どちらも担当しない。

## Q24. 特定部門だけにユーザー管理を委任する

**問題**　複数部門があり、Azure サブスクリプションは1つ、全従業員のユーザー アカウントは同じ Microsoft Entra テナントにある。1つの部門のユーザー管理だけに権限を委任するには、何でユーザー アカウントを整理する？

**選択肢**　administrative unit / security group / resource group / workspace

**正解**　administrative unit

**理由**　管理単位（administrative unit）は、ユーザー・グループ・デバイスを部門や拠点ごとの論理コンテナにまとめ、管理ロールの適用範囲をその中だけに制限する。対象部門のユーザーを管理単位に入れ、その管理単位をスコープに User Administrator などを割り当てれば、部門内のユーザー管理だけを委任できる。セキュリティ グループはリソースへのアクセス権の一括付与、リソース グループは Azure リソースのコンテナ、ワークスペースは Log Analytics など特定サービスの作業領域であり、Entra ID の管理スコープにはならない。

## Q25. 削除したユーザーを復元できる期間

**問題**　Microsoft Entra テナントの User1 を削除した。User1 オブジェクトを復元できる最大日数は？

**選択肢**　7日 / 30日 / 90日 / 48時間

**正解**　30日

**理由**　Entra ID でユーザーを削除すると、すぐには完全削除されず、既定で30日間は論理的な削除の状態で保持される。この期間内なら、ユーザー オブジェクトとグループ メンバーシップやロールなどのプロパティを復元できる。30日を過ぎると完全削除が始まり、手動で完全削除した場合も即座に復元できなくなる。
