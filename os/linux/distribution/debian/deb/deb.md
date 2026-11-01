# deb

```text
hello.deb
│
├── debian-binary
│
├── control.tar.xz
│   ├── ./control
│   ├── ./conffiles
│   └── ./postinst
│
└── data.tar.xz
    ├── ./usr/bin/hello
    ├── ./usr/bin/hi
    └── ./etc/hello.conf
```

top levelは ar で以下の3 fileを保持。top levelにはdirという概念がないので、arでよい。

```
debian-binary
control.tar.xz
data.tar.xz
```

* controlとdataを分けているので、実際のbinを解凍することなく、conrol(meta)情報にアクセスできる

* ar, tar は障害復旧の観点でも重要(なければcopyしてくる、busybox使う等)

