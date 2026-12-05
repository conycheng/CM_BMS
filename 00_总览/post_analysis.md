# BMS 代码解读与 post_tran 基线仲裁

> 分析对象：`01.01.CM_BMS/`（1995–2003 润迅 China Motion 传呼 / GSM 营业支撑系统归档）
> 分析日期：2026-12-05
> 性质：只读分析。本文未修改任何源码、配置或 SQL 文件；文中"补丁清单"仅为待确认建议。

---

## 第一部分：仓库整体解读

### 1. 一句话结论

这是一套 **1995–2003 年润迅（China Motion）传呼 / GSM 营业支撑系统的完整遗留资产**：Windows 端 PowerBuilder 6 营业前台 + Oracle 7 数据库 + Unix 端 Pro*C/C 后台进程，通过 **Oracle 表 `POSTDATA` 作为消息队列**、**RS232 `async_hook` 协议**对接 Stratus 寻呼交换机，后期叠加 MUPP/TCP、ONC RPC、GMCC（广东移动）接口与 GSM/MVNO 业务。

关键纠偏：`post` 不是"话单后处理/邮寄账单"，而是 **"投递指令"（posting BMS data to Paging system）**——把营业受理产生的开户/改资料/停机/寻呼指令投递到寻呼交换机。库中无话单表、账单表、出账逻辑；GSM/移动业务是 1999 年后叠加的一层。

规模：**1,666 个文件 / 318.8 MiB**（2026-11-18 归并复核后实测）。

### 2. 核心机制：用数据库表当同步 RPC 通道

```
  PowerBuilder 6 前台（sales 1996 / gsm 2001 / mnvo 2002）
     │  DECLARE sp_post_tran PROCEDURE FOR BMS.POST_TRAN(...)
     ▼
  Oracle 7（BMS schema）
     sp_stnid → sp_build_async_data → POST_TRAN → 表 POSTDATA（消息队列）
     │  前台写槽位（readflag='N'）后自旋等待 RESPCODE 被改写
     ▼
  Unix 后台（Digital Unix / Alpha，Pro*C 2.0 + curses + System V IPC）
     post.pc        RS232 9600,8N1，async_hook 协议
     post_mupp.pc   TCP 5001/5007，MUPP 长报文
     server.pc      ONC RPC 0x31234567，7 个 string→string 过程
     ▼
  Stratus 寻呼交换机（SZ2/SZ3/SZ4）/ 银行代扣 / GMCC / 短信平台
```

前台从不直连 Unix 后台，也不直接调 RPC——只走 Oracle 队列表与文件交换。这个"同步 RPC over 数据库表"的模式是理解全部代码的钥匙。

### 3. 目录分层

| 目录 | 内容 |
|---|---|
| `00_总览/` | 分析报告、系统架构、版本时间线、脱敏清单、基线校验——建议从这里读起 |
| `01_源码/` | 手写源码 169 份：`backend/post/`（post.pc、post_mupp.pc、post_ctc.pc、alarm.pc + 头文件）、`backend/rpc/`（server.pc、back_proc.pc、bt/ 银行中继）、`frontend/`（gsm/mnvo 各 55 个 PBL、sto_acc、gzsto） |
| `02_数据库/` | 118 份 SQL：DDL、队列契约、业务过程、批作业、稽核查询、库存核算 |
| `03_文档/` | 接口规范、原始注释稿、界面素材 |
| `04_配置与部署/` | ini / BAT / 编译脚本（GBK 原编码保留） |
| `05_关联系统_PLSQL/` | **另一套系统**：2003 年短信/VMS/IP 平台 675 份脚本，不要与 `02_数据库/` 混用 |
| `90_历史归档/` | 旧版前端、8 个 post.pc 变体、互相冲突的 `post_tran` 版本、含客户信息的排障样本 |
| `99_编译产物与运行库/` | 389 份 PBD/EXE/DLL/生成 C，保留但不参与阅读 |

### 4. 几处关键代码

