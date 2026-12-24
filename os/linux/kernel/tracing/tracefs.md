# tracefs

## Usage

```sh
# 利用できるevents一覧
sudo cat /sys/kernel/tracing/available_events

# eventに対して提供されている操作
sudo ls /sys/kernel/tracing/events/napi/napi_poll
enable  filter  format  id  trigger

# event format
sudo cat /sys/kernel/tracing/events/napi/napi_poll/format
name: napi_poll
ID: 1559
format:
        field:unsigned short common_type;       offset:0;       size:2; signed:0;
        field:unsigned char common_flags;       offset:2;       size:1; signed:0;
        field:unsigned char common_preempt_count;       offset:3;       size:1; signed:0;
        field:int common_pid;   offset:4;       size:4; signed:1;

        field:struct napi_struct * napi;        offset:8;       size:8; signed:0;
        field:__data_loc char[] dev_name;       offset:16;      size:4; signed:0;
        field:int work; offset:20;      size:4; signed:1;
        field:int budget;       offset:24;      size:4; signed:1;

print fmt: "napi poll on napi struct %p for device %s work %d budget %d", REC->napi, __get_str(dev_name), REC->work, REC->budget
```

## Eventの有効化

```sh
sudo -i
cd /sys/kernel/tracing

# enable
echo 1 out> events/napi/napi_poll/enable

# 表示
cat trace_pipe

# disable
echo 0 out> events/napi/napi_poll/enable
```
