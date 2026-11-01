# PCIe の起動処理

PCIe driverがprobe() されるまでの概要

1. CPUがUEFI firmwareを実行
  * PCIe Root Complexを初期化

2. UEFIがBARを設定

3. UEFI が ACPI形式でkernelに情報を伝える
  * PCI host bridge
  * Configuration spaceへのアクセス方法

4. Bootloaderがkernelを起動

5. UEFIが用意したACPI情報で、PCIe host bridgeの先を調べる
  * walk / discrovery process

6. pci_device として認識した情報を表現

7. driver と照合してprobe() を呼ぶ
