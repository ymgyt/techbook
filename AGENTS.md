# データ構造の図

- Typst と CeTZ を使い、`/lib/diagram.typ` から `diagram`、`record`、`ptr`、必要に応じて `label` を import する。
- 黒の細い罫線を使い、構造体名は枠の上に置く。フォント、線幅、矢印の設定は `lib/diagram.typ` に集約する。
- 背景色の意味は全図で統一する。`record` の操作テーブルには `role: "ops"`（薄い緑）、処理対象のデータ（例 `sk_buff`）には `role: "data"`（薄い黄）を指定する。それ以外や判断に迷う場合は `role` を省略して白にする。
- 個別の図にはデータと配置を書く。座標の単位は pt で、右が x の正方向、下が y の正方向。
- ファイル名は、単独でも内容が分かる snake_case にする。同名の `.typ` と `.svg` を同じディレクトリに置き、Markdown から SVG を相対パスで参照する。
- 実例は `os/linux/kernel/network/socket/socket_fd_and_ops.typ`。

図を更新したら SVG を再生成し、文字と矢印の重なりを確認する。
共通ライブラリを変更した場合は、それを使う図も再生成する。

以下は図のディレクトリから実行する例。編集中は `compile` を `watch` に変更できる。

```sh
typst compile --root "$(git rev-parse --show-toplevel)" socket_fd_and_ops.typ socket_fd_and_ops.svg
```