- **`02_数据库/proc_queue/post_tran.sql`**：按 `(actcode,pagerid)` 查重 → 抢占 `readflag='Y'` 或超时槽 → 插入/更新并 `commit` → `dbms_lock.sleep(1)` 每秒轮询 → 超时 `0.0004` 天（约 34 秒）返回 `-3`。W/M 操作超时却返回 `'00'` 假成功，是必须仲裁的历史缺陷。`99012` 台号还有递归改投 `5540` 开头的硬编码特例。
- **`01_源码/backend/post/post.h`**：`Hook_Acc` 是约 500 字节的定长账户报文结构（`reg_cha[256]`、`instr[50]`、明文口令字段）；注释留有 `Pony + 96.12.30 add roam_ch` 的史料署名。`POST_REC` 逐字段镜像 `POSTDATA` 表。
- **`01_源码/backend/post/post.pc`**：主循环按通道号 1–8 启动，打开串口（9600,8N1），`SELECT … WHERE RESPCODE IN ('  ','-2','-1')` 取件，`process_cs()` 按指令码 W/M/D/R/P/U/O/S/N/T/L 执行物理动作，逐条 `COMMIT`；空闲 15 轮转去 `POSTOUT` 补投，失败 3 次重新同步串口。
- **`01_源码/backend/post/post_mupp.pc`**：二代通道，TCP 连 `sz2/sz3/sz4:5001`，支持长报文（599 字节）与最多 100 条群发。
- **`01_源码/backend/rpc/data.x` / `server.pc`**：ONC RPC，7 个 `string→string` 过程，面向短信/VMS/GMCC/银行，前端并不直接调用它。

### 5. 主要风险与版本判断

- **版本堆叠是最大问题**：`post_tran` 有十余份冲突实现（超时返回 `00`/`88`/`-3` 不等），8 个 `post.pc` 变体，三套前端并存。**必须先仲裁再定基线**（详见第二部分）。
- **安全债**：RPC 服务零鉴权；`system()` 拼接配置文件与命令行；多个 `memcpy`/`strcpy` 越界风险；定长报文靠硬编码偏移解析，改一列就全盘错位。明文口令与真实客户资料集中在历史归档，外传前须脱敏。
- **不可运行**：依赖 Digital Unix/Alpha ECOFF 二进制、Oracle 7、Pro*C 2.0、PB6 与专用串口，现代环境无法直接编译，定位是归档、检索与取证。

**建议阅读路线**：`00_总览/bms_代码整理分析.md`（最全，含架构与逐模块分析）→ `系统架构.md` → `03_文档/post_src_原始注释稿.txt`；要改代码则看 `post.pc` / `post_mupp.pc` 与 `post_tran.sql`。

---

## 第二部分：post_tran 基线仲裁

分析范围：`90_历史归档/queue_variants/` 全部 16 份变体 + `02_数据库/proc_queue/post_tran.sql` + 调用方 `sp_postw.sql` / `sp_postr.sql` / `ddl/t_posttran.sql`。

### 6. 仲裁结论

**基线定为 `02_数据库/proc_queue/post_tran.sql`**（`90_历史归档/queue_variants/post_post_tran.sql` 是其同版副本，仅大小写和头部注释差异）。

理由：它是唯一同时满足以下五条的实现——

1. 与现行业务过程（`sp_postw`、`sp_postr`）的 8 参数 `OUT` 签名一致；
2. 等待循环用 `dbms_lock.sleep(1)` 而非忙等；
3. 有 `WHEN OTHERS → '-4'` 异常保护；
4. 槽位回收排除 `'S'/'  '` 状态；
5. 保留 99012→5540 特例。

**但不能原样定稿**，需打补丁（见第 9 节）。

### 7. 逐份判定

| 判定 | 文件 | 关键点 |
|---|---|---|
| ✅ 基线候选 | `proc_queue/post_tran.sql`、`queue/post_post_tran.sql` | 同版，现行逻辑 |
| ⚠️ 基线候选带差异 | `post_post_tran_new.sql` | 99012 特例多含 `'D'`，递归后多 `sleep(1)` |
| ⚠️ 基线候选带差异 | `post_post_mupp.sql` | 无 99012 特例；表有 `MSG_ID` 主键、`PAGERID 15`、`CONTENT 600` |
| 🔶 兼容签名·老逻辑 | `post_setpost.sql`（复杂版） | **唯一有 POSTOUT 超时补投**；按 sysid 分区槽；`-1/-2` 语义 |
| 🔶 兼容签名·老逻辑 | `post_setpost2.sql`、`post_set_post.sql`、`rpc_setpost.sql`、`rpc_setpost2.sql` | 初值 `99`、忙等、超时 `88` |
| ❌ 6 参数 IN OUT | `post_cre_post.sql`、`post_osetpost.sql` | 调用方传 8 个参数，直接编译失败 |
| ❌ 顺序错位 | `post_cre_post2.sql`、`post_c_post.sql`、`post_c_post2.sql`、`post_proc.sql` | 第 6/7 位 `cont_out` 与 `respcode` 对调，赋值错乱 |
| 📄 非过程 | `post_postout.sql` | 仅 POSTOUT 建表 |

