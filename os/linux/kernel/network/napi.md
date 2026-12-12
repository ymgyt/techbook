# NAPI

New APIだが、v2.5登場で、Newではない

## `softnet_data`

* Per CPUで管理するべきデータを保持するためのstruct
* `napi_struct` をlist化するための、`list_head`を保持


## `napi_struct`

* NIC driver / queue 毎のnapi polling を管理する
* これを `softnet_data` に登録(link) することで、softirq で polling される
