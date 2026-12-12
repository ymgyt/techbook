# 実行コンテキスト

実行 contextとして以下の２つがある

* process context
  * user/kernel process に紐づく
  * 割り込みにより割り込みcontextに移行する

* 割り込み(IRQ) context
  * 特定のプロセスに紐づかない
  * 割り込まれたプロセスのkernel stack 上で実行される
  * soft irq context
    * hard irq contextから復帰される前に実行される
  