族谱（按签名兼容性）：调用方契约 = 8 参数 `OUT`（第 6 位 `respcode`、第 7 位 `cont_out`、第 8 位 `resp_out`）→ 兼容签名 9 份（新逻辑派 4 份 / 老逻辑派 5 份）、6 参数 `IN OUT` 2 份、顺序错位 4 份。

### 8. 冲突清单（10 项）

1. **过程签名**：8 参数 `OUT` / 6 参数 `IN OUT` / 第 6-7 位错位，三种并存 → 后两类与现有调用方不兼容。
2. **槽位回收条件**：基线 `readflag='Y' OR (age>0.005 AND respcode NOT IN ('S','  '))`（7.2 分钟，排除扫描态）；老族仅 `readflag='Y' OR age>0.001`（1.44 分钟，不排除）；`cre_post/cre_proc` **只有 `readflag='Y'`**，槽位一旦不释放即死锁；`setpost` 按 `sysid` 分区、14.4 分钟。
3. **等待方式**：基线/new/mupp/setpost 用 `sleep(1)`；老族忙等空转烧 CPU。
4. **超时阈值**：`0.0002`(17.3s) / `0.0003`(25.9s) / `0.0004`(34.6s) / `0.0005`(43.2s) / `0.001`(86.4s) / `0.005`(7.2min) / `0.01`(14.4min)，七种。
5. **超时返回码（最危险）**：老族返回 `'88'`；基线 W/M 返回 **`'00'` 假成功**（开户实际未投递，前台却显示成功，还触发欢迎寻呼）；`setpost` 超时时 `v_resp_out` 保持初值 `'00'`，同样假成功。
6. **初值/异常**：基线初值 `'00'` 且有 `-4` 异常出口；老族初值 `'99'` 且无异常处理。
7. **99012 特例**：基线 `S/W/M/A`；new 版 `S/W/M/A/D` + 额外 `sleep(1)`；mupp 与老族无此逻辑。
8. **POSTOUT 补投**：仅 `post_setpost.sql` 复杂版有（超时且 `actcode<>'R'` 时转存）；基线靠 `post.pc` 空转 15 轮后扫 POSTOUT，但表宽 `CONTENT 500` 与基线 `600` 不一致。
9. **表结构**：`CONTENT` 455/500/600；`PAGERID` 8/10/15；`REC_ID` 有无；`CHAR` vs `VARCHAR2`；mupp 有复合主键。基线回读 `substrb(content,1,538)` 与 600 列宽不匹配。
10. **语法缺陷**：`post_c_post2.sql` 用 IN 参数 `v_respcode` 做循环判断 → 可能死循环；`post_set_post.sql`/`rpc_setpost.sql` 的 `if ... not = '-1' loop` 缺 `THEN`；`post_osetpost.sql` 的 `tpaging` 建表缺逗号。

### 9. 待确认的补丁清单（尚未实施）

- **P1** 超时返回码：基线 W/M 的 `'00'` → `'-3'`，消除假成功。
- **P2** 槽位抢占：给 `postche`/`postcur` 加 `FOR UPDATE NOWAIT`，或改用原子 UPDATE，解决并发抢同一 rowid。
- **P3** 回读长度：`substrb(content,1,538)` 与 `CONTENT 600` 对齐。
- **P4** 吸收 `setpost` 的 POSTOUT 补投分支，并统一 POSTOUT 表宽。
- **P5** 99012 特例是否纳入 `'D'`（业务确认后再定）。

---

## 附：既有阅读索引

- `00_总览/bms_代码整理分析.md` —— 全量分析（架构、模块语义、版本判断、技术债）
- `00_总览/系统架构.md` —— 架构速览
- `00_总览/版本时间线.md` —— 依据源码注释与文件时间戳的版本演进
- `00_总览/归档清单.md`、`脱敏清单.md`、`BASELINE.sha256` —— 归档与脱敏依据
- `README.md` —— 仓库总入口与三条阅读路径
