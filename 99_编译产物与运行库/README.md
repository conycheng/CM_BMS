# 99 编译产物与运行库（保留，不入基线）

这里的 389 个文件（130 MB）是**构建输出**，不是手写代码。按你的选择"全部保留、只集中隔离"：
它们从各源码目录移出，统一放这里，源码目录因此只剩可读的 `.pbl/.pc/.sql/.ini`。

**用途**：这台机器上的原始归档是唯一副本，`.pbd`/`.exe` 是当年现场运行物，
配合 `.pbl` 可反推 1998–2003 年间某次上线的真实行为（源码与其编译结果可能不一致）。
**清洗/迁移到新平台时**，本目录整体可丢弃；`BASELINE.sha256` 也不覆盖这里。

## 内容

| 目录 | 文件数 | 体积 | 说明 |
|---|---:|---:|---|
| `前端PB编译产物/` | 320 | 116.2 MB | 见下表，按四个前端模块分 |
| `后台Unix可执行/` | 30 | 13.1 MB | `post/` 12：`post`、`post_mupp`、`post_ctc`、`post_q`、`que_rpc`、`core`、`.o`、日志；`rpc/` 18：`server.o`、`bt/btserver`、`bt/btrelay`、`run_sql`、`tmpa*.cud` |
| `后台ProC生成C/` | 25 | 0.5 MB | `post/` 14、`rpc/` 11：Pro*C 预编译输出与 rpcgen 生成桩（`*_svc.c`、`*_clnt.c`、`*_xdr.c`） |
| `零字节空文件/` | 11 | 0 B | 文件名编码为 `模块__原文件名`（如 `post__gzpost.pc`，即 `post/gzpost.pc`） |
| `缩略图缓存/` | 2 | 0.2 MB | `bmp_Thumbs.db`、`icn_Thumbs.db`（带 Windows 隐藏+系统属性） |

`前端PB编译产物/`：

| 子目录 | 文件数 | 内容 |
|---|---:|---|
| `sales_legacy/` | 160 | 寻呼时代（1996–2000）`SALES.EXE`、`DMS`、`CLUB`、`EPS`、`admin*.pbd` 等 |
| `gsm/` | 70 | GSM 营业前端：6 个 EXE + 55 PBD + PB6 运行库 + `MSCOMM32.OCX` |
| `mnvo_diff/` | 68 | MVNO 版同名产物 |
| `sto_acc/` | 22 | 商务 BMS 库存核算：`BMS_ACC`、`RENT_SUB` 等 |

## 注意

- `.pbd` 是 PowerBuilder 6 的编译库，**不是**反编译可得的源码，只能对照同名 `.pbl` 使用。
- `sales_legacy/` 里 `BMS_6.PBD`、`BMS_17.PBD`、`BMS_18.PBD`、`S.PBD`、`S18.PBD` 五个模块**没有对应 `.pbl`**，
  是已丢失源码的模块，价值最高，别删。
- `后台Unix可执行/post/core` 是当年进程崩溃留下的 core dump，可按需用 `gdb` 查看栈，但需要原机器架构（SunOS/SCO）。
- 两份 `Thumbs.db` 用 `dir -a` 或 `Get-ChildItem -Force` 才看得见。
