# PCI Configuration Space

* PCIe Device の設定用レジスタの集合
* CPUがBDF addressとregister offsetを指定するとPCI host bridgeがその要求をPCI device(function)に届ける
* 実態はdevice側のregisterにある


## BAR

Base Address Register

* Device のregister はoffset baseでは決められる
  * CPUの物理アドレス空間のどこに配置するかは、決められないので、設定してもらいたい

```
I210 内部
                 Offset
CTRL             0x00000
STATUS           0x00008
RCTL             0x00100
```

`Configuration Space BAR0 = 0x80000000` を設定すると

| CPU がアクセスするアドレス | NIC のレジスタ |
|----------------------------|----------------|
| 0x80000000                 | CTRL           |
| 0x80000008                 | STATUS         |
| 0x80000100                 | RCTL           |


### 疑似コード

```c
void receive_memory_read(uint64_t addr)
{
    if (!memory_space_enable)
        return;

    if (BAR0 <= addr && addr < BAR0 + SIZE) {
        uint64_t offset = addr - BAR0;

        switch (offset) {
        case 0x00000:
            respond(CTRL);
            break;
        case 0x00008:
            respond(STATUS);
            break;
        }
    }
}
```
