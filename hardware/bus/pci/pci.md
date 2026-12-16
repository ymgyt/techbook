# PCI

PCIとPCIeの話

* Bus,Device,Functionの3つの整数の組でデバイスを識別する
  * `lspci`で確認できる


## Bus master

* 自分からtransactionを開始できるdevice
  * DMAするのに必要?
