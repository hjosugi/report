# 3. バックアップと仮想マシン

Azure Backup の保護範囲と、仮想マシンのサイズ・世代・シリーズを扱う章。バックアップは「どのコンテナーで何を保護するか」、VM は「リサイズで何が残るか」が判断の分かれ目になる。

## Q16. 論理的な削除が保護するバックアップ

**問題**　Recovery Services コンテナーの Vault1 で論理的な削除（soft delete）が有効になっている。Vault1 には VM1、ファイル共有 share1、Azure VM 上の SQL Server である SQL1 のバックアップがある。論理的な削除で保護されるのはどれか。

**選択肢**　share1 のみ / VM1 と SQL1 のみ / VM1 のみ / VM1・share1・SQL1

**正解**　VM1、share1、SQL1

**理由**　論理的な削除はコンテナー単位で有効になり、Recovery Services コンテナーが扱う主要なワークロードをまとめて保護する。Azure VM、Azure Files、Azure VM 上の SQL Server のいずれも対象で、削除しても既定の保持期間（14日）は復元できる。

## Q17. 12時間ごとのバックアップに必要なポリシー

**問題**　Azure VM を12時間ごとにバックアップする。最初に何を作成する？

**選択肢**　Backup コンテナーのバックアップ ポリシー / Recovery Services コンテナーの標準バックアップ ポリシー / Recovery Services コンテナーの拡張バックアップ ポリシー

**正解**　Recovery Services コンテナーの拡張バックアップ ポリシー

**理由**　Azure VM のバックアップは Recovery Services コンテナーで管理する。標準ポリシーは1日1回（または週次）までしか設定できない。拡張（Enhanced）ポリシーなら、4・6・8・12・24時間ごとの定期バックアップを組める。Backup コンテナーはマネージド ディスク、Blob、PostgreSQL など別のワークロード向けで、Azure VM 本体には使わない。

## Q18. Recovery Services コンテナーにバックアップできるデータ ディスク

**問題**　Computer1 に DiskA 512 GB、DiskB 30 TB、DiskC 26 TB、DiskD 2.0 TB がある。Vault1 にバックアップできるデータ ディスクはどれか。

**選択肢**　DiskA のみ / DiskA と DiskB のみ / DiskA・DiskB・DiskC のみ / 4つすべて

**正解**　4つすべて

**理由**　Azure VM のバックアップは、データ ディスク1つあたり最大 64 TB、VM 全体の合計で最大 512 TB まで対応する。DiskA〜DiskD はどれも 64 TB 以下で、合計も約 58.5 TB と 512 TB を下回るため、すべてバックアップできる。

## Q19. データ ウェアハウス向けの VM シリーズ

**問題**　Azure VM でデータ ウェアハウスを動かす。VM1 に最適な VM の種類は？

**選択肢**　Compute optimized（Fasv7） / General purpose（D） / HPC（H） / Memory optimized（M） / Storage optimized（Ls）

**正解**　Storage optimized（Ls-Series）

**理由**　Ls シリーズは高いディスク スループットと I/O 性能を持ち、ビッグデータ処理や大規模トランザクション DB、データ ウェアハウス向けに最適化されている。F は CPU 比率が高い Web・バッチ向け、D は汎用、H は RDMA を使う HPC 向け、M は SAP HANA のような大規模インメモリ向けである。

## Q20. 可用性ゾーンをまたげる最大数

**問題**　East US に VMSS1 を8インスタンスで展開する。VMSS1 が使える可用性ゾーンの最大数は？

**選択肢**　1 / 2 / 3 / 4

**正解**　3

**理由**　可用性ゾーンに対応するリージョンには、物理的に独立した3つのゾーン（1・2・3）がある。インスタンスが8台でも、1リージョンで使えるゾーンは3つまで。8台は 3・3・2 のように3ゾーンへ分散される。

## Q21. リサイズ後に残るもの

**問題**　VM1 には C:\ の File1、D:\ の File2、実行中の App1、接続中の User1 がある。VM1 をリサイズしたとき残るのは？

**選択肢**　File1 と File2 のみ / File1 と App1 の状態のみ / File1・File2・App1 の状態のみ / File1・File2・App1・User1 の接続 / File1 のみ

**正解**　File1 のみ

**理由**　リサイズでは VM が再起動され、多くの場合別の物理ホストへ再割り当てされる。C:\ はマネージド ディスク上の OS ディスクなので File1 は残る。Windows VM の D:\ はホスト直結の一時ディスクで、再割り当てや再デプロイで消えるため File2 は失われる。メモリ上の App1 の状態と User1 のセッションも再起動でリセットされる。

## Q22. Windows Server 2025 Datacenter: Azure Edition で選べるセキュリティの種類

**問題**　Windows Server 2025 Datacenter: Azure Edition の VM を展開する。選択できるセキュリティの種類は？

**選択肢**　Standard のみ / Standard か trusted launch のみ / Standard・trusted launch・confidential / trusted launch か confidential のみ

**正解**　Standard、trusted launch、confidential

**理由**　Windows Server 2025 Datacenter: Azure Edition は第2世代（Gen2）のイメージで、3種類すべてに対応する。Standard は従来構成、trusted launch はセキュア ブートと vTPM でブートキットやルートキットを防ぎ、confidential は対応する VM サイズ（DCasv5/ECasv5 など）を選ぶことでハードウェアベースのメモリ暗号化を有効にする。
