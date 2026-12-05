# 生产排障样本（含真实客户信息 · 慎传）

这 15 个文件是当年生产值班留在源码目录里的**运行痕迹**（多为 SQL*Plus 直接 `select` 出来的结果，粘贴存成 txt），
从 `post/`、`gsm/sales`、`mnvo/sales`、`sales/` 移出、集中到这里，因为它们带真实号码与客户数据 —— 属于个人数据，不是代码。

| 文件 | 原位置 | 实际内容（已核对文件头） |
|---|---|---|
| `post__scan.txt`、`post__scan_n.txt`、`post__scan_dc.txt`、`post__scan_dp.txt` | `post/` | `select * from debug` 一类的 SQL*Plus 输出，列含 `DEBUG_TIME`、`MSG`，带号码明细 |
| `post__F_error.txt` | `post/` | `select * from bat_post_save` 的输出，列为 `STN_`、`PAGE_NO`，即投递失败待重发记录 |
| `post__hk_station.txt` | `post/` | 香港站点相关记录 |
| `post__on.lst` | `post/` | 在线号码清单 |
| `post__out1` | `post/` | 投递输出样本 |
| `post__a.dat`、`post__dead.letter` | `post/` | 死信/残留数据 |
| `sales__PRNINV.TXT`、`gsm__prninv.txt`、`mnvo__prninv.txt` | 各前端 | 发票打印流样本，首列即客户号码（如 `13809897977`），后接账期等字段 |
| `gsm__sqlnet.log`、`mnvo__sqlnet.log` | 各前端 | Oracle 客户端日志，`Fatal OSN connect error 12154`，含主机名 `dgdbs`、实例名 |

## 使用规则

1. **不复制、不外发、不进截图**。要拿去做测试数据，先做号码脱敏（保留前 3 位，其余替换）。
2. 用法：`scan*.txt` 是投递扫描阶段的现场快照，`F_error.txt` 是同一批的失败侧，
   两者可与 `02_数据库/proc_queue/post_tran.sql` 的批处理逻辑对照，解释"某批为何重发"。
3. 编码为 GBK，用 `iconv -f gbk` 或记事本按 ANSI 打开；按 UTF-8 读会全篇乱码。
4. 本目录不纳入 `BASELINE.sha256`（不参与自动统计，便于按合规要求单独清除）。
